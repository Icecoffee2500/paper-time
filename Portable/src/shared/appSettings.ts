/**
 * What the app remembers between launches: its shape, its defaults, and how
 * a file on disk is read into it. Here rather than beside `main/settings.ts`
 * so the window reads the same type the file is written from, and so the
 * reading can be tested without Electron.
 */
import { DEFAULT_TINT_COLOR, pageTintFrom, tintColorFrom, type PageTint } from './pageTint.js'
import { migrateLegacyPanes } from './paneModel.js'

export interface Settings {
  libraryRoot: string | null
  /** Folders opened beside the first one, in the order they were added. */
  extraRoots: string[]
  recentLibraries: string[]
  window: { width: number; height: number; x?: number; y?: number; maximized?: boolean }
  panes: { sidebar: boolean; paperList: boolean; reader: boolean; inspector: boolean }
  /** `table`: the list column's width while it holds the table, which wants
   *  more room than a list of titles — kept apart so the notes keep theirs
   *  (the Mac's `tableColumnWidth`). */
  columns: {
    sidebar: number; paperList: number; inspector: number; table: number
    /** The bands' heights in a window that stands tall (1.1.3, the Mac's
     *  `stackedSidebarHeight` and its two fellows) — kept apart from the
     *  widths: a column 360 wide and a band 360 tall are not the same wish. */
    bandSidebar: number; bandPanes: number; bandInspector: number
  }
  inspectorTab: 'details' | 'marks' | 'note' | 'tools'
  sort: { field: 'title' | 'author' | 'year' | 'added' | 'opened'; ascending: boolean }
  /** 'system' follows the desktop; the other two are the reader's choice. */
  appearance: 'system' | 'light' | 'dark'
  /** Same shape as `appearance`: the desktop's locale, or the reader's word. */
  language: 'system' | 'ko' | 'en'
  /** A ground for the page and how the paper is drawn on it — the Mac's
   *  model (`shared/pageTint.ts`). */
  pageTint: PageTint
  /** The custom tint's ground, `#rrggbb`. */
  pageTintColor: string
  pageLayout: 'single' | 'continuous' | 'book'
  selectedPaperID: string | null
  /** Latex Suite's shortcuts in the note and on the cards. On unless turned off. */
  latexShortcuts: boolean
  /** Search by meaning in the palette, and the index it needs. On unless turned off. */
  semanticSearch: boolean
  /** Look papers up at doi.org, Crossref, OpenAlex and arXiv as they arrive — the Mac's `resolvesMetadataOnImport`. */
  resolveMetadataOnImport: boolean
  /** Sent to Crossref and OpenAlex, which answer faster when a request names a contact. Empty is none. */
  metadataContactEmail: string
  /** «Keep PDFs out of files»: a paper added by address is not written to
   *  the folder, and is fetched again each time it opens — for a company
   *  computer whose security agent swallows PDF files. Off unless turned on. */
  keepPDFsInMemory: boolean
  /** What stands under a title in the list — the Mac's `listSubtitleFields`. */
  listSubtitle: string
  /** «Protect Case in Titles» for the `.bib`. On unless turned off. */
  bibtexProtectCase: boolean
  /** The export sheet's starting preprint style and unverified choice (Settings → BibTeX). */
  bibtexPreprintStyle: string
  bibtexIncludeUnverified: boolean
  /** The folder the notes about no paper live in, when the reader chose one — the Mac's «Loose Notes» folder. */
  notesFolder: string | null
  /** The style the next shape is drawn in, as the element file writes a
   *  style (JSON) — the Mac keeps it across launches (`SketchState`). */
  sketchStyle: string | null
  /** The pen's and the highlighter's own colours and widths, and their two
   *  options — the Mac's `InkPresets`, as JSON (`shared/inkPresets.ts`). */
  inkPresets: string | null
  /** The keys somebody changed, by command, as JSON (`shared/shortcuts.ts`). */
  shortcuts: string | null
  /** The version whose What's New was seen — the sheet comes once per version (`seenReleaseNotesVersion`). */
  seenReleaseNotesVersion: string | null
  /** Look for a new version once a day at the page (`shared/updates.ts`). On unless turned off. */
  checkForUpdates: boolean
  /** «Skip This Version»: not announced again until a newer one. */
  skippedUpdateVersion: string | null
  /** The reading plan's board, as JSON: each shelf's view (list, table,
   *  calendar), the table's columns and sort, the plan's grouping, and the
   *  last «Spread Evenly» (`renderer/plans.ts`). */
  planBoard: string | null
  /** The widths the board's columns were dragged to, by column, as JSON —
   *  one map for every table (`renderer/ui/planBoard.ts`, the Mac's
   *  `boardColumnWidths`). A probe neither reads nor writes it. */
  boardColumnWidths: string | null
  /** How the slip-box's lists are ordered: `edited`, `created` or `title`
   *  (`shared/noteAreas.ts`, the Mac's `slipBoxNoteOrder`). */
  slipBoxNoteOrder: string
  /** Which sources' notes 문헌 노트 shows — `paper`, `book`, `document`, or
   *  '' for all of them (the Mac's `literatureNoteKind`). */
  literatureNoteKind: string
  /** The window's row of panes — which, in which order, their widths — and
   *  where the inspector is, docked or floating, as JSON
   *  (`shared/paneModel.ts`, 1.1). A probe neither reads nor writes it. */
  paneRow: string | null
  /** A project page's steps: `board` or `timeline` (the Mac's `projectView`). */
  projectView: string
}

export const DEFAULTS: Settings = {
  libraryRoot: null,
  extraRoots: [],
  recentLibraries: [],
  window: { width: 1440, height: 900 },
  panes: { sidebar: true, paperList: true, reader: true, inspector: true },
  columns: { sidebar: 232, paperList: 320, inspector: 360, table: 620, bandSidebar: 166, bandPanes: 348, bandInspector: 220 },
  inspectorTab: 'details',
  sort: { field: 'added', ascending: false },
  appearance: 'system',
  language: 'system',
  pageTint: 'none',
  pageTintColor: DEFAULT_TINT_COLOR,
  pageLayout: 'continuous',
  selectedPaperID: null,
  latexShortcuts: true,
  semanticSearch: true,
  resolveMetadataOnImport: true,
  metadataContactEmail: '',
  keepPDFsInMemory: false,
  listSubtitle: 'authors,year,venue',
  bibtexProtectCase: true,
  bibtexPreprintStyle: 'eprint',
  bibtexIncludeUnverified: false,
  notesFolder: null,
  sketchStyle: null,
  inkPresets: null,
  shortcuts: null,
  seenReleaseNotesVersion: null,
  checkForUpdates: true,
  skippedUpdateVersion: null,
  planBoard: null,
  boardColumnWidths: null,
  slipBoxNoteOrder: 'edited',
  literatureNoteKind: '',
  paneRow: null,
  projectView: 'board',
}

/** What the file says, over the defaults, each group merged key by key. */
export function fromFile(raw: Partial<Settings>): Settings {
  if (!raw || typeof raw !== 'object' || Array.isArray(raw)) throw new Error('settings.json is not an object')
  // The arrangement before there was a row — each place's panes and the
  // companion beside them (1.1's first days) — carried into the row once, and
  // the old keys left behind: the next write leaves them out of the file.
  const { workspaceArrangements, ...kept } = raw as Partial<Settings> & { workspaceArrangements?: unknown }
  const { companion: _companion, ...columns } = (raw.columns ?? {}) as Record<string, unknown>
  const paneRow = typeof raw.paneRow === 'string' ? raw.paneRow : migrateLegacyPanes({ workspaceArrangements, columns: raw.columns, panes: raw.panes })
  return {
    ...DEFAULTS,
    ...kept,
    paneRow,
    extraRoots: Array.isArray(raw.extraRoots) ? raw.extraRoots.filter((one) => typeof one === 'string') : [],
    recentLibraries: Array.isArray(raw.recentLibraries) ? raw.recentLibraries.filter((one) => typeof one === 'string') : [],
    libraryRoot: typeof raw.libraryRoot === 'string' ? raw.libraryRoot : null,
    window: { ...DEFAULTS.window, ...raw.window },
    panes: { ...DEFAULTS.panes, ...raw.panes },
    columns: { ...DEFAULTS.columns, ...(columns as Partial<Settings['columns']>) },
    sort: { ...DEFAULTS.sort, ...raw.sort },
    // The old four washes under their new names: «grey» was a paler white
    // and is Paper White now, «night» a blue-grey multiplied over black
    // words and is Dimmed. Read that way rather than rewritten, so the file
    // changes only when somebody next changes a setting.
    pageTint: pageTintFrom(raw.pageTint),
    pageTintColor: tintColorFrom(raw.pageTintColor),
  }
}


/**
 * A patch from the window, kept to the keys the file has and the kinds of
 * value they hold — a window that sent `{ window: { width: NaN } }` used to
 * write it, and the next launch opened a window of no size.
 */
export function acceptedPatch(patch: Record<string, unknown>): Partial<Settings> {
  const out: Record<string, unknown> = {}
  for (const [key, value] of Object.entries(patch ?? {})) {
    if (!(key in DEFAULTS)) continue
    const known = (DEFAULTS as unknown as Record<string, unknown>)[key]
    if (value === null) {
      if (known === null) out[key] = null
      continue
    }
    if (known === null) {
      if (typeof value === 'string') out[key] = value
      continue
    }
    if (Array.isArray(known)) {
      if (Array.isArray(value)) out[key] = value.filter((one) => typeof one === 'string')
      continue
    }
    if (typeof known === 'object') {
      if (!value || typeof value !== 'object' || Array.isArray(value)) continue
      const group: Record<string, unknown> = {}
      for (const [inner, one] of Object.entries(value)) {
        if (typeof one === 'number' && !Number.isFinite(one)) continue
        group[inner] = one
      }
      out[key] = group
      continue
    }
    if (typeof value === typeof known) out[key] = value
  }
  return out as Partial<Settings>
}
