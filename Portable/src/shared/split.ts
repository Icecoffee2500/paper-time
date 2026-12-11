/**
 * Papers side by side: up to four in the page area, in a left column and,
 * when there is one, a right column, each of one or two panes.
 *
 * The same rules as the Mac's `SplitArrangement` — what was in a zone slides
 * to the other half of its column, what there is no room for leaves the
 * arrangement and stays open in the list — so a person who tiles papers on
 * one machine finds the same tiling on the other.
 */

export type DockZone = 'left' | 'right' | 'topLeft' | 'topRight' | 'bottomLeft' | 'bottomRight'

export const DOCK_ZONES: DockZone[] = ['left', 'right', 'topLeft', 'topRight', 'bottomLeft', 'bottomRight']

/**
 * A pane is named by a key, not by its paper: the same paper may stand in
 * two panes at once (one at the figure, one at the text that cites it). The
 * first pane of a paper is keyed by the paper's id alone, so everything that
 * knew a pane by its paper still does; a second pane of the same paper is
 * `<paper>@2`, a third `<paper>@3` (`freshPaneKey`), and `paperOfPane` gives
 * the paper back. The Mac's `SplitArrangement.Pane` carries the same two.
 */
export interface SplitColumn {
  top: string
  bottom?: string
}

/** The paper a pane shows. */
export function paperOfPane(key: string): string {
  const at = key.indexOf('@')
  return at < 0 ? key : key.slice(0, at)
}

/** A key for one more pane of `paper`: the paper's own id while it has no pane, `<paper>@n` after that. */
export function freshPaneKey(arrangement: SplitArrangement | null, paper: string): string {
  const taken = new Set(arrangement ? splitPapers(arrangement) : [])
  if (!taken.has(paper)) return paper
  let n = 2
  while (taken.has(`${paper}@${n}`)) n += 1
  return `${paper}@${n}`
}

/** The panes showing `paper`, in the arrangement's order. */
export function splitPanesOf(arrangement: SplitArrangement, paper: string): string[] {
  return splitPapers(arrangement).filter((key) => paperOfPane(key) === paper)
}

export function splitContainsPaper(arrangement: SplitArrangement, paper: string): boolean {
  return splitPanesOf(arrangement, paper).length > 0
}

/** Every pane of `paper` taken out, closing up the space they leave. */
export function splitRemovePaper(arrangement: SplitArrangement, paper: string): SplitArrangement {
  let next = arrangement
  for (const key of splitPanesOf(arrangement, paper)) next = splitRemove(next, key)
  return next
}

export interface SplitArrangement {
  left: SplitColumn
  right?: SplitColumn
}

function columnPapers(column: SplitColumn | undefined): string[] {
  if (!column) return []
  return column.bottom ? [column.top, column.bottom] : [column.top]
}

function column(ids: string[]): SplitColumn | undefined {
  if (ids.length === 0) return undefined
  return ids.length > 1 ? { top: ids[0], bottom: ids[1] } : { top: ids[0] }
}

/** Every pane's key in the arrangement, left column first, top before bottom (`paperOfPane` for the papers). */
export function splitPapers(arrangement: SplitArrangement): string[] {
  return [...columnPapers(arrangement.left), ...columnPapers(arrangement.right)]
}

export function splitContains(arrangement: SplitArrangement, id: string): boolean {
  return splitPapers(arrangement).includes(id)
}

/** Takes a paper out, closing up the space it leaves. */
export function splitRemove(arrangement: SplitArrangement, id: string): SplitArrangement {
  const columns = [arrangement.left, arrangement.right]
    .filter((c): c is SplitColumn => Boolean(c))
    .map((c) => column(columnPapers(c).filter((paper) => paper !== id)))
    .filter((c): c is SplitColumn => Boolean(c))
  if (columns.length === 0) return arrangement
  return { left: columns[0], right: columns[1] }
}

/**
 * Puts a pane into a zone — a new one, or one already in the arrangement,
 * which moves. What was there slides to the other half of its column; what
 * there is no room for leaves the arrangement.
 */
export function splitDock(arrangement: SplitArrangement, id: string, zone: DockZone): SplitArrangement {
  const leftIDs = columnPapers(arrangement.left).filter((paper) => paper !== id)
  const rightIDs = columnPapers(arrangement.right).filter((paper) => paper !== id)
  const others = [...leftIDs, ...rightIDs]
  switch (zone) {
    case 'left':
      return { left: { top: id }, right: column(others.slice(0, 2)) }
    case 'right': {
      const rest = column(others.slice(0, 2))
      return rest ? { left: rest, right: { top: id } } : { left: { top: id } }
    }
    case 'topLeft':
    case 'bottomLeft': {
      const kept = leftIDs.slice(0, 1)
      const spill = leftIDs.slice(1)
      const placed = column(zone === 'topLeft' ? [id, ...kept] : [...kept, id])!
      return { left: placed, right: column([...rightIDs, ...spill].slice(0, 2)) }
    }
    case 'topRight':
    case 'bottomRight': {
      const kept = rightIDs.slice(0, 1)
      const spill = rightIDs.slice(1)
      const placed = column(zone === 'topRight' ? [id, ...kept] : [...kept, id])!
      const rest = column([...leftIDs, ...spill].slice(0, 2))
      return rest ? { left: rest, right: placed } : { left: placed }
    }
  }
}

export interface Size { width: number; height: number }
export interface Rect { x: number; y: number; width: number; height: number }

/** A point, a size or a rectangle with its axes swapped — the page area of a tall window read as a wide one, where the zones are worked out (the Mac's `DockZoneOverlay.swapped`). */
function swappedSize(size: Size): Size { return { width: size.height, height: size.width } }
function swappedRect(rect: Rect): Rect { return { x: rect.y, y: rect.x, width: rect.height, height: rect.width } }

/**
 * The zone a point in the page area asks for: the outer 30% of the width on
 * either side, split into a top, a middle and a bottom third; and in the
 * middle, a strip along the top and one along the foot (22% of the height)
 * — the paper above or below the one open, a column of two. The rest of the
 * middle is no zone — a drop there does nothing, so a drag that wanders over
 * the page does not rearrange it.
 *
 * `turned` is a window that stands tall (1.1.3, the Mac's
 * `DockZoneOverlay.zone(at:in:turned:)`): the arrangement is drawn on its
 * side — the left column is the top row — so the same computation is asked
 * with the axes swapped.
 */
export function zoneAt(x: number, y: number, size: Size, turned = false): DockZone | null {
  if (turned) return zoneAt(y, x, swappedSize(size))
  if (!(size.width > 0) || !(size.height > 0)) return null
  const fx = x / size.width
  const fy = y / size.height
  const onLeft = fx < 0.3
  const onRight = fx > 0.7
  if (!onLeft && !onRight) {
    if (fy < 0.22) return 'topLeft'
    if (fy > 0.78) return 'bottomLeft'
    return null
  }
  if (fy < 0.33) return onLeft ? 'topLeft' : 'topRight'
  if (fy > 0.67) return onLeft ? 'bottomLeft' : 'bottomRight'
  return onLeft ? 'left' : 'right'
}

/** Where the zone is drawn while a paper is dragged over it — turned with the window. */
export function zoneRect(zone: DockZone, size: Size, turned = false): Rect {
  if (turned) return swappedRect(zoneRect(zone, swappedSize(size)))
  const inset = 8
  const w = size.width
  const h = size.height
  const half = w / 2 - inset * 1.5
  const quarter = h / 2 - inset * 1.5
  switch (zone) {
    case 'left': return { x: inset, y: inset, width: half, height: h - inset * 2 }
    case 'right': return { x: w / 2 + inset / 2, y: inset, width: half, height: h - inset * 2 }
    case 'topLeft': return { x: inset, y: inset, width: half, height: quarter }
    case 'topRight': return { x: w / 2 + inset / 2, y: inset, width: half, height: quarter }
    case 'bottomLeft': return { x: inset, y: h / 2 + inset / 2, width: half, height: quarter }
    case 'bottomRight': return { x: w / 2 + inset / 2, y: h / 2 + inset / 2, width: half, height: quarter }
  }
}

/**
 * A paper over the other, or under it, with one open: the half of the page,
 * its whole width — the left or the right half, turned (the Mac's
 * `DockZoneOverlay.half`).
 */
export function halfRect(above: boolean, size: Size, turned = false): Rect {
  const inset = 8
  const wide = turned ? swappedSize(size) : size
  const rect = { x: inset, y: above ? inset : wide.height / 2 + inset / 2, width: wide.width - inset * 2, height: wide.height / 2 - inset * 1.5 }
  return turned ? swappedRect(rect) : rect
}

/**
 * Whether a zone, with one paper open (`alone`), makes a column of two: the
 * paper dropped over or under the one shown, which is drawn as a half of the
 * page rather than a quarter.
 */
export function zoneStacks(zone: DockZone, alone: boolean): boolean {
  return alone && (zone === 'topLeft' || zone === 'bottomLeft')
}

/**
 * Where on the page a zone puts the paper, as a person sees it — what its
 * words say. In a wide window the first column is the left; turned, it is
 * the top. A column of two beside one paper is above and below, and turned,
 * left and right.
 */
export function zonePlace(zone: DockZone, alone: boolean, turned: boolean): 'left' | 'right' | 'above' | 'below' {
  if (zoneStacks(zone, alone)) {
    const first = zone === 'topLeft'
    return turned ? (first ? 'left' : 'right') : (first ? 'above' : 'below')
  }
  const first = zoneSide(zone) === 'left'
  return turned ? (first ? 'above' : 'below') : (first ? 'left' : 'right')
}

/** Where a zone is lit: `zoneRect`, or the half of the page when it stacks. */
export function zoneFrame(zone: DockZone, size: Size, alone: boolean, turned = false): Rect {
  return zoneStacks(zone, alone) ? halfRect(zone === 'topLeft', size, turned) : zoneRect(zone, size, turned)
}

/** A pane's paper replaced: the key `from` becomes `to`, in the same place. */
export function splitReplace(arrangement: SplitArrangement, from: string, to: string): SplitArrangement {
  const swap = (column: SplitColumn | undefined) => column && {
    top: column.top === from ? to : column.top,
    ...(column.bottom ? { bottom: column.bottom === from ? to : column.bottom } : {}),
  }
  return { left: swap(arrangement.left)!, right: swap(arrangement.right) }
}

/** Two panes trade places — a side-by-side pane dragged by its title onto another (the Mac's `open(_:inPane:moving:)`). */
export function splitSwap(arrangement: SplitArrangement, a: string, b: string): SplitArrangement {
  if (a === b || !splitContains(arrangement, a) || !splitContains(arrangement, b)) return arrangement
  const trade = (key: string) => (key === a ? b : key === b ? a : key)
  const swap = (column: SplitColumn | undefined) => column && {
    top: trade(column.top),
    ...(column.bottom ? { bottom: trade(column.bottom) } : {}),
  }
  return { left: swap(arrangement.left)!, right: swap(arrangement.right) }
}

/**
 * Where a paper dragged over the page would land (the Mac's
 * `DockDropDelegate.target`, 2026-11-18): a new pane at an edge, or in place
 * of a pane's paper — `pane` null is the one reader, when nothing stands
 * side by side.
 */
export type DockTarget = { kind: 'zone'; zone: DockZone } | { kind: 'open'; pane: string | null }

/**
 * One reader: the outer three tenths on either side make a new pane (a half,
 * or a quarter at the top or the bottom), the middle of the top or the foot
 * puts it above or below, the rest opens here, in place of the paper shown.
 * `turned` (a tall window) reads all of it with the axes swapped. Side by side: a thin strip at either outer edge adds a
 * pane while there are fewer than four, and anywhere else is the pane under
 * the pointer — its paper is replaced. In a gap between panes, the nearest.
 * `frames` are the side-by-side panes' boxes in the page's own coordinates.
 */
export function dockTarget(x: number, y: number, size: Size, arrangement: SplitArrangement | null, frames: Record<string, Rect>, turned = false): DockTarget | null {
  if (!(size.width > 0) || !(size.height > 0)) return null
  if (!arrangement) {
    const zone = zoneAt(x, y, size, turned)
    return zone ? { kind: 'zone', zone } : { kind: 'open', pane: null }
  }
  const keys = splitPapers(arrangement)
  // Turned, the strips that add a pane are along the top and the foot.
  const fx = turned ? y / size.height : x / size.width
  const fy = turned ? x / size.width : y / size.height
  if (keys.length < 4 && (fx < 0.1 || fx > 0.9)) {
    const left = fx < 0.1
    if (fy < 0.33) return { kind: 'zone', zone: left ? 'topLeft' : 'topRight' }
    if (fy > 0.67) return { kind: 'zone', zone: left ? 'bottomLeft' : 'bottomRight' }
    return { kind: 'zone', zone: left ? 'left' : 'right' }
  }
  const shown = keys.filter((key) => frames[key]).map((key) => ({ key, rect: frames[key] }))
  const inside = shown.find(({ rect }) => x >= rect.x && x <= rect.x + rect.width && y >= rect.y && y <= rect.y + rect.height)
  if (inside) return { kind: 'open', pane: inside.key }
  const distance = (rect: Rect) => {
    const dx = Math.max(rect.x - x, 0, x - (rect.x + rect.width))
    const dy = Math.max(rect.y - y, 0, y - (rect.y + rect.height))
    return dx * dx + dy * dy
  }
  const nearest = shown.reduce<{ key: string; rect: Rect } | null>((best, one) => (!best || distance(one.rect) < distance(best.rect) ? one : best), null)
  return { kind: 'open', pane: nearest?.key ?? keys[0] ?? null }
}

/** The side a dock zone stands on — what its words say. */
export function zoneSide(zone: DockZone): 'left' | 'right' {
  return zone === 'left' || zone === 'topLeft' || zone === 'bottomLeft' ? 'left' : 'right'
}

/** The MIME type a dragged paper travels under, inside the window. */
export const PAPER_DRAG_TYPE = 'application/x-papertime-paper'
/** And the reader a drag started from, when it started on a side-by-side reader's title: that reader moves rather than a second one opening. */
export const READER_PANE_DRAG_TYPE = 'application/x-papertime-reader-pane'

/**
 * A sidebar row dragged into the row of panes (1.1): `{"shelf": <shelf>}`,
 * the build's own shelf — it never leaves the window.
 */
export const SHELF_DRAG_TYPE = 'application/x-papertime-shelf'
/** A pane's head dragged: the pane's id, and the pane moves. */
export const CONTENT_PANE_DRAG_TYPE = 'application/x-papertime-pane'

export function writeDraggedShelf(data: DataTransfer, shelf: unknown) {
  data.setData(SHELF_DRAG_TYPE, JSON.stringify({ shelf }))
}

export function draggedShelf(data: DataTransfer | null | undefined): unknown | null {
  const raw = data?.getData(SHELF_DRAG_TYPE) ?? ''
  if (!raw) return null
  try {
    const value = JSON.parse(raw) as { shelf?: unknown }
    return value && typeof value === 'object' && value.shelf && typeof value.shelf === 'object' ? value.shelf : null
  } catch {
    return null
  }
}

/**
 * Whether a drag is a shelf's or a pane's — the drags the row of panes takes,
 * with their three zones. Papers and notes keep their own places to go.
 */
export function carriesPaneDrop(data: DataTransfer | null | undefined): boolean {
  if (!data) return false
  const types = [...data.types]
  if (types.includes(PAPER_DRAG_TYPE) || types.includes('application/x-papertime-note')) return false
  return types.includes(SHELF_DRAG_TYPE) || types.includes(CONTENT_PANE_DRAG_TYPE)
}

/**
 * The papers a drag carries. A drag that starts on one of several chosen
 * rows carries all of them — the Mac's `draggedPapers(startingAt:)` — so
 * filing a term's slides into a collection is one gesture. One identifier
 * per line: a drag from the open-papers popup or a pane's title carries one,
 * and reads the same.
 */
export function writeDraggedPapers(data: DataTransfer, ids: string[]) {
  data.setData(PAPER_DRAG_TYPE, ids.join('\n'))
}

export function draggedPapers(data: DataTransfer | null | undefined): string[] {
  const raw = data?.getData(PAPER_DRAG_TYPE) ?? ''
  return raw.split('\n').map((one) => one.trim()).filter(Boolean)
}

/** Whether a drag is carrying papers — all a drop target can know before the drop. */
export function carriesPapers(data: DataTransfer | null | undefined): boolean {
  return Boolean(data && [...data.types].includes(PAPER_DRAG_TYPE))
}

/** A note, dragged from the slip-box's list: onto an area in the sidebar to file it there (the Mac's `NoteTransfer`). */
export const NOTE_DRAG_TYPE = 'application/x-papertime-note'

export function writeDraggedNote(data: DataTransfer, id: string) {
  data.setData(NOTE_DRAG_TYPE, id)
}

export function draggedNote(data: DataTransfer | null | undefined): string | null {
  const id = (data?.getData(NOTE_DRAG_TYPE) ?? '').trim()
  return id || null
}

/** Whether a drag is carrying a note. */
export function carriesNote(data: DataTransfer | null | undefined): boolean {
  return Boolean(data && [...data.types].includes(NOTE_DRAG_TYPE))
}
