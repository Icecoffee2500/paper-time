/**
 * The sidebar's shelves as tiles across a band of a window that stands tall
 * — the Mac's `ShelfFlow` (`App/Views/Library/LibrarySidebar.swift`), ported
 * with its numbers.
 *
 * The tiles of the group in front share the band's width between them, in as
 * many rows as the band's height asks for, and run on to the right only when
 * there are too many to share it. A break starts a new column with more air
 * before it — under a caption, or as the dashed tray that holds the way down
 * to the folder you are in; a step stands in a column of its own after its
 * arrow.
 */
export type FlowItem =
  | { kind: 'break'; caption?: boolean; tray?: boolean }
  | { kind: 'tile'; step?: boolean }

export interface FlowFrame { x: number; y: number; width: number; height: number }

export const FLOW = { gap: 6, groupGap: 26, tallest: 132, captionHeight: 20, stepGap: 16, trayPad: 6, maxTile: 340 }

type Cell =
  | { kind: 'none' }
  | { kind: 'heading'; column: number; extra: number }
  | { kind: 'tile'; column: number; row: number; extra: number }
  | { kind: 'tray'; first: number; last: number; extra: number }

/** Each item's frame (a break with nothing to draw is null), and the flow's whole width. */
export function shelfFlow(items: FlowItem[], width: number, height: number, minTile: number): { frames: (FlowFrame | null)[]; width: number; steps: FlowFrame[] } {
  const { gap, groupGap, tallest, captionHeight, stepGap, trayPad, maxTile } = FLOW
  const captioned = items.some((item) => item.kind === 'break' && item.caption && !item.tray)
  const trayed = items.some((item) => item.kind === 'break' && item.tray)
  const pad = trayed ? trayPad : 0
  const top = (captioned ? captionHeight : 0) + pad
  const room = Math.max(height - top - pad, 0)
  const rows = Math.max(1, Math.ceil((room + gap) / (tallest + gap)))
  const tileHeight = Math.max((room - (rows - 1) * gap) / rows, 0)
  const cells: Cell[] = []
  let column = 0
  let filled = 0
  let placed = false
  let extra = 0
  let heading: number | null = null
  let tray: { index: number; first: number; extra: number } | null = null
  const closeTray = () => {
    if (!tray) return
    cells[tray.index] = { kind: 'tray', first: tray.first, last: Math.max(column - 1, tray.first), extra: tray.extra }
    extra += trayPad
    tray = null
  }
  for (const item of items) {
    if (item.kind === 'break') {
      if (filled > 0) { column += 1; filled = 0 }
      closeTray()
      if (placed) { extra += groupGap - gap; placed = false }
      if (item.tray) {
        tray = { index: cells.length, first: column, extra }
        extra += trayPad
      } else if (item.caption) {
        heading = cells.length
      }
      cells.push({ kind: 'none' })
      continue
    }
    if (filled === rows) { column += 1; filled = 0 }
    if (item.step) {
      if (filled > 0) { column += 1; filled = 0 }
      extra += stepGap - gap
    }
    if (heading !== null) {
      cells[heading] = { kind: 'heading', column, extra }
      heading = null
    }
    cells.push({ kind: 'tile', column, row: filled, extra })
    filled += 1
    placed = true
  }
  if (filled > 0) column += 1
  closeTray()
  const columns = column
  if (columns === 0) return { frames: cells.map(() => null), width: 0, steps: [] }
  const spare = width - (columns - 1) * gap - extra
  const tileWidth = Math.min(Math.max(Math.floor(spare / columns), minTile), maxTile)
  const x = (at: number, more: number) => at * (tileWidth + gap) + more
  const steps: FlowFrame[] = []
  const frames = cells.map((cell, index): FlowFrame | null => {
    switch (cell.kind) {
      case 'none': return null
      case 'heading': return { x: x(cell.column, cell.extra) + 3, y: 0, width: tileWidth, height: captionHeight }
      case 'tile': {
        const item = items[index]
        const frame = { x: x(cell.column, cell.extra), y: top + cell.row * (tileHeight + gap), width: tileWidth, height: tileHeight }
        // The arrow stands in the gap before a step.
        if (item.kind === 'tile' && item.step) steps.push({ x: frame.x - stepGap, y: frame.y, width: stepGap, height: tileHeight })
        return frame
      }
      case 'tray': {
        const minX = x(cell.first, cell.extra)
        let reach = x(cell.last, cell.extra + trayPad) + tileWidth + trayPad
        for (const other of cells) {
          if (other.kind === 'tile' && other.column >= cell.first && other.column <= cell.last) {
            reach = Math.max(reach, x(other.column, other.extra) + tileWidth + trayPad)
          }
        }
        return { x: minX, y: top - trayPad, width: reach - minX, height: room + trayPad * 2 }
      }
    }
  })
  return { frames, width: columns * tileWidth + (columns - 1) * gap + extra, steps }
}
