/**
 * The bands' heights in a window that stands taller than it is wide — the
 * Mac's `StackedBands` (`App/Views/Workspace/WorkspaceStack.swift`), ported.
 *
 * Stacked, every band takes the window's whole width: the library at the top,
 * the list under it, then the paper, the «+» as a row of its own, and the
 * inspector at the foot. What each band would like is held so the paper is
 * always the longest pane — longer than any band, and never under
 * `PAGE_LEAST`. Too little room and the bands give way together.
 */
export type Band = 'sidebar' | 'panes' | 'inspector'

/** The least the paper is left, whatever is dragged. */
export const PAGE_LEAST = 240
/** The least a band is made, while the paper can spare it. */
export const BAND_LEAST = 120

export interface StackedBands {
  /** Each shown band's height. A band that is not there has none. */
  heights: Partial<Record<Band, number>>
  /** The room the bands and the paper share, the gaps and the fixed rows taken out. */
  room: number
  /** What the paper has. */
  page: number
}

/**
 * `wanted`: each band's height as kept, 0 for one that is not shown.
 * `fixed`: the rows that keep their height (the «+» row), 0 when not shown.
 */
export function stackedBands(wanted: Record<Band, number>, fixed: number[], height: number, gap: number): StackedBands {
  const shown = (Object.entries(wanted) as [Band, number][]).filter(([, value]) => value > 0)
  const pinned = fixed.filter((value) => value > 0)
  const room = Math.max(height - gap * (shown.length + pinned.length) - pinned.reduce((sum, value) => sum + value, 0), 0)
  const sum = shown.reduce((total, [, value]) => total + value, 0)
  const tallest = Math.max(0, ...shown.map(([, value]) => value))
  const heights: Partial<Record<Band, number>> = {}
  if (sum > 0) {
    const scale = Math.min(1, room / (sum + tallest), Math.max(room - PAGE_LEAST, 0) / sum)
    for (const [band, value] of shown) heights[band] = Math.floor(value * scale)
  }
  const used = Object.values(heights).reduce((total, value) => total + (value ?? 0), 0)
  return { heights, room, page: Math.max(room - used, 0) }
}

/** How tall one band may be dragged: no taller than leaves the paper the longest pane. */
export function bandRange(bands: StackedBands, band: Band): { least: number; most: number } {
  const others = (Object.entries(bands.heights) as [Band, number][]).filter(([key]) => key !== band).map(([, value]) => value)
  const rest = bands.room - others.reduce((sum, value) => sum + value, 0)
  const top = Math.min(rest / 2, rest - Math.max(0, ...others), rest - PAGE_LEAST)
  const least = Math.min(BAND_LEAST, bands.heights[band] ?? 0)
  return { least, most: Math.max(least, Math.floor(top)) }
}

/** Whether the window stands tall, with a little give either way so it does not flicker at square. */
export function standsTall(width: number, height: number, was: boolean): boolean {
  return was ? height > width * 0.96 : height > width * 1.04
}
