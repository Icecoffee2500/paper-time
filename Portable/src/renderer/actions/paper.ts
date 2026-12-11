/**
 * What is done to one paper: its reading status, its star, its kind, the
 * paper it hangs off, the shelves it is filed under, its name, the trash.
 *
 * Every write puts the record the main process wrote back into the store
 * (`patchPaper`) instead of reading the whole library again — a star used to
 * be a read of every record in every folder, and the watcher read them all
 * once more. The library is read again only when its shape changes: a file
 * renamed, a paper thrown away, a collection made.
 */
import { copyText } from '../ui/clipboard.js'
import { call } from '../bridge.js'
import {
  attachmentsOf,
  changed,
  closeOpenPaper,
  isOpenPaper,
  isSelected,
  patchPaper,
  paper as findPaper,
  selectedPapers,
  store,
  undock,
  type Paper,
  type Shelf,
} from '../state.js'
import { fileNameOf, reconcileReaders } from '../pageArea.js'
import { applySnapshot, reload } from '../library.js'
import { closeOthers, closePaper, dockPaper, keepPaper, openInWindow, showPaper } from './openPapers.js'
import { showMenu, toast, type MenuEntry } from '../ui/toolbar.js'
import { showAttachSheet } from '../ui/attachSheet.js'
import { askToConfirm } from '../ui/ask.js'
import { couldNot } from '../notices.js'
import { L } from '../../shared/lang.js'
import { SHELF_KINDS, type ShelfKind } from '../../shared/documentKind.js'
import { entryFor } from '../../shared/bibtex.js'
import { makeKey } from '../../shared/citationKey.js'
import { suggestedParent } from '../../shared/attachmentSearch.js'
import { cslFullTitle, type CSLItem } from '../../shared/model.js'
import type { DockZone } from '../../shared/split.js'
import { addToPlan, newPlan, reloadPlans } from '../plans.js'
import { addToProject } from '../projects.js'

type ReadingStatus = 'unread' | 'reading' | 'read'

/** Writes part of a paper's record and puts what was written in place. */
export async function editMeta(id: string, patch: Record<string, unknown>) {
  const meta = await call('paper:meta', { id, patch })
  if (!meta) return reload()
  patchPaper(id, { meta })
  changed('papers')
}

/** The same for the paper's reading state — status, star, rating, summary. */
export async function editState(id: string, patch: Record<string, unknown>) {
  const state = await call('paper:state', { id, patch })
  if (!state) return reload()
  patchPaper(id, { state })
  changed('papers')
}

export const setStatus = (id: string, readingStatus: ReadingStatus) => editState(id, { readingStatus })
export const setFavorite = (id: string, isFavorite: boolean) => editState(id, { isFavorite })

export async function toggleFavorite(id: string) {
  const entry = findPaper(id)
  if (entry) await setFavorite(id, !entry.state.isFavorite)
}

/**
 * The answer to "a paper, a book, or a document?", from the inspector, the
 * row's menu or a drop on the sidebar — the Mac's `setKind`. A book is a
 * paper whose CSL type is `book` (`shelfKindOf`), so «책» writes the type and
 * «논문» takes a book's type back off it — to a journal article when it names
 * a journal, otherwise to the type a new record starts with.
 */
export async function setKind(id: string, kind: ShelfKind) {
  const entry = findPaper(id)
  if (!entry) return
  if (!entry.meta.kindIsUnanswered && entry.meta.shelfKind === kind) return
  const patch: Record<string, unknown> = { kind: kind === 'document' ? 'document' : 'paper' }
  const csl = entry.meta.csl as Record<string, unknown>
  if (kind === 'book' && csl.type !== 'book') patch.csl = { ...csl, type: 'book' }
  if (kind === 'paper' && csl.type === 'book') {
    const journal = String(csl['container-title'] ?? '').trim() !== ''
    patch.csl = { ...csl, type: journal ? 'article-journal' : 'document' }
  }
  // Nothing but a paper has a registrar to disagree with, so nothing else
  // stays on the shelf of things to look at. The candidates a lookup offered
  // go, and a record left for review is no longer one — but a record
  // somebody corrected or a registrar confirmed keeps its rank, which is
  // what wins a merge.
  if (kind !== 'paper') {
    patch.candidates = []
    if (entry.meta.confidence === 'needsReview') patch.confidence = 'unparsed'
  }
  // Nothing else is cleared: throwing away what somebody typed would cost
  // them something and buy nothing.
  await editMeta(id, patch)
}

/** The kinds' names: the shelf's, and one paper's answer. */
export const KIND_NAMES: Record<ShelfKind, { shelf: () => string; answer: () => string; glyph: string }> = {
  paper: { shelf: () => L('논문', 'Papers'), answer: () => L('논문', 'Paper'), glyph: 'text.document' },
  book: { shelf: () => L('책', 'Books'), answer: () => L('책', 'Book'), glyph: 'book' },
  document: { shelf: () => L('문서', 'Documents'), answer: () => L('일반 문서', 'Document'), glyph: 'doc' },
}

/** «논문 79편», «책 3권», «문서 506개» — each counted the way it is. */
export function kindCount(kind: ShelfKind, count: number): string {
  switch (kind) {
    case 'paper': return L(`논문 ${count}편`, count === 1 ? '1 paper' : `${count} papers`)
    case 'book': return L(`책 ${count}권`, count === 1 ? '1 book' : `${count} books`)
    case 'document': return L(`문서 ${count}개`, count === 1 ? '1 document' : `${count} documents`)
  }
}

/** The three kinds as menu rows, the paper's own ticked — the Mac's Kind
 *  picker. From a row's menu (`chosen`) the answer goes to every chosen row
 *  when this one is among them. */
export function kindEntries(entry: Paper, options: { chosen?: boolean } = {}): MenuEntry[] {
  const ids = options.chosen && store.selection.includes(entry.id) ? [...store.selection] : [entry.id]
  return SHELF_KINDS.map((value) => ({
    label: KIND_NAMES[value].answer(),
    icon: KIND_NAMES[value].glyph,
    checked: entry.meta.shelfKind === value,
    action: () => { void (async () => { for (const id of ids) await setKind(id, value) })() },
  }))
}

/** The three reading statuses as menu rows, the paper's own ticked. */
export function tagEntries(entry: Paper): MenuEntry[] {
  if (store.tags.length === 0) return [{ label: L('태그가 없어요', 'No Tags'), disabled: true }]
  return store.tags.map((tag) => {
    const on = entry.meta.tagIDs.includes(tag.id)
    return {
      label: tag.name,
      checked: on,
      action: () => void editMeta(entry.id, { tagIDs: on ? entry.meta.tagIDs.filter((id) => id !== tag.id) : [...entry.meta.tagIDs, tag.id] }),
    }
  })
}

export function statusEntries(entry: Paper): MenuEntry[] {
  return ([
    ['unread', L('안 읽음', 'Unread'), 'circle'],
    ['reading', L('읽는 중', 'Reading'), 'circle.lefthalf.filled'],
    ['read', L('읽음', 'Read'), 'checkmark.circle'],
  ] as const).map(([value, label, glyph]) => ({
    label,
    icon: glyph,
    checked: entry.state.readingStatus === value,
    action: () => void setStatus(entry.id, value),
  }))
}

/**
 * Makes one paper another's supplement: it leaves every shelf and hangs off
 * that paper's row by its paperclip. Not onto itself, not onto a paper that
 * is itself a supplement, and not a paper that has supplements of its own —
 * the Mac's rules, one level deep.
 */
export async function attach(children: string | string[], parent: string) {
  const target = findPaper(parent)
  if (!target || target.meta.parentID) return
  let attached = 0
  const attachedIDs: string[] = []
  let refused = false
  for (const child of Array.isArray(children) ? children : [children]) {
    const entry = findPaper(child)
    if (!entry || child === parent || entry.meta.parentID === parent) continue
    if (attachmentsOf(child).length > 0) {
      refused = true
      continue
    }
    await editMeta(child, { parentID: parent })
    attached += 1
    attachedIDs.push(child)
    // Off the shelves now; if it was the one showing, its paper comes
    // forward (`LibraryModel.attach`).
    if (store.selectedID === child) await showPaper(parent)
  }
  if (refused) {
    toast(L('보충 자료가 붙은 논문은 다른 논문에 붙일 수 없어요.', "A paper with supplements of its own can't become one."))
  }
  if (attached > 0) {
    // A supplement is one of its paper's materials, not a paper to read in
    // a plan's order; and one put back under its paper is no longer one a
    // person took off (`LibraryModel.attach`).
    await call('supplements:attached', { ids: attachedIDs })
    await reloadPlans()
    toast(L(`“${target.meta.displayTitle}”에 붙였어요`, `Attached to “${target.meta.displayTitle}”`))
  }
}

/** Takes a supplement off its paper: a paper of its own again — and it
 *  stays so, rather than being attached again on its own. */
export async function detach(child: string) {
  await editMeta(child, { parentID: null })
  await call('supplements:detached', { id: child })
}

/** Every paper another could go under: standing on its own, and not itself. */
export function attachTargets(id: string): { id: string; title: string; fileName: string }[] {
  return store.papers
    .filter((entry) => entry.id !== id && !entry.meta.parentID)
    .map((entry) => ({ id: entry.id, title: entry.meta.displayTitle, fileName: fileNameOf(entry) }))
}

/**
 * A paper dropped on a sidebar row, filed under it — the Mac's `dropTarget`s:
 * a kind, a reading status, the favourites, a collection, a tag. Nothing else takes
 * a drop, and a paper already there is left as it is.
 */
export async function fileUnder(paperIDs: string | string[], shelf: Shelf) {
  // Into a plan, all of them as one step, at its end.
  if (shelf.kind === 'plan') {
    await addToPlan(shelf.id, Array.isArray(paperIDs) ? paperIDs : [paperIDs])
    return
  }
  // Onto a project: what it draws on (1.1).
  if (shelf.kind === 'projects') {
    if (shelf.id) await addToProject(shelf.id, Array.isArray(paperIDs) ? paperIDs : [paperIDs])
    return
  }
  // Every paper the drag carried — the whole selection when it started on
  // one of the chosen rows, as on the Mac.
  let filed = 0
  for (const paperID of Array.isArray(paperIDs) ? paperIDs : [paperIDs]) {
    if (await fileOne(paperID, shelf)) filed += 1
  }
  if (filed > 0 && shelf.kind === 'collection') {
    const collection = store.collections.find((one) => one.id === shelf.id)
    if (collection) toast(L(`“${collection.name}”에 넣었어요`, `Added to “${collection.name}”`))
  }
}

async function fileOne(paperID: string, shelf: Shelf): Promise<boolean> {
  const entry = findPaper(paperID)
  if (!entry) return false
  switch (shelf.kind) {
    case 'kind':
      // Onto 논문, 책 or 문서: that is what it is now.
      if (!entry.meta.kindIsUnanswered && entry.meta.shelfKind === shelf.of) return false
      await setKind(paperID, shelf.of)
      return true
    case 'status':
      if (entry.state.readingStatus === shelf.status) return false
      await setStatus(paperID, shelf.status)
      return true
    case 'favorites':
      if (entry.state.isFavorite) return false
      await setFavorite(paperID, true)
      return true
    case 'collection': {
      const collection = store.collections.find((one) => one.id === shelf.id)
      if (!collection || collection.rule || entry.meta.collectionIDs.includes(shelf.id)) return false
      await editMeta(paperID, { collectionIDs: [...entry.meta.collectionIDs, shelf.id] })
      return true
    }
    case 'tag': {
      const tag = store.tags.find((one) => one.id === shelf.id)
      if (!tag || entry.meta.tagIDs.includes(shelf.id)) return false
      await editMeta(paperID, { tagIDs: [...entry.meta.tagIDs, shelf.id] })
      return true
    }
  }
  return false
}

/** Why a name was refused, in the reader's own language. */
const RENAME_TROUBLE = (): Record<string, string> => ({
  empty: L('이름을 적어주세요.', 'Type a name.'),
  notAName: L('이름에 «/»나 «:» 같은 글자는 쓸 수 없어요.',
    'A name cannot contain / \\ : * ? " < > or |.'),
  taken: L('같은 이름의 파일이 이미 있어요.', 'A file with that name is already there.'),
  missing: L('파일이 있던 자리에 없어요.', 'Paper Time cannot find the file.'),
  busy: L('다른 앱이 파일을 쓰고 있어요. 닫고 다시 해보세요.', 'Another app is using the file. Close it and try again.'),
})

/** A new file name, or why not. The file moved, so the library is read again. */
export async function renamePaper(id: string, name: string): Promise<string | null> {
  let result: Awaited<ReturnType<typeof call<'paper:rename'>>>
  try {
    result = await call('paper:rename', { id, name })
  } catch {
    return L('이름을 바꾸지 못했어요.', 'The file kept its name.')
  }
  if ('error' in result) return RENAME_TROUBLE()[result.error] ?? null
  await reload()
  return null
}

/** «Re-run Metadata»: these papers looked up again, the spinner in their
 *  rows while it runs. */
export async function rerunMetadata(ids: string[]) {
  await call('metadata:resolve', { ids })
}

/** «Resolve Missing Metadata»: every paper not yet confirmed, one after
 *  another. Said once, so a press on a library with nothing left to find
 *  does not look like a press that did nothing. */
export async function resolveMissingMetadata() {
  const count = await call('metadata:resolvePending')
  toast(count === 0
    ? L('채울 서지가 없어요.', 'Every record is already confirmed.')
    : L(`논문 ${count}편의 서지를 찾고 있어요.`, `Looking up ${count} paper${count === 1 ? '' : 's'}.`))
}

/** «Refresh All Metadata»: every record the app found, looked up again with
 *  the engine as it is now — what a person wrote or chose stays, and so do
 *  the citation keys. Said once, like «Resolve Missing Metadata». */
export async function refreshAllMetadata() {
  const count = await call('metadata:refreshAll')
  toast(count === 0
    ? L('다시 가져올 서지가 없어요.', 'There is nothing to look up again.')
    : L(`논문 ${count}편의 서지를 다시 가져오고 있어요.`, `Looking up ${count} paper${count === 1 ? '' : 's'} again.`))
}

export async function copyKey(id: string) {
  const entry = findPaper(id)
  if (!entry) return
  // The key the exported file gives it — its own, or the one the export
  // makes up — and never its title, which no \cite{} would find.
  const copied = await copyText(entryFor(entry.meta).key)
  toast(copied ? L('BibTeX 키를 복사했어요', 'BibTeX key copied') : L('복사하지 못했어요', "Paper Time couldn't copy that."))
}

/**
 * Into the library's own Trash folder, asked first — nothing is deleted.
 *
 * The Mac does it without asking; this build asks, on purpose (a decision
 * kept for the Mac to make first). In a sheet of the window's own: the
 * desktop's `confirm()` froze the window and looked like another program's.
 */
export async function trashPaper(id: string) {
  const entry = findPaper(id)
  if (!entry) return
  const sure = await askToConfirm({
    title: L('휴지통에 넣을까요?', 'Move to Trash?'),
    message: L(
      `“${entry.meta.displayTitle}”의 PDF와 기록이 라이브러리 안 휴지통 폴더로 옮겨가요. 아무것도 지우지 않아요.`,
      `The PDF and the record of “${entry.meta.displayTitle}” move to the Trash folder inside the library. Nothing is deleted.`,
    ),
    confirm: L('휴지통에 넣기', 'Move to Trash'),
    danger: true,
  })
  if (!sure) return
  const snapshot = await call('library:trash', { id })
  if ('error' in snapshot) return couldNot('finish', snapshot.error)
  undock(id)
  closeOpenPaper(id)
  applySnapshot(snapshot)
  reconcileReaders()
}

/**
 * «나란히 열기»'s choices, as the Mac's `PaperMenu` has them. The same zones
 * in a window that stands tall are drawn turned on their side (`store.tall`):
 * the left column is the top row, and a column's lower pane stands to the
 * right — so the names follow the window. With one paper open, a column of
 * two is one over the other: above and below, beside left and right,
 * whichever way the window stands.
 */
function dockEntries(id: string): MenuEntry[] {
  const tall = store.tall
  const alone = !store.split
  const one = (zone: DockZone, label: string, icon: string): MenuEntry => ({ label, icon, action: () => dockPaper(id, zone) })
  const leftHalf = (zone: DockZone) => one(zone, L('왼쪽에', 'Left Half'), 'rectangle.lefthalf.inset.filled')
  const rightHalf = (zone: DockZone) => one(zone, L('오른쪽에', 'Right Half'), 'rectangle.righthalf.inset.filled')
  const topHalf = (zone: DockZone) => one(zone, L('위에', 'Top Half'), 'rectangle.tophalf.inset.filled')
  const bottomHalf = (zone: DockZone) => one(zone, L('아래에', 'Bottom Half'), 'rectangle.bottomhalf.inset.filled')
  const halves = tall
    ? [topHalf('left'), bottomHalf('right'), ...(alone ? [leftHalf('topLeft'), rightHalf('bottomLeft')] : [])]
    : [leftHalf('left'), rightHalf('right'), ...(alone ? [topHalf('topLeft'), bottomHalf('bottomLeft')] : [])]
  if (alone) return halves
  return [
    ...halves,
    { separator: true },
    one('topLeft', L('왼쪽 위에', 'Top Left'), 'rectangle.inset.topleft.filled'),
    one(tall ? 'bottomLeft' : 'topRight', L('오른쪽 위에', 'Top Right'), 'rectangle.inset.topright.filled'),
    one(tall ? 'topRight' : 'bottomLeft', L('왼쪽 아래에', 'Bottom Left'), 'rectangle.inset.bottomleft.filled'),
    one('bottomRight', L('오른쪽 아래에', 'Bottom Right'), 'rectangle.inset.bottomright.filled'),
  ]
}

/** The Mac's status button: the kind first — a handful of wrongly answered
 *  imports is corrected down the list without the inspector — then the
 *  reading status, each with its answer ticked. */
export function statusMenu(id: string, anchor: Element) {
  const entry = findPaper(id)
  if (!entry) return
  showMenu(anchor, [
    { caption: L('종류', 'Kind') },
    ...kindEntries(entry),
    { separator: true },
    { caption: L('읽기 상태', 'Reading Status') },
    ...statusEntries(entry),
  ], 'right')
}

/** A row's paperclip: the supplements that hang off it. */
export function attachmentsMenu(id: string, anchor: Element) {
  const children = attachmentsOf(id)
  if (children.length === 0) return
  // The Mac's popover: one press opens a supplement, each says its file name
  // — which is how «supp.pdf» and «appendix.pdf» are told apart — the one
  // showing is ticked, a right-click detaches, and the way back is last.
  showMenu(anchor, [
    { caption: L('보충 자료', 'Supplementary Material') },
    ...children.map((child): MenuEntry => ({
      label: child.meta.displayTitle,
      detail: child.meta.file.originalName,
      icon: 'doc.text',
      checked: store.selectedID === child.id,
      action: () => void showPaper(child.id),
      more: [{ label: L('논문에서 떼기', 'Detach from Paper'), icon: 'paperclip', action: () => void detach(child.id) }],
    })),
    { separator: true },
    { label: L('논문으로 돌아가기', 'Back to the Paper'), icon: 'arrow.uturn.backward', action: () => void showPaper(id) },
  ], 'right')
}

/** A row's own menu, in the Mac's order (`PaperMenu`). */
export function paperMenu(id: string, anchor: Element) {
  const entries = paperMenuEntries(id)
  if (entries.length) showMenu(anchor, entries)
}

/**
 * What a right-click on a paper offers — the list's rows and the table's
 * alike (the Mac's `PaperMenu`, which the board's rows wear too). `open` is
 * what «Open» does: the table's rows keep the paper open as well.
 */
export function paperMenuEntries(id: string, options: { open?: () => void } = {}): MenuEntry[] {
  const entry = findPaper(id)
  if (!entry) return []
  return [
    { label: L('열기', 'Open'), icon: 'book', action: options.open ?? (() => void showPaper(id)) },
    // Beside the paper already open: a half, or a quarter, of the page.
    {
      label: L('나란히 열기', 'Open Side by Side'),
      icon: 'rectangle.split.2x1',
      children: dockEntries(id),
    },
    ...(isOpenPaper(id)
      ? [
          { label: L('닫기', 'Close'), icon: 'xmark.circle', action: () => closePaper(id) },
          ...(store.openPaperIDs.length > 1
            ? [{ label: L('다른 논문 모두 닫기', 'Close Other Papers'), icon: 'xmark.circle.fill', action: () => closeOthers(id) }]
            : []),
        ]
      : [{ label: L('열어 두기', 'Keep Open'), icon: 'pin', action: () => keepPaper(id, true) }]),
    // Not on the Mac's row menu, where a paper goes to a window of its own by
    // being dragged out of the open-papers popup; kept here on purpose — the
    // gesture is not one Windows teaches.
    { label: L('새 창으로 열기', 'Open in New Window'), icon: 'macwindow.badge.plus', action: () => openInWindow(id) },
    // The Mac's row menu has the reading status and the kind as pickers of
    // their own. The kind is for every chosen row at once when this one is
    // among them — a few mis-guessed textbooks fixed in one go; the table's
    // rows had lost it with the old list's status button (1.1).
    { label: L('읽기 상태', 'Reading Status'), icon: 'circle.lefthalf.filled', children: statusEntries(entry) },
    { label: L('종류', 'Kind'), icon: KIND_NAMES[entry.meta.shelfKind].glyph, children: kindEntries(entry, { chosen: true }) },
    // Every tag, ticked where this paper wears it; a press puts it on or
    // takes it off. Tags are made in the sidebar.
    { label: L('태그', 'Tags'), icon: 'tag', children: tagEntries(entry) },
    // Into a plan — every row chosen when this one is among them.
    {
      label: L('계획에 넣기', 'Add to Plan'),
      icon: 'point.topleft.down.to.point.bottomright.curvepath',
      children: (() => {
        const ids = isSelected(id) ? selectedPapers() : [id]
        return [
          ...store.plans.map((one) => ({
            label: one.plan.name,
            checked: ids.every((paperID) => one.plan.entries.some((planEntry) => planEntry.paper === paperID)),
            action: () => void addToPlan(one.plan.id, ids),
          })),
          ...(store.plans.length ? [{ separator: true }] : []),
          { label: L('새 계획…', 'New Plan…'), icon: 'plus.circle', action: () => void newPlan(ids) },
        ]
      })(),
    },
    {
      label: entry.state.isFavorite
        ? L('즐겨찾기에서 빼기', 'Remove from Favorites')
        : L('즐겨찾기에 더하기', 'Add to Favorites'),
      icon: 'star',
      action: () => void setFavorite(id, !entry.state.isFavorite),
    },
    // A search for the one to go under, as on the Mac — greyed for a paper
    // that is a supplement already, has its own, or has nothing to go under.
    {
      label: L('다른 논문에 붙이기…', 'Attach To…'),
      icon: 'paperclip',
      disabled: Boolean(entry.meta.parentID) || attachmentsOf(id).length > 0 || attachTargets(id).length === 0,
      action: () => showAttachSheet({
        child: { id, title: entry.meta.displayTitle, fullTitle: cslFullTitle(entry.meta.csl), fileName: entry.meta.file.originalName },
        candidates: attachTargets(id),
        attach: (parent) => void attach(id, parent),
      }),
    },
    ...(entry.meta.parentID
      ? [{ label: L('논문에서 떼기', 'Detach from Paper'), icon: 'paperclip' as const, action: () => void detach(id) }]
      : []),
    { separator: true },
    // On every kind, as on the Mac: a document has a key too, the one the
    // export would give it.
    { label: L('BibTeX 키 복사', 'Copy BibTeX Key'), icon: 'doc.on.doc', action: () => void copyKey(id) },
    { label: L('폴더에서 보기', 'Show in Folder'), icon: 'folder', action: () => void call('paper:reveal', { id }) },
    // Looked up again, whatever the record says now — except a record
    // somebody typed in, which the lookup never writes over.
    { label: L('서지 다시 찾기', 'Re-run Metadata'), icon: 'arrow.triangle.2.circlepath', action: () => void rerunMetadata([id]) },
    { separator: true },
    { label: L('휴지통에 넣기', 'Move to Trash'), icon: 'trash', danger: true, action: () => void trashPaper(id) },
  ]
}

/**
 * The paper a supplement looks like it belongs to — only for a paper standing
 * on its own whose name or title says it is supplementary
 * (`LibraryModel.suggestedParent`).
 */
export function suggestedParentFor(id: string): string | null {
  const entry = findPaper(id)
  if (!entry || entry.meta.parentID || attachmentsOf(id).length > 0) return null
  return suggestedParent(
    { id, title: cslFullTitle(entry.meta.csl) ?? '', fileName: entry.meta.file.originalName },
    attachTargets(id).map((one) => ({ id: one.id, title: one.title })),
  )
}

/**
 * One of a lookup's candidates taken as the record (`acceptCandidate`): its
 * CSL and identifiers, confirmed by hand, the other candidates let go, and a
 * key made from it.
 */
export async function acceptCandidate(id: string, candidate: { csl?: Record<string, unknown>; identifiers?: Record<string, unknown>; provenance?: { source?: string } }) {
  const entry = findPaper(id)
  if (!entry || !candidate.csl) return
  const csl = { ...candidate.csl } as CSLItem
  const bibKey = makeKey(csl, entry.meta.file.originalName)
  csl.id = bibKey
  await editMeta(id, {
    csl,
    identifiers: candidate.identifiers ?? {},
    confidence: 'manual',
    provenance: { source: candidate.provenance?.source ?? 'manual', fetchedAt: new Date().toISOString().replace(/\.\d{3}Z$/, 'Z'), detail: 'confirmed by you' },
    candidates: [],
    bibKey,
  })
}
