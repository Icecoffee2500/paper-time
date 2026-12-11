/**
 * The shelves: everything the library can be narrowed to.
 *
 * The same order as the Mac's — the whole library, then the reading statuses,
 * then favourites and what needs a look, then the slip-box, then collections,
 * tags, and the authors, which are not a list anyone maintains but a list the
 * library already contains.
 */
import { hasIcon, iconNode, type IconName } from '../icons.js'
import { showMenu, type MenuEntry } from './toolbar.js'
import { clear, el, on } from '../dom.js'
import {
  authorCounts, directCount, folderAbove, folderTrail, homeShelf, sameShelf, searchCount, shelfCounts, store, subfolders,
  type Shelf,
} from '../state.js'
import { SHELF_KINDS, type ShelfKind } from '../../shared/documentKind.js'
import { KIND_NAMES } from '../actions/paper.js'
import { L } from '../../shared/lang.js'
import { providerIcon, providerOf } from '../../shared/cloudProvider.js'
import { samePath } from '../../shared/paths.js'
import { carriesNote, carriesPapers, draggedNote, draggedPapers, writeDraggedShelf } from '../../shared/split.js'
import { areaDepth, areaName, knowledgeIn, knowledgeNotes, literatureNotes } from '../../shared/noteAreas.js'
import { noteAreas } from '../notesModel.js'
import { askNewArea, askRenameArea, deleteArea, fileNoteInArea, revealArea } from '../actions/notes.js'
import { tagColor } from './paperList.js'
import { planPapers } from '../state.js'
import { weekCount } from '../../shared/planBoard.js'
import { boardPaper, deletePlan, makePlanFrom, newPlan, renamePlan } from '../plans.js'
import { donut } from './planBoard.js'
import { askNewProject } from '../projects.js'
import { projectMenu } from './projects.js'
import { daysLeft, ddayText } from '../../shared/project.js'
import { shelfFlow, type FlowItem } from '../../shared/shelfFlow.js'
import { buildBandTabs, type BandTab } from './bandTabs.js'

/**
 * The groups of shelves a band across a tall window chooses between: one at a
 * time, so what is shown fits without a scroll (the Mac's `ShelfGroup`).
 */
export type ShelfGroup = 'library' | 'plans' | 'slipBox' | 'collections' | 'tags' | 'authors'
const GROUPS: ShelfGroup[] = ['library', 'plans', 'slipBox', 'collections', 'tags', 'authors']

function groupTab(group: ShelfGroup): BandTab<ShelfGroup> {
  switch (group) {
    case 'library': return { id: group, title: L('라이브러리', 'Library'), icon: 'books.vertical' }
    case 'plans': return { id: group, title: L('계획', 'Plans'), icon: 'calendar' }
    case 'slipBox': return { id: group, title: L('슬립박스', 'Slip-Box'), icon: 'tray.full' }
    case 'collections': return { id: group, title: L('컬렉션', 'Collections'), icon: 'folder' }
    case 'tags': return { id: group, title: L('태그', 'Tags'), icon: 'tag' }
    case 'authors': return { id: group, title: L('저자', 'Authors'), icon: 'person.2' }
  }
}

/** The group a shelf's tile stands in. */
export function groupOfShelf(shelf: Shelf): ShelfGroup {
  switch (shelf.kind) {
    case 'week': case 'plan': return 'plans'
    case 'notes': case 'knowledge': case 'projects': return 'slipBox'
    case 'collection': return 'collections'
    case 'tag': return 'tags'
    case 'author': return 'authors'
    default: return 'library'
  }
}

/** «Make a Plan» on a collection, a tag or a folder: its papers, in the list's order. */
function makePlanEntry(shelf: Shelf, name: string): MenuEntry {
  return {
    label: L('계획으로 만들기', 'Make a Plan'),
    icon: 'point.topleft.down.to.point.bottomright.curvepath',
    action: () => void makePlanFrom(shelf, name),
  }
}

export interface SidebarActions {
  select: (shelf: Shelf) => void
  newCollection: () => void
  newTag: () => void
  /** Another folder, read beside the ones already open. */
  addFolder: () => void
  /** Stops reading a folder. Its files stay where they are. */
  removeFolder: (root: string) => void
  /** Opens the folder in the desktop's own file manager. */
  revealFolder: (root: string) => void
  /** Puts the search away: its row goes, and its shelf with it. */
  clearSearch: () => void
  /** A paper dropped on a row: filed under it — a reading status, the
   *  favourites, a collection, a tag. */
  file: (paperIDs: string[], shelf: Shelf) => void
}

/** One row of the list, as data — what it says and what it stands for. */
interface RowSpec {
  /** Identity across updates: the same row keeps the same node. */
  key: string
  /** `hint` is a quiet line that says what a section is for, before it holds anything. */
  kind: 'row' | 'section' | 'button' | 'hint'
  icon?: IconName
  label: string
  count?: number
  /** A count that is not a number — a plan's `3/11` — and the small ring beside it. */
  countText?: string
  /** A word where the count goes — a project's «D-72» (1.1). */
  badge?: string
  donut?: number
  chip?: boolean
  shelf?: Shelf
  /** For the rows that are not shelves: add a folder, a collection, the graph. */
  press?: () => void
  title?: string
  /** How far in, for a folder inside a folder. */
  indent?: number
  /** A section that folds. The chevron turns and the rows under it go. */
  fold?: { open: boolean; press: () => void }
  /** Right-click, where a row has one. */
  menu?: MenuEntry[]
  /** A second, smaller line under the label — the query under «Search Results». */
  detail?: string
  /** An × in the row's corner that puts the row away. */
  dismiss?: { label: string; press: () => void }
  /** Takes a paper dropped on it (`SidebarActions.file`). */
  drop?: boolean
  /** Takes a note dragged from the slip-box's list: an area files it there. */
  noteDrop?: (noteID: string) => void
  /** A colour for the row's mark — a tag's own, drawn as the Mac's dot. */
  tint?: string
  /** Across a band: the group its tile stands in. */
  group?: ShelfGroup
  /** Across a band: what comes before its tile — a caption over a new run of
   *  tiles, the dashed tray that holds the way down to a folder, or only air. */
  opens?: { caption?: string; tray?: boolean }
  /** Across a band: a folder on the way down, after its arrow. */
  step?: boolean
  /** The shelf's own colour when it is the one lit (`ScopeRow.symbolColor`):
   *  states take the system's colours for states, places the accent. */
  hue?: 'reading' | 'read' | 'favorites' | 'review'
}

/** How many authors show before «Show All N» — ten fit without turning the
 *  list into a directory (`authorsSection`). */
const AUTHORS_SHOWN = 10

export function buildSidebar(actions: SidebarActions): { node: HTMLElement; update: () => void; setAcross: (across: boolean) => void; setGroup: (group: ShelfGroup) => void; across: () => unknown } {
  // On the ground, not a white card: the Mac's source list is part of the
  // window's background.
  const node = el('div', { class: 'panel sidebar-column' })
  const body = el('div', { class: 'panel-body' })
  node.append(body)

  const same = sameShelf
  /** The one lit shape, behind the rows: it travels from the row you were
   *  on to the one you chose, as the Mac's glass does, rather than blinking
   *  out in one place and in at another. */
  const lit = el('div', { class: 'sidebar-lit', 'aria-hidden': 'true' })
  /** «Show All N» under the authors, for this window. */
  let showsAllAuthors = false

  /** What the list should say, as a list of rows. */
  let authorsAreShown = (() => {
    try {
      return localStorage.getItem('sidebar.authors') === '1'
    } catch {
      return false
    }
  })()

  /** Whether the shelves stand across a band of a window that stands tall (1.1.3). */
  let across = false
  /** The group in front across a band: the lit shelf's, until another is chosen. */
  let group: ShelfGroup = groupOfShelf(store.shelf)
  let groupShelf: Shelf = store.shelf

  function specs(): RowSpec[] {
    const rows = listSpecs()
    if (!across) return rows
    // Across a band every row is a tile of its group: the section names and
    // the air between runs become captions and wider gaps.
    let now: ShelfGroup = 'library'
    let opens: RowSpec['opens'] | undefined
    const inFolder = store.shelf.kind === 'folder'
    const tiles: RowSpec[] = []
    for (const row of rows) {
      const key = row.key
      if (key === 'search') opens = { caption: L('찾기', 'Search') }
      else if (key === 'sec:libraries') { now = 'library'; opens = inFolder ? { tray: true } : { caption: L('라이브러리', 'Libraries') } }
      else if (key === 'kind:paper') opens = { caption: L('종류', 'Kind') }
      else if (key === 'status:unread') opens = { caption: L('읽기', 'Reading') }
      else if (key === 'favorites') opens = { caption: L('모아 보기', 'Gathered') }
      else if (key === 'sec:plans') { now = 'plans'; opens = undefined }
      else if (key === 'sec:slipbox') { now = 'slipBox'; opens = { caption: L('노트', 'Notes') } }
      else if (key === 'projects') opens = { caption: L('프로젝트', 'Projects') }
      else if (key === 'sec:collections') { now = 'collections'; opens = undefined }
      else if (key === 'sec:tags') { now = 'tags'; opens = undefined }
      else if (key === 'sec:authors') { now = 'authors'; opens = undefined }
      if (row.kind === 'section' || row.kind === 'hint') continue
      // Inside a folder the band is the way down to it and what is one step
      // further, and nothing else: the kinds and the reading shelves beside a
      // row of folders were one run of tiles nobody could tell apart. They
      // are back the moment you step out — the lit tile is the way out.
      if (inFolder && now === 'library' && !key.startsWith('folder:') && key !== 'search') continue
      // The folders inside, apart from the way down to them.
      if (row.step === false) { opens = {}; }
      tiles.push({ ...row, group: now, opens, indent: undefined, step: row.step === true })
      opens = undefined
    }
    return tiles
  }

  function listSpecs(): RowSpec[] {
    const papers = store.papers.filter((entry) => !entry.meta.parentID)
    const counts = shelfCounts(papers)
    const rows: RowSpec[] = []

    // A search is somewhere you can be, not a filter left switched on
    // somewhere off-screen — so it gets a row of its own, at the top, and it
    // can be put away from there, as on the Mac.
    if (store.searchQuery) {
      rows.push({
        key: 'search',
        kind: 'row',
        shelf: { kind: 'search' },
        icon: 'magnifyingglass',
        label: L('찾은 것', 'Search Results'),
        detail: store.searchQuery,
        count: searchCount(),
        dismiss: { label: L('찾기 끝내기', 'Clear Search'), press: actions.clearSearch },
        menu: [{ label: L('찾기 끝내기', 'Clear Search'), icon: 'xmark', action: actions.clearSearch }],
      })
      rows.push({ key: 'gap:0', kind: 'section', label: '' })
    }

    // The libraries, at the top, where the one library's name used to sit. A
    // library used to be a folder; now it is as many folders as you point it
    // at, each keeping its own records — and its own notes, tags and
    // collections — beside its own PDFs, so disconnecting one leaves it
    // exactly as it was.
    rows.push({ key: 'sec:libraries', kind: 'section', label: L('라이브러리', 'Libraries') })
    // Inside a folder the other libraries step out of the way and this one's
    // own folders take their place. A term of lectures is twenty folders, and
    // a list showing every library's every folder at once would become the
    // thing the sidebar was meant to replace — so it shows one path at a
    // time: the way down to where you are, and what is one step further.
    const open = store.shelf.kind === 'folder' ? (store.shelf as { root: string }).root : null
    const trail = open ? folderTrail(open) : []
    // A trail that no library starts is a folder whose library is gone:
    // every library shows rather than none — none left no way out.
    const trailRoots = open ? store.roots.filter((root) => samePath(trail[0], root)) : []
    const shownRoots = trailRoots.length > 0 ? trailRoots : store.roots
    for (const root of shownRoots) {
      rows.push({
        key: `folder:${root}`,
        kind: 'row',
        shelf: { kind: 'folder', root },
        icon: providerIcon(providerOf(root)),
        label: basename(root),
        count: counts.folders.get(root) ?? 0,
        chip: true,
        title: root,
        // Every library can be shown where it is; all but the first can be
        // disconnected (the first is where the library began).
        menu: [
          { label: L('폴더에서 보기', 'Show in Folder'), icon: 'folder', action: () => actions.revealFolder(root) },
          makePlanEntry({ kind: 'folder', root }, basename(root)),
          // Apart, and in red: this one takes a library out of the list.
          ...(root === store.root
            ? []
            : [
                { separator: true },
                { label: L('연결 해제', 'Disconnect'), icon: 'eject', danger: true, action: () => actions.removeFolder(root) },
              ]),
        ],
      })
    }
    if (open) {
      for (const [step, path] of trail.slice(1).entries()) {
        rows.push({
          key: `folder:${path}`,
          kind: 'row',
          shelf: { kind: 'folder', root: path },
          icon: path === open ? 'folder.fill' : 'folder',
          label: basename(path),
          // What its shelf shows: the PDFs directly in it (1.1).
          count: directCount(path),
          indent: step + 1,
          title: path,
          step: true,
        })
      }
      for (const [at, node] of subfolders(open).entries()) {
        rows.push({
          // The first of the folders inside: across a band they stand apart from the way down.
          ...(at === 0 ? { step: false } : {}),
          key: `folder:${node.path}`,
          kind: 'row',
          shelf: { kind: 'folder', root: node.path },
          icon: 'folder',
          label: node.name,
          count: node.count,
          indent: trail.length,
          title: node.path,
          menu: [makePlanEntry({ kind: 'folder', root: node.path }, node.name)],
        })
      }
    } else {
      rows.push({
        key: 'add:folder', kind: 'button', icon: 'plus.circle',
        label: L('라이브러리 더하기…', 'Add Library…'), press: actions.addFolder,
      })
    }
    rows.push({ key: 'gap:1', kind: 'section', label: '' })

    // Three groups with air between them, because the shelves answer three
    // different questions: what a thing is, how far through it you are, and
    // what you did about it. Nine rows in one run made you read all nine to
    // find the one you wanted. No headings — a name over three rows is a
    // label for something that does not need naming.
    // What a thing is — and, since 1.1, where the library starts. «All»
    // went (2026-11-18, the user's ask): one table cannot have the right
    // columns for papers, books and documents at once. All three rows always
    // show, empty ones included — they are the three answers to one question
    // — and dropping a paper on one is how it changes kind, the way dropping
    // it on «읽음» marks it read.
    const kindCounts: Record<ShelfKind, number> = { paper: counts.papers, book: counts.books, document: counts.documents }
    for (const of of SHELF_KINDS) {
      rows.push({
        key: `kind:${of}`, kind: 'row', shelf: { kind: 'kind', of },
        icon: KIND_NAMES[of].glyph as IconName, label: KIND_NAMES[of].shelf(), count: kindCounts[of], drop: true,
      })
    }
    rows.push({ key: 'gap:2', kind: 'section', label: '' })

    // How far through. One paper is on exactly one of these.
    rows.push({ key: 'status:unread', kind: 'row', shelf: { kind: 'status', status: 'unread' }, icon: 'circle', label: L('안 읽음', 'Unread'), count: counts.unread, drop: true })
    rows.push({ key: 'status:reading', kind: 'row', shelf: { kind: 'status', status: 'reading' }, icon: 'circle.lefthalf.filled', label: L('읽는 중', 'Reading'), count: counts.reading, drop: true, hue: 'reading' })
    rows.push({ key: 'status:read', kind: 'row', shelf: { kind: 'status', status: 'read' }, icon: 'checkmark.circle', label: L('읽음', 'Read'), count: counts.read, drop: true, hue: 'read' })
    rows.push({ key: 'gap:3', kind: 'section', label: '' })

    // What you did about it, and what is open right now — a row of tabs, as a
    // shelf. From here a paper is closed, or put beside another.
    rows.push({ key: 'favorites', kind: 'row', shelf: { kind: 'favorites' }, icon: 'star', label: L('즐겨찾기', 'Favorites'), count: counts.favorites, drop: true, hue: 'favorites' })
    rows.push({ key: 'review', kind: 'row', shelf: { kind: 'review' }, icon: 'exclamationmark.triangle', label: L('살펴볼 것', 'Needs Review'), count: counts.review, hue: 'review' })
    rows.push({ key: 'open', kind: 'row', shelf: { kind: 'open' }, icon: 'rectangle.on.rectangle', label: L('열린 문서', 'Open Documents'), count: store.openPaperIDs.length })

    // What to read and when: this week across every plan, then each plan,
    // with how far through it is.
    rows.push({ key: 'sec:plans', kind: 'section', label: L('계획', 'Plans') })
    rows.push({
      key: 'week', kind: 'row', shelf: { kind: 'week' }, icon: 'calendar', label: L('이번 주', 'This Week'),
      count: weekCount(papers.map(boardPaper), store.today),
    })
    for (const one of store.plans) {
      const members = planPapers(one.plan.id)
      const read = members.filter((entry) => entry.state.readingStatus === 'read').length
      rows.push({
        key: `plan:${one.plan.id}`,
        kind: 'row',
        shelf: { kind: 'plan', id: one.plan.id },
        icon: 'point.topleft.down.to.point.bottomright.curvepath',
        label: one.plan.name,
        countText: members.length ? `${read}/${members.length}` : '',
        donut: members.length ? read / members.length : undefined,
        drop: true,
        menu: [
          { label: L('이름 바꾸기…', 'Rename…'), icon: 'square.and.pencil', action: () => void renamePlan(one.plan.id) },
          { separator: true },
          { label: L('지우기…', 'Delete…'), icon: 'trash', danger: true, action: () => void deletePlan(one.plan.id) },
        ],
      })
    }
    rows.push({
      key: 'add:plan', kind: 'button', icon: 'plus.circle',
      label: L('새 계획…', 'New Plan…'), press: () => void newPlan(),
    })
    // Before there is any plan, what one is for — said once, quietly, where
    // the first one will go.
    if (store.plans.length === 0) {
      rows.push({ key: 'hint:plans', kind: 'hint', label: L('한 계열의 논문을 모아 읽을 날을 정해요', 'Gather a line of papers and give them days.') })
    }

    // The slip-box's places (1.1): what was written against a source, and
    // what was written in one's own words — filed in areas that are folders
    // under the notes folder.
    rows.push({ key: 'sec:slipbox', kind: 'section', label: L('슬립박스', 'Slip-Box') })
    rows.push({ key: 'notes', kind: 'row', shelf: { kind: 'notes' }, icon: 'text.quote', label: L('문헌 노트', 'Literature Notes'), count: literatureNotes(store.notes).length })
    rows.push({
      key: 'knowledge', kind: 'row', shelf: { kind: 'knowledge', area: null }, icon: 'lightbulb', label: L('지식', 'Knowledge'),
      count: knowledgeNotes(store.notes).length, noteDrop: (id) => fileNoteInArea(id, ''),
    })
    const areas = noteAreas()
    for (const area of areas) {
      rows.push({
        key: `area:${area}`,
        kind: 'row',
        shelf: { kind: 'knowledge', area },
        icon: 'folder',
        label: areaName(area),
        count: knowledgeIn(store.notes, area).length,
        indent: areaDepth(area),
        noteDrop: (id) => fileNoteInArea(id, area),
        menu: [
          { label: L('안에 새 영역…', 'New Area Inside…'), icon: 'plus.circle', action: () => void askNewArea(area) },
          { label: L('이름 바꾸기…', 'Rename…'), icon: 'square.and.pencil', action: () => void askRenameArea(area) },
          { label: L('폴더에서 보기', 'Show in Folder'), icon: 'folder', action: () => revealArea(area) },
          { separator: true },
          { label: L('영역 지우기 — 노트는 위로 옮겨요', 'Delete Area — Notes Move Up'), icon: 'trash', danger: true, action: () => void deleteArea(area) },
        ],
      })
    }
    const unfiled = knowledgeIn(store.notes, '').length
    if (areas.length > 0 && unfiled > 0) {
      rows.push({
        key: 'area:', kind: 'row', shelf: { kind: 'knowledge', area: '' }, icon: 'tray', label: L('분류 안 함', 'Unfiled'),
        count: unfiled, indent: 1, noteDrop: (id) => fileNoteInArea(id, ''),
      })
    }
    rows.push({
      key: 'add:area', kind: 'button', icon: 'plus.circle',
      label: L('새 영역…', 'New Area…'), press: () => void askNewArea(''),
    })
    // What is being made from the reading: planned backwards from a
    // deadline. A paper dropped on a project is something it draws on.
    const active = store.projects.filter((one) => one.project.status !== 'done')
    rows.push({
      key: 'projects', kind: 'row', shelf: { kind: 'projects', id: null }, icon: 'flag', label: L('프로젝트', 'Projects'),
      count: active.length,
    })
    for (const one of active) {
      const days = daysLeft(one.project, store.today)
      rows.push({
        key: `project:${one.project.id}`,
        kind: 'row',
        shelf: { kind: 'projects', id: one.project.id },
        icon: one.project.status === 'paused' ? 'pause.circle' : 'circle.dotted',
        label: one.project.name,
        // How long is left, the way the project's head says it.
        badge: days === null ? undefined : ddayText(days),
        indent: 1,
        drop: true,
        menu: projectMenu(one.project.id),
      })
    }
    rows.push({
      key: 'add:project', kind: 'button', icon: 'plus.circle',
      label: L('새 프로젝트…', 'New Project…'), press: () => void askNewProject(),
    })

    rows.push({ key: 'sec:collections', kind: 'section', label: L('컬렉션', 'Collections') })
    for (const collection of store.collections) {
      rows.push({
        key: `collection:${collection.id}`,
        kind: 'row',
        shelf: { kind: 'collection', id: collection.id },
        // The symbol the collection was given on the Mac, where this build
        // can draw it.
        icon: collection.rule
          ? 'folder.badge.gearshape'
          : (collection.symbolName && hasIcon(collection.symbolName) ? collection.symbolName as IconName : 'folder'),
        label: collection.name,
        count: counts.collections.get(collection.id) ?? 0,
        // A smart collection is filled by its rule, not by hand.
        drop: !collection.rule,
        menu: [makePlanEntry({ kind: 'collection', id: collection.id }, collection.name)],
      })
    }
    rows.push({
      key: 'add:collection', kind: 'button', icon: 'plus.circle',
      label: L('새 컬렉션…', 'New Collection…'), press: actions.newCollection,
    })

    rows.push({ key: 'sec:tags', kind: 'section', label: L('태그', 'Tags') })
    for (const tag of store.tags) {
      rows.push({
        key: `tag:${tag.id}`,
        kind: 'row',
        shelf: { kind: 'tag', id: tag.id },
        icon: 'tag',
        label: tag.name,
        count: counts.tags.get(tag.id) ?? 0,
        tint: tagColor(tag.color),
        drop: true,
        menu: [makePlanEntry({ kind: 'tag', id: tag.id }, tag.name)],
      })
    }
    rows.push({
      key: 'add:tag', kind: 'button', icon: 'plus.circle',
      label: L('새 태그…', 'New Tag…'), press: actions.newTag,
    })

    const authors = authorCounts()
    if (authors.length > 0) {
      // Folded to begin with, and remembered after that. Fifty names is the
      // longest run in this list and the least often wanted, and they pushed
      // the graph off the bottom of it.
      rows.push({
        key: 'sec:authors',
        kind: 'section',
        label: L('저자', 'Authors'),
        fold: {
          open: authorsAreShown,
          press: () => {
            authorsAreShown = !authorsAreShown
            try {
              localStorage.setItem('sidebar.authors', authorsAreShown ? '1' : '0')
            } catch {
              // A window with no storage still folds; it just forgets.
            }
            update()
          },
        },
      })
      // The names that keep coming back, most papers first; the rest one
      // press away.
      const shown = showsAllAuthors ? authors : authors.slice(0, AUTHORS_SHOWN)
      for (const author of across ? authors : authorsAreShown ? shown : []) {
        rows.push({
          key: `author:${author.key}`,
          kind: 'row',
          shelf: { kind: 'author', key: author.key, name: author.name },
          icon: 'person',
          label: author.name,
          count: author.count,
        })
      }
      if (!across && authorsAreShown && authors.length > AUTHORS_SHOWN) {
        rows.push({
          key: `authors:${showsAllAuthors ? 'fewer' : 'all'}`,
          kind: 'button',
          label: showsAllAuthors ? L('줄이기', 'Show Fewer') : L(`${authors.length}명 모두 보기`, `Show All ${authors.length}`),
          press: () => {
            showsAllAuthors = !showsAllAuthors
            update()
          },
        })
      }
    }

    // No «Graph» row. The Mac draws the citation graph there; this build has
    // no graph, and the row it had answered every press with «not in this
    // build yet» — a row that does nothing is worse than no row. It comes
    // back with the graph.
    return rows
  }

  function build(spec: RowSpec): HTMLElement {
    if (spec.kind === 'hint') return el('div', { class: 'sidebar-hint', text: spec.label })
    if (spec.kind === 'section') {
      if (!spec.fold) return el('div', { class: 'sidebar-section', text: spec.label })
      const fold = spec.fold
      const head = el('button', {
        class: `sidebar-section sidebar-fold${fold.open ? ' open' : ''}`,
        'aria-expanded': String(fold.open),
      })
      const chevron = iconNode('chevron.right')
      if (chevron) head.append(el('span', { class: 'fold-chevron' }, [chevron]))
      head.append(el('span', { text: spec.label }))
      on(head, 'click', fold.press)
      return head
    }
    const selected = spec.shelf ? same(store.shelf, spec.shelf) : false
    // A row is not a <button>: the search row's × is a button of its own,
    // and a button inside a button is neither — Tab never reached it.
    const row = el('div', {
      class: spec.kind === 'button' ? 'row row-action' : 'row',
      role: spec.shelf ? 'option' : 'button',
      tabindex: '0',
      'aria-selected': spec.shelf ? String(selected) : undefined,
    })
    if (spec.hue) row.dataset.hue = spec.hue
    row.dataset.key = spec.key
    const glyph = el('span', { class: 'row-icon' })
    if (spec.tint) {
      // A tag is its colour on the Mac: a dot, not a luggage label.
      glyph.append(el('span', { class: 'row-dot', style: `background: ${spec.tint}` }))
    } else {
      const drawn = spec.icon ? iconNode(spec.icon) : null
      if (drawn) glyph.append(drawn)
    }
    // A library's name wears the chip the crumb over this list used to wear:
    // it names where something came from.
    const label = el('span', { class: spec.chip ? 'row-label folder-name' : 'row-label', text: spec.label })
    if (spec.chip) label.dataset.full = spec.label
    row.append(
      glyph,
      spec.detail
        ? el('span', { class: 'row-lines' }, [label, el('span', { class: 'row-detail', text: spec.detail })])
        : label,
    )
    if (spec.count !== undefined) row.append(el('span', { class: 'row-count', text: String(spec.count) }))
    if (spec.badge !== undefined) row.append(el('span', { class: 'row-count row-badge', text: spec.badge }))
    if (spec.countText !== undefined) {
      row.append(el('span', { class: 'row-count row-progress' }, [
        el('span', { class: 'row-progress-text', text: spec.countText }),
        el('span', { class: 'row-donut', html: spec.donut === undefined ? '' : donut(spec.donut) }),
      ]))
    }
    if (spec.dismiss) {
      // The count steps aside for the × rather than sharing the corner with
      // it: a number with a cross on top of it is two things in one place,
      // and the one you can press has to win.
      const dismiss = spec.dismiss
      const cross = el('button', {
        class: 'row-dismiss',
        title: dismiss.label,
        'aria-label': dismiss.label,
      })
      const glyphX = iconNode('xmark')
      if (glyphX) cross.append(glyphX)
      on(cross, 'click', (event: MouseEvent) => {
        event.stopPropagation()
        dismiss.press()
      })
      on(cross, 'keydown', (event: KeyboardEvent) => event.stopPropagation())
      row.append(cross)
      row.classList.add('dismissable')
    }
    if (across && spec.donut !== undefined) {
      // How far along a plan is, as a line across its tile.
      const bar = el('span', { class: 'tile-bar', 'aria-hidden': 'true' }, [el('span', { class: 'tile-bar-fill' })])
      ;(bar.firstElementChild as HTMLElement).style.width = `${Math.round(Math.min(Math.max(spec.donut, 0), 1) * 100)}%`
      row.append(bar)
    }
    if (spec.title) row.title = spec.title
    if (spec.indent) row.style.paddingLeft = `${8 + spec.indent * 11}px`
    const shelf = spec.shelf
    const press = shelf ? () => {
      // Pressing the folder you are already inside goes back out, and out of
      // a library root is out of the folders altogether. A list you can get
      // into and not out of is a list with a trapdoor, and the way out has to
      // be the row your hand is already on.
      if (shelf.kind === 'folder' && same(store.shelf, shelf)) {
        const up = folderAbove(shelf.root)
        actions.select(up ? { kind: 'folder', root: up } : homeShelf())
        return
      }
      actions.select(shelf)
    } : (spec.press ?? (() => {}))
    on(row, 'click', press)
    // Dragged into the row of panes, a row opens what it shows there — in a
    // pane of its own beside the others, or in place of one (1.1). Search
    // results are the list's own, not an item to pin.
    if (shelf && shelf.kind !== 'search') {
      row.draggable = true
      on(row, 'dragstart', (event: DragEvent) => {
        if (!event.dataTransfer) return
        writeDraggedShelf(event.dataTransfer, shelf)
        event.dataTransfer.setData('text/plain', spec.label)
        event.dataTransfer.effectAllowed = 'copyMove'
      })
    }
    on(row, 'keydown', (event: KeyboardEvent) => {
      if (event.target !== row || (event.key !== 'Enter' && event.key !== ' ')) return
      event.preventDefault()
      press()
    })
    if (spec.menu) {
      const items = spec.menu
      on(row, 'contextmenu', (event: MouseEvent) => {
        event.preventDefault()
        showMenu(row, items)
      })
    }
    if (spec.noteDrop) {
      // A note filed by dropping it on the area it goes in. Counted in and
      // out, as the papers' rows are: crossing onto the row's own icon is a
      // `dragleave` too.
      const file = spec.noteDrop
      let over = 0
      on(row, 'dragenter', (event: DragEvent) => {
        if (!carriesNote(event.dataTransfer)) return
        over += 1
        row.classList.add('drop-target')
      })
      on(row, 'dragover', (event: DragEvent) => {
        if (!carriesNote(event.dataTransfer)) return
        event.preventDefault()
        event.stopPropagation()
        if (event.dataTransfer) event.dataTransfer.dropEffect = 'move'
        row.classList.add('drop-target')
      })
      on(row, 'dragleave', () => {
        over = Math.max(0, over - 1)
        if (over === 0) row.classList.remove('drop-target')
      })
      on(row, 'drop', (event: DragEvent) => {
        over = 0
        row.classList.remove('drop-target')
        if (!carriesNote(event.dataTransfer)) return
        event.preventDefault()
        event.stopPropagation()
        const id = draggedNote(event.dataTransfer)
        if (id) file(id)
      })
    }
    if (spec.drop && shelf) {
      // Filing a paper by dropping it on what it is filed under — the gesture
      // Finder and Mail taught everybody, and the Mac's sidebar takes it too.
      // Counted in and out: the pointer crossing from the row onto its own
      // icon is a `dragleave` too, and the ring blinked at every edge.
      let over = 0
      on(row, 'dragenter', (event: DragEvent) => {
        if (!carriesPapers(event.dataTransfer)) return
        over += 1
        row.classList.add('drop-target')
      })
      on(row, 'dragover', (event: DragEvent) => {
        if (!carriesPapers(event.dataTransfer)) return
        event.preventDefault()
        event.stopPropagation()
        if (event.dataTransfer) event.dataTransfer.dropEffect = 'copy'
        row.classList.add('drop-target')
      })
      on(row, 'dragleave', () => {
        over = Math.max(0, over - 1)
        if (over === 0) row.classList.remove('drop-target')
      })
      on(row, 'drop', (event: DragEvent) => {
        over = 0
        row.classList.remove('drop-target')
        if (!carriesPapers(event.dataTransfer)) return
        event.preventDefault()
        event.stopPropagation()
        const ids = draggedPapers(event.dataTransfer)
        if (ids.length > 0) actions.file(ids, shelf)
      })
    }
    return row
  }

  /** What has to be redrawn rather than merely re-labelled. */
  function shape(spec: RowSpec): string {
    return `${across ? `${spec.group}|${spec.opens ? `${spec.opens.caption ?? ''}${spec.opens.tray ? '[' : ''}/` : ''}${spec.step ? '>' : ''}|` : ''}${spec.kind}|${spec.key}|${spec.icon ?? ''}|${spec.label}|${spec.detail ?? ''}|${spec.chip ? 1 : 0}|${spec.menu ? spec.menu.length : 0}|${spec.indent ?? 0}|${spec.fold ? (spec.fold.open ? 'v' : '>') : ''}|${spec.drop ? 1 : 0}|${spec.noteDrop ? 1 : 0}|${spec.tint ?? ''}|${spec.countText !== undefined ? 'p' : ''}|${spec.badge !== undefined ? 'b' : ''}`
  }

  let drawnSpecs: RowSpec[] = []
  let drawnNodes: HTMLElement[] = []

  // ---- across a band: the groups as tabs, the group in front's shelves as tiles
  const tabs = buildBandTabs<ShelfGroup>((chosen) => {
    group = chosen
    update()
  }, { label: L('옆 목록의 묶음', 'Shelf groups') })
  const flow = el('div', { class: 'shelf-flow' })
  const scroll = el('div', { class: 'shelf-scroll' }, [flow])
  /** The tiles shown now, with what stands before each. */
  let tiles: { spec: RowSpec; node: HTMLElement }[] = []

  function shownGroups(): ShelfGroup[] {
    return GROUPS.filter((one) => one !== 'authors' || authorCounts().length > 0)
  }

  /** The tiles of the group in front, placed: each a block sharing the band's width. */
  function layoutTiles() {
    if (!across) return
    const items: FlowItem[] = []
    const owners: ({ caption: string } | { tray: true } | { tile: HTMLElement } | null)[] = []
    for (const { spec, node: tile } of tiles) {
      if (spec.opens) {
        items.push({ kind: 'break', caption: Boolean(spec.opens.caption), tray: spec.opens.tray })
        owners.push(spec.opens.tray ? { tray: true } : spec.opens.caption ? { caption: spec.opens.caption } : null)
      }
      items.push({ kind: 'tile', step: spec.step })
      owners.push({ tile })
    }
    const placed = shelfFlow(items, scroll.clientWidth, scroll.clientHeight, group === 'library' ? 80 : 150)
    for (const old of flow.querySelectorAll('.shelf-caption, .shelf-tray, .shelf-step')) old.remove()
    const put = (node: HTMLElement, frame: { x: number; y: number; width: number; height: number }) => {
      Object.assign(node.style, { left: `${frame.x}px`, top: `${frame.y}px`, width: `${frame.width}px`, height: `${frame.height}px` })
    }
    placed.frames.forEach((frame, at) => {
      const owner = owners[at]
      if (!frame || !owner) return
      if ('tile' in owner) return put(owner.tile, frame)
      const extra = 'tray' in owner ? el('div', { class: 'shelf-tray', 'aria-hidden': 'true' }) : el('div', { class: 'shelf-caption', text: owner.caption })
      put(extra, frame)
      if ('caption' in owner) extra.style.width = ''
      flow.prepend(extra)
    })
    for (const frame of placed.steps) {
      const arrow = el('div', { class: 'shelf-step', 'aria-hidden': 'true' })
      const glyph = iconNode('chevron.right')
      if (glyph) arrow.append(glyph)
      put(arrow, frame)
      flow.append(arrow)
    }
    flow.style.width = `${Math.max(placed.width, 0)}px`
    placeLit(false)
  }

  function updateAcross() {
    // The group of the shelf being shown is the one in front; choosing
    // another group stays until the shelf moves.
    if (!same(groupShelf, store.shelf)) {
      groupShelf = store.shelf
      group = groupOfShelf(store.shelf)
    }
    const groups = shownGroups()
    if (!groups.includes(group)) group = 'library'
    tabs.update(groups.map(groupTab), group)
    const wanted = specs().filter((spec) => spec.group === group)
    const sameShape = wanted.length === drawnSpecs.length && wanted.every((spec, at) => shape(spec) === shape(drawnSpecs[at]))
    if (!sameShape || tiles.length !== wanted.length) {
      drawnNodes = wanted.map(build)
      drawnSpecs = wanted
      tiles = wanted.map((spec, at) => ({ spec, node: drawnNodes[at] }))
      flow.replaceChildren(lit, ...drawnNodes)
      for (const { spec, node: tile } of tiles) {
        tile.classList.add('shelf-tile')
        tile.style.paddingLeft = ''
        if (spec.kind === 'button') tile.classList.add('shelf-tile-add')
      }
      scroll.scrollLeft = 0
      layoutTiles()
      return
    }
    refresh(wanted)
    drawnSpecs = wanted
    tiles = wanted.map((spec, at) => ({ spec, node: drawnNodes[at] }))
    placeLit(true)
  }

  function setAcross(next: boolean) {
    if (next === across) return
    across = next
    node.dataset.across = String(across)
    drawnSpecs = []
    drawnNodes = []
    tiles = []
    if (across) {
      groupShelf = store.shelf
      group = groupOfShelf(store.shelf)
      body.remove()
      node.append(tabs.node, scroll)
    } else {
      tabs.node.remove()
      scroll.remove()
      node.append(body)
    }
    update()
  }

  function update() {
    if (across) return updateAcross()
    const wanted = specs()
    // The list is the same list nearly every time it is asked for: choosing a
    // paper does not change a single row of it, and moving to another shelf
    // changes two. Rebuilding it meant two hundred and fifty rows and as many
    // icons parsed from markup, for a list that had not moved.
    const sameShape = wanted.length === drawnSpecs.length
      && wanted.every((spec, at) => shape(spec) === shape(drawnSpecs[at]))
    if (!sameShape) {
      clear(body)
      drawnNodes = wanted.map(build)
      body.append(lit, ...drawnNodes)
      drawnSpecs = wanted
      fitChips()
      placeLit(false)
      return
    }
    refresh(wanted)
    drawnSpecs = wanted
    placeLit(true)
  }

  /** The counts, the progress and which row is chosen, on rows already drawn. */
  function refresh(wanted: RowSpec[]) {
    for (const [at, spec] of wanted.entries()) {
      const node = drawnNodes[at]
      if (spec.kind === 'section' || spec.kind === 'hint') continue
      if (spec.count !== undefined) {
        const cell = node.querySelector('.row-count')
        const text = String(spec.count)
        if (cell && cell.textContent !== text) cell.textContent = text
      }
      if (spec.badge !== undefined) {
        const cell = node.querySelector('.row-badge')
        if (cell && cell.textContent !== spec.badge) cell.textContent = spec.badge
      }
      if (spec.countText !== undefined) {
        const cell = node.querySelector('.row-progress-text')
        if (cell && cell.textContent !== spec.countText) cell.textContent = spec.countText
        const ring = node.querySelector('.row-donut')
        const drawn = spec.donut === undefined ? '' : donut(spec.donut)
        if (ring && ring.innerHTML !== drawn) ring.innerHTML = drawn
        const fill = node.querySelector<HTMLElement>('.tile-bar-fill')
        if (fill && spec.donut !== undefined) fill.style.width = `${Math.round(Math.min(Math.max(spec.donut, 0), 1) * 100)}%`
      }
      if (spec.shelf) {
        const selected = String(same(store.shelf, spec.shelf))
        if (node.getAttribute('aria-selected') !== selected) node.setAttribute('aria-selected', selected)
      }
    }
  }

  /** The lit shape under the chosen row, in the shelf's colour. */
  function placeLit(travel: boolean) {
    const at = drawnSpecs.findIndex((spec) => spec.shelf && same(store.shelf, spec.shelf))
    const row = at >= 0 ? drawnNodes[at] : null
    if (!row || !row.isConnected || row.offsetHeight === 0) {
      lit.dataset.on = 'false'
      return
    }
    // A list rebuilt is not a row left: the shape is put, not sent.
    lit.classList.toggle('still', !travel || lit.dataset.on !== 'true')
    lit.dataset.on = 'true'
    lit.dataset.hue = drawnSpecs[at].hue ?? ''
    lit.style.transform = across ? `translate(${row.offsetLeft}px, ${row.offsetTop}px)` : `translateY(${row.offsetTop}px)`
    lit.style.height = `${row.offsetHeight}px`
    lit.style.left = across ? '0' : `${row.offsetLeft}px`
    lit.style.width = `${row.offsetWidth}px`
  }

  /**
   * A library's name shortened in the middle, as the Mac's chip is
   * (`truncationMode(.middle)`): «2026-1학기…강화학습» keeps the part that
   * tells one term from another, which an ellipsis at the end cut off.
   */
  function fitChips() {
    if (across) return
    for (const chip of body.querySelectorAll<HTMLElement>('.folder-name[data-full]')) {
      const full = chip.dataset.full ?? ''
      chip.textContent = full
      if (chip.scrollWidth <= chip.clientWidth + 1) continue
      const letters = [...full]
      let low = 1
      let high = letters.length - 1
      let best = `${letters[0] ?? ''}…`
      while (low <= high) {
        const keep = Math.floor((low + high) / 2)
        const head = Math.ceil(keep / 2)
        const tail = keep - head
        const text = `${letters.slice(0, head).join('')}…${tail > 0 ? letters.slice(-tail).join('') : ''}`
        chip.textContent = text
        if (chip.scrollWidth <= chip.clientWidth + 1) {
          best = text
          low = keep + 1
        } else {
          high = keep - 1
        }
      }
      chip.textContent = best
    }
  }

  // The column changes width by hand; the chips and the lit shape follow.
  new ResizeObserver(() => {
    if (across) return layoutTiles()
    fitChips()
    placeLit(false)
  }).observe(node)

  update()
  return {
    node,
    update,
    setAcross,
    /** A probe's group, kept nowhere. */
    setGroup: (next: ShelfGroup) => {
      group = next
      update()
    },
    /** What the band shows — for a probe. */
    across: () => ({
      across,
      group,
      tabs: [...tabs.node.querySelectorAll('.band-tab')].map((tab) => `${tab.getAttribute('aria-selected') === 'true' ? '● ' : ''}${tab.textContent}`),
      captions: [...flow.querySelectorAll('.shelf-caption')].map((one) => one.textContent),
      tray: flow.querySelector('.shelf-tray') !== null,
      steps: flow.querySelectorAll('.shelf-step').length,
      tiles: tiles.map(({ spec, node: tile }) => ({ key: spec.key, label: spec.label, x: tile.offsetLeft, y: tile.offsetTop, w: tile.offsetWidth, h: tile.offsetHeight, lit: tile.getAttribute('aria-selected') === 'true' })),
      width: flow.offsetWidth,
      room: scroll.clientWidth,
    }),
  }
}

export function basename(p: string): string {
  const parts = p.split(/[\\/]/).filter(Boolean)
  return parts[parts.length - 1] ?? p
}
