/**
 * The page area: one reader, or up to four side by side.
 *
 * Each pane is a `Reader` of its own, and the one in focus is the paper the
 * window is "about" — the inspector, the notes and the keys act on it. A
 * reader whose paper leaves the page area is taken down, canvases and all.
 * Everything that changes what is in the page area ends in `reconcileReaders`.
 */
import { openQuotation, ultracopySelection } from './actions/notes.js'
import { quoteLinksOf } from '../shared/quotedPassages.js'
import { zettelDisplayTitle } from '../shared/zettel.js'
import { call } from './bridge.js'
import { clear, el } from './dom.js'
import {
  changed,
  focusPane,
  focusedPaneKey,
  keepOpen,
  paneKeys,
  patchPaper,
  paper as findPaper,
  setFocusedReaderState,
  isSlipBoxShelf,
  store,
  subscribe,
  type Paper,
} from './state.js'
import { paperOfPane } from '../shared/split.js'
import { shell, solo } from './shell.js'
import { Reader, type ReaderPlace } from './ui/reader.js'
import { FindBar } from './ui/findBar.js'
import { refreshOpenPapers } from './ui/openPapers.js'
import { closePages } from './ui/pages.js'
import { sketchEditor } from './ui/sketchEditing.js'
import { showMenu, toast } from './ui/toolbar.js'
import { couldNot } from './notices.js'
import { closePane } from './actions/openPapers.js'
import { saveSettings } from './settingsController.js'
import { icon } from './icons.js'
import { pageCorner } from './ui/paneChrome.js'
import { L } from '../shared/lang.js'
import type { PaperBytesDTO } from '../shared/api.js'
import type { SplitArrangement } from '../shared/split.js'

/** The readers, one per paper in the page area. */
export const readers = new Map<string, Reader>()

/**
 * Find in Document: one bar, over whichever reader is in focus. It goes when
 * that reader stops being the one in focus — its matches belong to that
 * paper.
 */
export const findBar = new FindBar()

export const pageArea = el('div', { class: 'page-area' })
/** Where a paper dragged over the page area would go. */
export const dockZone = el('div', { class: 'dock-zone', 'data-on': 'false' })

/** What the page area shows when nothing is open — the Mac's words for it,
 *  rather than an empty grey page that looks like a paper failing to load. */
const emptyReader = el('div', { class: 'panel reader-panel' }, [
  el('div', { class: 'reader-header' }),
  el('div', { class: 'reader-scroll' }, [
    el('div', { class: 'empty' }, [
      el('span', { html: icon('text.document') }),
      el('h2', { text: L('고른 논문이 없어요', 'No Paper Selected') }),
      el('p', { text: L('읽을 논문을 하나 골라보세요.', 'Choose a paper to start reading.') }),
    ]),
  ]),
])
pageArea.append(emptyReader, dockZone, pageCorner)

/**
 * A window that stands tall turns papers side by side on their side (1.1.3,
 * the Mac's `SplitReaderView.turned`): the left column is the top row, and a
 * column's two panes stand left and right. The arrangement is the same —
 * only `data-turned` on the page area changes, and the style sheet flips the
 * two flex directions — so the readers are moved, not built again, and
 * nothing is lost when the window turns back. Each reader is then fitted to
 * the box it has now, where it was reading.
 */
function turnWithWindow() {
  const turned = String(store.tall)
  if (pageArea.dataset.turned === turned) return false
  pageArea.dataset.turned = turned
  return true
}
turnWithWindow()
subscribe((keys) => {
  if (!keys.has('tall') || !turnWithWindow()) return
  if (store.split) relayoutReaders()
})

/**
 * The readers, by pane key (`paperOfPane` for the paper): the one reader's
 * key is its paper, and a second pane of the same paper is `<paper>@2`.
 */
/** The reader in focus: the pane in focus, or the one reader. */
export function focused(): Reader | null {
  const key = focusedPaneKey()
  return key ? readers.get(key) ?? null : null
}

/** The readers showing a paper — the one in focus first, when it is one of them. */
export function readersOf(paperID: string): Reader[] {
  const front = focused()
  const list = [...readers].filter(([key]) => paperOfPane(key) === paperID).map(([, reader]) => reader)
  return front && list.includes(front) ? [front, ...list.filter((reader) => reader !== front)] : list
}

/** The reader a paper's event goes to: the one in focus if it shows the paper, else its first pane. */
export function readerOf(paperID: string): Reader | null {
  return readersOf(paperID)[0] ?? null
}

setFocusedReaderState(() => focused()?.state ?? null)

/** The file's own name: the last part of where the record says it is. */
export function fileNameOf(entry: Paper | null | undefined): string {
  const relative = String(entry?.meta.file?.relativePath ?? '')
  return relative.split(/[\\/]/).pop() ?? ''
}

/** The passages of a paper that the notes quote (`QuoteLink`). */
function quoteLinksFor(id: string) {
  return quoteLinksOf(store.notes, id, zettelDisplayTitle)
}

let quoteLinksTimer = 0

/**
 * Every open paper's quote links, read off the notes again — a moment after
 * they last changed: while a note is typed into they change with every key,
 * and the rules on the page wait for the typing to pause.
 */
export function refreshQuoteLinksSoon() {
  window.clearTimeout(quoteLinksTimer)
  quoteLinksTimer = window.setTimeout(() => {
    for (const [key, reader] of readers) reader.setQuoteLinks(paperOfPane(key), quoteLinksFor(paperOfPane(key)))
  }, 300)
}

function readerFor(key: string, pane: boolean): Reader {
  const existing = readers.get(key)
  if (existing) return existing
  const id = paperOfPane(key)
  const reader = new Reader({
    changed: () => changed('sketch'),
    toast,
    // The Marks tab follows the page, and a mark clicked there is found in it.
    marksChanged: () => { if (store.selectedID === id) changed('marks') },
    ultracopy: () => void ultracopySelection(),
    historyChanged: () => changed('history'),
    markShown: (markID) => shell.inspector.showMark(markID),
    menu: (anchor, entries) => showMenu(anchor, entries),
    activated: () => {
      // A press in a pane makes it the one in use: the pane in focus, and a
      // paper kept open.
      keepOpen(id)
      const was = focusedPaneKey()
      focusPane(key)
      if (was !== key) {
        saveSettings({ selectedPaperID: id })
        focusChanged()
        changed('papers', 'selection')
      } else {
        changed('papers')
      }
    },
    close: () => closePane(key),
    reveal: () => void call('paper:reveal', { id }),
    title: () => findPaper(id)?.meta.displayTitle ?? '',
    pageChanged: (index) => recordPosition(id, index),
    fileName: () => fileNameOf(findPaper(id)),
    openQuote: (link) => void openQuotation(id, link),
  }, { pane, layout: store.settings.pageLayout, paneKey: key })
  readers.set(key, reader)
  void loadInto(reader, key)
  // A paper nobody has guessed at — one from before guesses were made on
  // arrival — is guessed at now, by the main process, the way every new one
  // is (`metadata/queue.ts`): read off the file, nothing looked up.
  const entry = findPaper(id)
  if (entry && !entry.meta.kind && !entry.meta.guessedKind) void call('metadata:guess', { ids: [id] })
  return reader
}

async function loadInto(reader: Reader, key: string) {
  const id = paperOfPane(key)
  // Nothing in here may throw past this function: a rejected request reaching
  // the window as an unhandled rejection is a blank page with no sentence on
  // it, which is what a locked PDF used to look like.
  let result: PaperBytesDTO
  try {
    result = await call('paper:bytes', { id })
  } catch (error) {
    console.error('paper:bytes failed', error)
    result = { error: L('이 논문의 PDF를 읽지 못했어요.', "Paper Time couldn't read this paper's PDF.") }
  }
  if (!readers.has(key) || readers.get(key) !== reader) return
  if (result.locked) return reader.showLocked(result.locked)
  // Only when there are no bytes at all to try. Everything else goes to pdf.js
  // first: it reads more than this app does, and what was diagnosed only picks
  // the sentence for a failure that has actually happened.
  if (!result.data && result.trouble) {
    return reader.showTrouble(
      result.trouble, result.size ?? 0, () => void loadInto(reader, key),
      undefined, result.head, result.line,
    )
  }
  if (result.error || !result.data) return couldNot('readPDF', result.error ?? 'no bytes')
  await reader.open(id, new Uint8Array(result.data), {
    trouble: result.trouble ?? undefined,
    size: result.size,
    again: () => void loadInto(reader, id),
  }, findPaper(id)?.state.lastPageIndex ?? 0)
  reader.setQuoteLinks(id, quoteLinksFor(id))
  reader.setDrawing(reader.state.drawing)
  reader.update()
  if (focused() === reader) focusChanged()
}

/**
 * Where each paper is being read, remembered the way the Mac remembers it
 * (`recordReadingPosition`): written a second and a half after the page
 * stops changing, and at once when the paper closes or the window goes. It
 * was never recorded at all, and every paper opened on its first page.
 */
const positions = new Map<string, number>()
let positionTimer = 0

function recordPosition(id: string, index: number) {
  positions.set(id, index)
  clearTimeout(positionTimer)
  positionTimer = window.setTimeout(() => void flushPositions(), 1500)
}

export async function flushPositions() {
  clearTimeout(positionTimer)
  const pending = [...positions]
  positions.clear()
  for (const [id, index] of pending) {
    if (findPaper(id)?.state.lastPageIndex === index) continue
    const state = await call('paper:state', { id, patch: { lastPageIndex: index, lastOpenedAt: new Date().toISOString() } }).catch(() => null)
    if (state) patchPaper(id, { state })
  }
}

/** What the page area is showing, so that it is only rebuilt when that
 *  changes. See the note in `reconcileReaders`. */
let showing = ''

/** Where each paper was being read when the slip-box took the page area. */
let placesBeforeNotes: Map<string, ReaderPlace> | null = null


/**
 * Makes the readers match the arrangement: one per paper in the page area,
 * laid out as the arrangement says, the one in focus marked and given the
 * rack. Everything that changes what is in the page area ends here.
 */
export function reconcileReaders() {
  if (!solo && isSlipBoxShelf(store.shelf) && store.slipBox.paperID === null) {
    showSlipBoxDetail()
    return
  }
  if (!solo && store.shelf.kind === 'projects' && store.slipBox.paperID === null) {
    showProjectPage()
    return
  }
  const wanted = paneKeys()
  const split = store.split
  const previous = focused()
  const previousID = focusedPaneKey()
  const shape = [split ? JSON.stringify(split) : 'one', ...wanted].join(' ')
  // A paper leaving the page area takes its reader with it. One that stays
  // keeps its reader — and its document, its pen and its place — whether it
  // goes into a pane or out of one: a reader in a pane differs only in its
  // strip, and it used to be torn down and the PDF read again for that.
  for (const [id, reader] of [...readers]) {
    if (wanted.includes(id)) {
      reader.setPane(Boolean(split))
      continue
    }
    if (findBar.isFor(reader)) findBar.close()
    // Where it was left, written now rather than in a moment nobody waits for.
    void flushPositions()
    reader.dispose()
    readers.delete(id)
  }
  // A paper that takes the place of the one in focus keeps the pen as it was.
  const previousGone = previous !== null && !readers.has(previousID ?? '')
  for (const id of wanted) {
    const fresh = !readers.has(id)
    const reader = readerFor(id, Boolean(split))
    if (fresh && previousGone) reader.state.drawing = previous!.state.drawing
  }

  // Nothing to rebuild if the page area is already showing this. Taking a
  // reader out of the document empties the scroll view inside it, and a
  // reader at the top is a reader on page one — so a rebuild for nothing is
  // a paper that jumps. The library is re-read every time the folder changes
  // and the folder changes every time a mark is saved, which made this the
  // path a highlight took back to the first page. Measured before this:
  // scrolled to 1856, and 0 again two seconds later.
  const standing = wanted.length > 0
    ? wanted.every((id) => pageArea.contains(readers.get(id)?.node ?? null))
    : pageArea.contains(emptyReader)
  if (shape === showing && standing && pageArea.contains(dockZone)) {
    focusChanged()
    return
  }
  showing = shape
  // Where each reader was, to put it back: an arrangement that genuinely
  // changed still rebuilds, and the pane that was only standing beside the
  // one that changed should not lose its place either.
  keepingPlaces(() => {
    clear(pageArea)
    if (split) {
      const column = (ids: string[]) => el('div', { class: 'split-column' }, ids.map((id) => readerFor(id, true).node))
      const grid = el('div', { class: 'split' }, [column(columnIDs(split, 'left'))])
      if (split.right) grid.append(column(columnIDs(split, 'right')))
      pageArea.append(grid)
    } else if (wanted[0]) {
      pageArea.append(readerFor(wanted[0], false).node)
    } else {
      pageArea.append(emptyReader)
    }
    pageArea.append(dockZone, pageCorner)
    focusChanged()
    relayoutReaders()
  })
  // Back from the slip-box: the papers go where they were being read. Not
  // `keepingPlaces`'s doing — it measured them while they were out of the
  // document, at the top.
  if (placesBeforeNotes) {
    const places = placesBeforeNotes
    placesBeforeNotes = null
    for (const [id, place] of places) readers.get(id)?.returnTo(place)
  }
}

/** The page area while the slip-box is open: the note, not a paper. */
function showSlipBoxDetail() {
  const shape = 'slip-box'
  const slipBox = shell.slipBox
  if (showing === shape && pageArea.contains(slipBox.detail)) {
    slipBox.update()
    return
  }
  // Measured only off a page area that still shows the papers: from the
  // projects' page, the readers are out of the document and would say «top».
  if (!placesBeforeNotes) placesBeforeNotes = new Map([...readers].map(([id, reader]) => [id, reader.place()]))
  showing = shape
  clear(pageArea)
  pageArea.append(slipBox.detail, dockZone, pageCorner)
  if (findBar.isOpen) findBar.close()
  slipBox.update()
}

/** The page area while the projects are in front: a project's page (1.1). */
function showProjectPage() {
  const shape = 'projects'
  const projects = shell.projects
  if (showing === shape && pageArea.contains(projects.pageNode)) {
    projects.update()
    return
  }
  if (!placesBeforeNotes) placesBeforeNotes = new Map([...readers].map(([id, reader]) => [id, reader.place()]))
  showing = shape
  clear(pageArea)
  pageArea.append(projects.pageNode, dockZone, pageCorner)
  if (findBar.isOpen) findBar.close()
  projects.update()
}

/**
 * Runs something that re-appends a panel, and puts the papers back afterwards.
 *
 * A scroll view taken out of the document comes back at the top, and a reader
 * at the top is a reader on page one. Every piece of code that re-appends a
 * panel goes through here — measured, toggling the sidebar sent a paper from
 * 1600 to 0, and so did saving a highlight, by way of the library being
 * re-read. The papers go back after the panels have been laid out again, so
 * that a column which has just changed width is measured at its new size.
 */
export function keepingPlaces(rebuild: () => void) {
  // Only the readers in the window: one waiting behind the board has no
  // place to measure, and «the top» would be put back over where it was.
  const places = new Map([...readers].filter(([, reader]) => reader.node.isConnected).map(([id, reader]) => [id, reader.place()]))
  rebuild()
  for (const [id, reader] of readers) {
    const place = places.get(id)
    if (place) reader.returnTo(place)
  }
}

/** Where each paper was when the board came, to put it back when the board goes. */
let placesBeforeBoard: Map<string, ReaderPlace> | null = null

export function holdReaderPlaces() {
  if (placesBeforeBoard) return
  placesBeforeBoard = new Map([...readers].filter(([, reader]) => reader.node.isConnected).map(([id, reader]) => [id, reader.place()]))
}

export function returnReaderPlaces() {
  if (!placesBeforeBoard) return
  const places = placesBeforeBoard
  placesBeforeBoard = null
  relayoutReaders()
  for (const [id, place] of places) readers.get(id)?.returnTo(place)
}

export function relayoutReaders() {
  for (const reader of readers.values()) reader.relayout()
}

/** The same at the next frame — for a window being resized, which sends a
 *  stream of events and can only be drawn once a frame. */
export function relayoutReadersSoon() {
  for (const reader of readers.values()) reader.relayoutSoon()
}

function columnIDs(split: SplitArrangement, side: 'left' | 'right'): string[] {
  const column = side === 'left' ? split.left : split.right
  if (!column) return []
  return column.bottom ? [column.top, column.bottom] : [column.top]
}

/** The reader the rack and the drawing editor were last given to. */
let focusedBefore: Reader | null = null

/**
 * The pane in focus is the paper the window is about: the rack sits over it,
 * the drawing editor is its own.
 */
export function focusChanged() {
  const reader = focused()
  const front = focusedPaneKey()
  for (const [key, other] of readers) other.setFocused(key === front && Boolean(store.split))
  if (reader !== focusedBefore) {
    focusedBefore = reader
    store.sketch.selection = null
    // The page grid belongs to the paper it was opened over.
    closePages()
  }
  if (reader) {
    // Moved only when it is somewhere else: appending a node that is already
    // in place still takes it out of the document and puts it back.
    if (shell.rack.node.parentElement !== reader.overlayContainer) reader.overlayContainer.append(shell.rack.node)
    if (reader.state.drawing) reader.setDrawing(true)
    else if (sketchEditor.current) sketchEditor.current = null
  } else {
    sketchEditor.current = null
  }
  // What was found belongs to the paper it was found in.
  if (findBar.isOpen && !findBar.isFor(reader)) findBar.close()
  refreshOpenPapers()
}
