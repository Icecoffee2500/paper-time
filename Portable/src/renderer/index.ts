/**
 * The window.
 *
 * Four panels on a ground, a toolbar above them, and the keys that drive the
 * lot. The arrangement is the Mac's, because a person who reads on one
 * machine and writes on another should not have to find anything twice. A
 * window opened for one paper (`--papertime-paper=<id>`) is this same page
 * showing only that reader.
 *
 * This file builds the panes, hands each the actions it offers, and says
 * which pane redraws when what changes. The actions live beside it:
 * `library.ts` (reading and the folders), `actions/*` (what is done to a
 * paper, which papers are open, notes, search), `pageArea.ts` (the readers),
 * `layout.ts` (the columns), `settingsController.ts`, `keys.ts`,
 * `commands.ts` (the menu and the main process's events), `dockDrop.ts`,
 * `listSearch.ts`, `probe.ts`.
 */
import { installUpdateNotice } from './ui/updateNotice.js'
import { copyText } from './ui/clipboard.js'
import { call, platform } from './bridge.js'
import { el } from './dom.js'
// Imported for its side effect: the sheet registers its own ⌥⌘/ so nothing
// in the shell has to know it exists.
import './ui/feedback.js'
import { changed, readerState, setShelf, store, subscribe, type InspectorTab, type Shelf, type SketchTool } from './state.js'
import { shell, solo } from './shell.js'
import { buildToolbar, showMenu, toast } from './ui/toolbar.js'
import { buildSidebar } from './ui/sidebar.js'
import { buildPaperList } from './ui/paperList.js'
import { buildInspector, flushInspector } from './ui/inspector.js'
import { buildSlipBox } from './ui/slipBox.js'
import { buildSetup } from './ui/setup.js'
import { buildSketchRack } from './ui/sketchToolbar.js'
import { refreshOpenPapers } from './ui/openPapers.js'
import { flushPositions, focused, reconcileReaders, refreshQuoteLinksSoon, relayoutReadersSoon } from './pageArea.js'
import {
  addLibraryFolder, addPapers, adoptLoose, chooseLibrary, newCollection, newTag, openLibraryAt, reload, removeLibraryFolder, start,
} from './library.js'
import {
  acceptCandidate, attach, attachmentsMenu, copyKey, detach, editMeta, editState, fileUnder, paperMenu, renamePaper, setKind,
  statusMenu, suggestedParentFor, toggleFavorite,
} from './actions/paper.js'
import {
  closePaper, extendSelection, goBack, goForward, keepPaper, openAnchor, pickPaper, selectAllPapers, showPaper, stepPaper,
  stepPaperTo,
} from './actions/openPapers.js'
import { openAnchorFromSlipBox, openNote, openNoteFromSearch } from './actions/notes.js'
import { openPassage, openSearch } from './actions/search.js'
import { clearSearchResults, installListSearch, scanListText } from './listSearch.js'
import { installTheme, openSettings, saveSettings, setInspectorTab } from './settingsController.js'
import { formatCenter } from './ui/noteFormatCenter.js'
import {
  ensureListPane, fitListColumn, inspectorChoices, installPanes, layoutPanes, lendListColumn, openBeside, returnListColumn, revealPane, setPaneNote, syncBoard,
  syncListSlot, togglePane,
} from './layout.js'
import { buildProjects } from './ui/projects.js'
import { markPaneViews, setPaneViewActions, shelfContent, shelfOfContent, updatePaneViews } from './ui/paneViews.js'
import { revealNoteInSlipBox } from './actions/notes.js'
import { buildPlanBoard } from './ui/planBoard.js'
import { closePlanPop } from './ui/planPopovers.js'
import { boardVisible, watchTheDay } from './plans.js'
import { applyUndo, installKeys, pickTool } from './keys.js'
import { installMainEvents } from './commands.js'
import { installDockDrop, installFileDrop } from './dockDrop.js'
import { installRejectionNotice } from './notices.js'
import { watchSketchClipboard } from './ui/sketch/commands.js'
import { onNoteWriteFailed } from './notesModel.js'
import { installSheetModality } from './ui/sheet.js'
import { installProbeSurface } from './probe.js'
import { showMoreMenu } from './moreMenu.js'
import { L } from '../shared/lang.js'
import { authorShelf, isPinned, isSlipBoxShelf } from './state.js'
import { closeProjectPops } from './ui/projects.js'

document.body.dataset.platform = platform
if (solo) document.body.dataset.solo = 'true'

const root = document.getElementById('root')!
shell.panes = el('div', { class: 'panes' })
shell.listSlot = el('div', { class: 'pane-slot' })

// ---------------------------------------------------------------- the panes

/** A shelf shown in the list's pane — which comes, at the left, when the row has none (1.1). */
const chooseShelf = (shelf: Shelf) => {
  ensureListPane()
  setShelf(shelf)
  changed('shelf')
}

shell.sidebar = buildSidebar({
  select: chooseShelf,
  addFolder: () => void addLibraryFolder(),
  removeFolder: (folder) => void removeLibraryFolder(folder),
  newCollection: () => void newCollection(),
  newTag: () => void newTag(),
  clearSearch: () => clearSearchResults(),
  revealFolder: (folder) => void call('library:revealFolder', { root: folder }),
  file: (paperIDs, shelf) => void fileUnder(paperIDs, shelf),
})

shell.paperList = buildPaperList({
  chooseLibrary: () => void chooseLibrary(),
  open: (id) => void showPaper(id),
  pick: (id, mode) => pickPaper(id, mode),
  extend: (by) => extendSelection(by),
  selectAll: () => selectAllPapers(),
  stepTo: (index) => stepPaperTo(index),
  openSearch: () => openSearch(),
  statusMenu,
  attachments: attachmentsMenu,
  attach: (children, parent) => void attach(children, parent),
  toggleFavorite: (id) => void toggleFavorite(id),
  togglePin: (id) => {
    if (isPinned(id)) closePaper(id)
    else keepPaper(id, true)
  },
  close: (id) => closePaper(id),
  contextMenu: paperMenu,
  addPapers: () => void addPapers(),
  adoptLoose: () => void adoptLoose(),
  refresh: () => void reload(),
  openPassage: (hit, byMeaning) => void openPassage(hit, byMeaning ? '' : store.searchQuery),
  openNote: (id, words) => openNoteFromSearch(id, words),
  step: (by) => stepPaper(by),
})

/** The slip-box, shown while the sidebar's «Notes» row is chosen: the list
 *  of notes in the list column and the open note in the page area. */
shell.slipBox = buildSlipBox({
  paper: (id) => store.papers.find((entry) => entry.id === id),
  openAnchor: (place) => void openAnchorFromSlipBox(place),
  openNote: (id) => void openNote(id),
  saveListSettings: (patch) => saveSettings(patch),
})

// The note's format is in the inspector's Tools, where the drawing's is: the
// brush in a note's header brings that tab forward.
formatCenter.setDoor(() => {
  setInspectorTab('tools')
  revealPane('inspector')
  shell.inspector.update()
})

shell.inspector = buildInspector({
  editMeta: (id, patch) => void editMeta(id, patch),
  editState: (id, patch) => void editState(id, patch),
  newTag: (id) => void newTag(id),
  setTab: (tab) => setInspectorTab(tab),
  reveal: (id) => void call('paper:reveal', { id }),
  rename: renamePaper,
  copyKey: (id) => void copyKey(id),
  setKind: (id, kind) => void setKind(id, kind),
  openAuthor: (name) => {
    const shelf = authorShelf(name)
    if (shelf) chooseShelf(shelf)
  },
  sketchChanged: () => {
    changed('sketch')
    // The style the next shape gets, kept for the next launch.
    saveSettings({ sketchStyle: JSON.stringify(store.sketch.style.encode()), inkPresets: JSON.stringify(store.sketch.presets) }, { soon: true })
  },
  marks: () => {
    const reader = focused()
    if (!reader) return []
    return reader.marksLoaded ? reader.marksList() : null
  },
  showMarksTab: () => {
    // The Mac's `revealedMarkID`: the inspector shows, on its Marks tab.
    setInspectorTab('marks')
    revealPane('inspector')
  },
  revealMark: (pageIndex, id) => void focused()?.revealMark(pageIndex, id),
  removeMark: (pageIndex, id) => focused()?.removeMark(pageIndex, id),
  commentMark: (pageIndex, id, comment) => focused()?.setMarkComment(pageIndex, id, comment),
  copyText: (text) => {
    if (!text) return
    void copyText(text).then((copied) => toast(copied ? L('복사했어요', 'Copied') : L('복사하지 못했어요', "Paper Time couldn't copy that.")))
  },
  markMenu: (anchor, entries) => showMenu(anchor, entries),
  openNote: (id) => void openNote(id),
  open: (id) => void showPaper(id),
  detach: (id) => void detach(id),
  attach: (child, parent) => void attach(child, parent),
  suggestedParent: (id) => suggestedParentFor(id),
  acceptCandidate: (id, candidate) => void acceptCandidate(id, candidate),
  provenance: (id) => call('paper:provenance', { id }),
  paste: () => call('clipboard:read'),
  openAnchor: (place) => void openAnchor(place),
})

/**
 * The rack picks the tool and works the undo stack; everything that acts on
 * the selection goes through `sketchEditor.current`, the view over the page
 * that holds it (`sketchInput.ts`), so the rack, the Tools tab and the keys
 * are three ways of saying the same thing to one place.
 */
shell.setup = buildSetup({
  choose: () => void chooseLibrary(),
  open: (root) => void openLibraryAt(root),
  retry: () => { if (store.unavailable) void openLibraryAt(store.unavailable.root) },
  suggestions: () => call('library:suggestions'),
})

// --------------------------------------------- pinned panes and the projects

/**
 * A paper pressed in a pinned pane, or among a project's materials: on the
 * page, beside the pane it was pressed in (1.1). In the slip-box and the
 * projects the paper takes the page with the note or the project where the
 * list was — the way following a passage out of a note puts it.
 */
async function openPaperFrom(paneID: string | null, id: string) {
  if (paneID) store.activePane = paneID
  const shelf = store.shelf
  if (isSlipBoxShelf(shelf) || shelf.kind === 'projects') {
    store.slipBox.paperID = id
    lendListColumn()
    revealPane('reader')
    changed('shelf')
    if (store.selectedID !== id) await showPaper(id)
    else {
      reconcileReaders()
      changed('reader')
    }
    keepPaper(id)
    return
  }
  await showPaper(id)
  keepPaper(id)
}

/** Whether a pane of papers stands in the row — a project's materials are dragged from one. */
const papersPaneOpen = () => store.row.panes.some((pane) => {
  const shelf = shelfOfContent(pane.content)
  return Boolean(shelf && shelf.kind !== 'notes' && shelf.kind !== 'knowledge' && shelf.kind !== 'projects')
})

const projectActions = {
  // A note the project draws on, in a note pane beside it.
  openNote: (id: string) => openBeside({ kind: 'note', note: id }),
  openPlan: (id: string) => chooseShelf({ kind: 'plan', id }),
  // The papers, in a pane of their own beside the project, to drag from.
  showPapers: () => openBeside(shelfContent({ kind: 'kind', of: 'paper' })),
  papersShown: papersPaneOpen,
  listShown: () => store.settings.panes.paperList,
}

shell.projects = buildProjects({ ...projectActions, openPaper: (id) => void openPaperFrom(null, id) })

setPaneViewActions({
  openPaper: (paneID, id) => void openPaperFrom(paneID, id),
  openNote: (id) => revealNoteInSlipBox(id),
  setNote: (paneID, id) => setPaneNote(paneID, id),
  openAnchor: (place) => void openAnchor(place),
  refresh: () => void reload(),
  adoptLoose: () => void adoptLoose(),
  project: projectActions,
})

shell.inspector.node.classList.add('inspector-panel')

shell.board = buildPlanBoard({
  refresh: () => void reload(),
  adoptLoose: () => void adoptLoose(),
})

shell.rack = buildSketchRack({
  setTool: (tool: SketchTool) => pickTool(tool),
  undo: () => applyUndo(false),
  redo: () => applyUndo(true),
})

shell.toolbar = buildToolbar({
  togglePane,
  back: () => goBack(),
  forward: () => goForward(),
  search: () => openSearch(),
  addPapers: () => void addPapers(),
  setInspectorTab: (tab: InspectorTab) => setInspectorTab(tab),
  // Its other way, a right-click away: docked or floating.
  inspectorMenu: (anchor) => showMenu(anchor, inspectorChoices()),
  moreMenu: showMoreMenu,
  settings: () => openSettings(),
  minimize: () => void call('window:minimize'),
  toggleMaximize: () => void call('window:toggleMaximize'),
  close: () => void call('window:close'),
})

root.append(shell.toolbar.node, shell.panes)

// ------------------------------------------------------------- redrawing

let wasDrawing = false
/** The inspector's tab before the pen came out, to go back to. */
let tabBeforeDrawing: InspectorTab | null = null

/** Picking up the pen brings the Tools tab forward, as it does on the Mac,
 *  and putting it down gives the panel back — the tab that was showing
 *  before, unless another was chosen with the pen in hand. */
function followThePen() {
  const drawing = readerState().drawing
  if (drawing && !wasDrawing) {
    // The Tools tab is the drawing's again.
    formatCenter.yielded()
    if (store.settings.inspectorTab !== 'tools') {
      tabBeforeDrawing = store.settings.inspectorTab
      store.settings.inspectorTab = 'tools'
      saveSettings({ inspectorTab: 'tools' })
    }
    // The Tools tab is where the drawing's style is set. Not in focus mode,
    // which hid the inspector on purpose.
    revealPane('inspector')
  } else if (!drawing && wasDrawing) {
    if (store.settings.inspectorTab === 'tools' && tabBeforeDrawing) {
      store.settings.inspectorTab = tabBeforeDrawing
      saveSettings({ inspectorTab: tabBeforeDrawing })
      shell.inspector.update()
    }
    tabBeforeDrawing = null
  }
  wasDrawing = drawing
}

/**
 * The rack, the Tools tab and the selection's handles, once a frame. A
 * marquee sweeps the selection on every pointer move, and each move used to
 * build the rack and the whole Tools tab again and draw every page of the
 * paper — sixty times a second, for a box being dragged.
 */
let drawingFrame = 0

function drawingSoon() {
  if (drawingFrame) return
  drawingFrame = requestAnimationFrame(() => {
    drawingFrame = 0
    shell.rack.update()
    if (store.settings.inspectorTab === 'tools') shell.inspector.update()
    const reader = focused()
    reader?.redrawOverlays()
    reader?.update()
  })
}

subscribe((keys) => {
  const onNotesShelf = isSlipBoxShelf(store.shelf) && !solo
  if (keys.has('shelf')) {
    closePlanPop()
    closeProjectPops()
    // The list's pane lent to a paper opened from the slip-box goes back with it.
    if (store.slipBox.paperID === null) returnListColumn()
    syncListSlot()
    // The board comes, goes or moves with the shelf's view; it draws itself as it comes.
    syncBoard()
    reconcileReaders()
  } else if (keys.has('papers')) {
    // The first papers arriving put the table where the list's setup was.
    syncBoard()
  }
  if (boardVisible()) {
    if (keys.has('papers') || keys.has('shelf') || keys.has('notes')) shell.board.update()
    else if (keys.has('selection')) shell.board.mark()
  }
  // On the slip-box the paper chosen is what the pen writes a literature
  // note on, and another window may have changed the list's order.
  if (onNotesShelf && (keys.has('selection') || keys.has('settings')) && !keys.has('notes') && !keys.has('slipBox') && !keys.has('papers')) {
    shell.slipBox.update()
  }
  if (keys.has('notes') || keys.has('slipBox') || keys.has('papers')) {
    if (onNotesShelf) {
      // A note typed into changes the list and nothing in the page area:
      // the readers are asked again only when the slip-box itself moved.
      // (`reconcileReaders` updated the slip-box a second time.)
      if (keys.has('slipBox') || keys.has('papers')) {
        syncListSlot()
        reconcileReaders()
      }
      shell.slipBox.update()
    }
    if (keys.has('notes') && store.settings.inspectorTab === 'note') shell.inspector.update()
    if (keys.has('notes')) shell.sidebar.update()
    // The rules beside quoted passages follow the notes they are read from.
    if (keys.has('notes') || keys.has('papers')) refreshQuoteLinksSoon()
  }
  if (keys.has('shelf') || keys.has('papers')) scanListText()
  if (keys.has('papers') || keys.has('shelf') || keys.has('selection')) {
    shell.sidebar.update()
    shell.paperList.update()
    shell.inspector.update()
    refreshOpenPapers()
  } else if (keys.has('searchResults')) {
    shell.paperList.update()
  }
  if (keys.has('inspector')) shell.inspector.update()
  // The projects, and the pinned panes beside whatever is in front (1.1).
  const onProjects = store.shelf.kind === 'projects' && !solo
  if (keys.has('projects')) shell.sidebar.update()
  if (onProjects && (keys.has('projects') || keys.has('papers') || keys.has('notes') || keys.has('settings'))) shell.projects.update()
  if (keys.has('panes') || keys.has('papers') || keys.has('notes') || keys.has('projects') || keys.has('settings')) updatePaneViews()
  else if (keys.has('selection')) markPaneViews()
  if (keys.has('marks') && store.settings.inspectorTab === 'marks') shell.inspector.update()
  if (keys.has('sketch')) {
    followThePen()
    drawingSoon()
  }
  if (keys.has('reader')) focused()?.update()
  shell.toolbar.update()
  tellMenu()
})

/** What the menu bar should say for this window — sent when it changes. */
let menuSaid = ''

function tellMenu() {
  const state = {
    panes: { ...store.settings.panes },
    inspectorFloats: store.inspectorPlace.floating,
    focus: store.focus.on,
    hasPaper: Boolean(store.selectedID && focused()),
    layout: store.settings.pageLayout,
  }
  const said = JSON.stringify(state)
  if (said === menuSaid) return
  menuSaid = said
  void call('menu:state', state).catch(() => undefined)
}

// Coming to the front, this window speaks for the menu bar again.
window.addEventListener('focus', () => {
  menuSaid = ''
  tellMenu()
})

// ------------------------------------------------------------------- start

installRejectionNotice()
installUpdateNotice()
watchTheDay()
watchSketchClipboard()
// A note the disk would not take stays in hand and is written with the next
// change; said once, in the app's voice (`NotesModel.write`).
onNoteWriteFailed((id, reason) => {
  console.error('note write -', id, reason)
  toast(L('노트를 저장하지 못했어요. 저장할 수 있을 때까지 여기 있어요.', "Paper Time couldn't save the note. It stays here until it can."))
})
installSheetModality()
installTheme()
installKeys()
installDockDrop()
installFileDrop()
installListSearch()
installMainEvents()
// The table in the list's column gives way to the page as the window
// narrows, and has its width back as it widens (`fitListColumn`).
window.addEventListener('resize', () => {
  fitListColumn()
  relayoutReadersSoon()
})
// Where each paper was left, written as the window goes.
window.addEventListener('beforeunload', () => {
  flushInspector()
  void flushPositions()
})
installProbeSurface()
installPanes()
layoutPanes()
void start()
