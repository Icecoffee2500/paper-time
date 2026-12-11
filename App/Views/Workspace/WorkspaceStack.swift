#if os(macOS)
import SwiftUI
import AppKit

/// Which band of a stacked window a piece of the workspace belongs to.
///
/// A window taller than it is wide — a monitor turned on its side — has no
/// room for four columns: side by side they left the paper a page the size
/// of a thumbnail and the list titles cut to a few letters (2026-12-11, a
/// photo of a BenQ turned upright). Stacked, every band takes the window's
/// whole width: the library at the top, the list under it, then the paper,
/// the «+» as a row of its own, and the inspector at the foot (the user's
/// order, 2026-12-11: «라이브러리 창이 맨 위, 그 밑에 논문 목록, 그 밑에
/// 논문, 그 밑에 info»).
enum WorkspaceBand: Int, Comparable, CaseIterable {
    case sidebar, panes, page, plus, inspector

    static func < (a: Self, b: Self) -> Bool { a.rawValue < b.rawValue }
}

/// What the workspace's layout needs to know about each of its pieces.
struct WorkspacePiece: LayoutValueKey {
    struct Value: Equatable {
        var band: WorkspaceBand = .panes
        /// Takes what is left of its row. Every other piece is as wide as
        /// its own frame says.
        var fills = false
        /// The gap that resizes this band, between it and the paper — only
        /// in a stacked window.
        var isRowGap = false
    }
    static let defaultValue = Value()
}

extension View {
    func workspacePiece(_ band: WorkspaceBand, fills: Bool = false, rowGap: Bool = false) -> some View {
        layoutValue(key: WorkspacePiece.self, value: .init(band: band, fills: fills, isRowGap: rowGap))
    }
}

/// The bands' heights in a stacked window, worked out once and shared by the
/// layout and the gaps that resize them.
struct StackedBands: Equatable {
    /// Each band's height; a band that is not there is 0.
    var heights: [WorkspaceBand: CGFloat] = [:]
    /// The room the bands and the paper share, the gaps taken out.
    var room: CGFloat = 0

    func height(_ band: WorkspaceBand) -> CGFloat { heights[band] ?? 0 }
    var page: CGFloat { max(room - heights.values.reduce(0, +), 0) }

    /// The least the paper is left, whatever is dragged.
    static let pageLeast: CGFloat = 240
    /// The least a band is made, while the paper can spare it.
    static let bandLeast: CGFloat = 120

    /// What each band would like, held so the paper is always the longest
    /// pane — longer than any band, and never under `pageLeast` (the user's
    /// word on 2026-12-11: «모든 창이 다 켜져있을 때도 논문 창이 제일 길게»).
    /// Too little room and the bands give way together. A fixed band (the
    /// «+» row) keeps its height and is not counted as a rival.
    init(wanted: [WorkspaceBand: CGFloat], fixed: [WorkspaceBand: CGFloat] = [:], height: CGFloat) {
        let shown = wanted.filter { $0.value > 0 }
        let pinned = fixed.filter { $0.value > 0 }
        room = max(height - Column.gap * CGFloat(shown.count + pinned.count) - pinned.values.reduce(0, +), 0)
        let sum = shown.values.reduce(0, +)
        let tallest = shown.values.max() ?? 0
        if sum > 0 {
            let scale = min(1, room / (sum + tallest), max(room - Self.pageLeast, 0) / sum)
            heights = shown.mapValues { ($0 * scale).rounded(.down) }
        }
        self.fixed = pinned
    }

    /// The bands that keep their height whatever the window does.
    var fixed: [WorkspaceBand: CGFloat] = [:]
    var bandCount: Int { heights.count + fixed.count }
    func shown(_ band: WorkspaceBand) -> CGFloat { heights[band] ?? fixed[band] ?? 0 }

    init() {}

    /// How tall one band may be dragged: no taller than leaves the paper the
    /// longest pane.
    func range(of band: WorkspaceBand) -> ClosedRange<Double> {
        let others = heights.filter { $0.key != band }.values
        let rest = room - others.reduce(0, +)
        let top = min(rest / 2, rest - (others.max() ?? 0), rest - Self.pageLeast)
        let least = min(Self.bandLeast, height(band))
        return Double(least)...Double(max(least, top.rounded(.down)))
    }
}

/// The workspace's pieces, in a row as they always were, or — in a window
/// taller than it is wide — in bands: the inspector, the paper, the panes,
/// the sidebar, from the top.
///
/// One layout for both, and that is the point: the pieces keep their
/// identity when the window turns, so the reader and the table are moved
/// rather than torn down and built again (building a `PDFView` is most of
/// what opening a paper costs).
struct WorkspaceStack: Layout {
    var stacked: Bool
    var bands: StackedBands

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        proposal.replacingUnspecifiedDimensions(by: Pane.windowFloor)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        guard stacked else {
            placeRow(Array(subviews.indices), of: subviews, in: bounds)
            return
        }
        // Each band's place, from the top; a band that is not there takes
        // no room, and its pieces are laid at no height where it would be.
        var frames: [WorkspaceBand: CGRect] = [:]
        var gaps: [WorkspaceBand: CGRect] = [:]
        // The paper takes what the window has left — the bands were worked
        // out against a height rounded for calm, the window's is exact.
        let page = max(bounds.height - bands.heights.values.reduce(0, +) - bands.fixed.values.reduce(0, +)
                       - Column.gap * CGFloat(bands.bandCount), 0)
        var y = bounds.minY
        for band in WorkspaceBand.allCases {
            let height = band == .page ? page : bands.shown(band)
            let shown = band == .page || height > 0
            if shown, band > .page {
                gaps[band] = CGRect(x: bounds.minX, y: y, width: bounds.width, height: Column.gap)
                y += Column.gap
            }
            frames[band] = CGRect(x: bounds.minX, y: y, width: bounds.width, height: shown ? height : 0)
            y += shown ? height : 0
            if shown, band < .page {
                gaps[band] = CGRect(x: bounds.minX, y: y, width: bounds.width, height: Column.gap)
                y += Column.gap
            }
        }
        for band in WorkspaceBand.allCases {
            let pieces = subviews.indices.filter {
                let piece = subviews[$0][WorkspacePiece.self]
                return piece.band == band && !piece.isRowGap
            }
            placeRow(pieces, of: subviews, in: frames[band] ?? .zero)
            for index in subviews.indices {
                let piece = subviews[index][WorkspacePiece.self]
                guard piece.isRowGap, piece.band == band else { continue }
                let frame = gaps[band] ?? CGRect(x: bounds.minX, y: bounds.minY, width: 0, height: 0)
                subviews[index].place(at: frame.origin, anchor: .topLeading,
                                      proposal: ProposedViewSize(width: frame.width, height: frame.height))
            }
        }
    }

    /// Pieces side by side, the way an `HStack` lays them: each as wide as
    /// its frame says, and the ones that fill sharing what is left.
    private func placeRow(_ indices: [Int], of subviews: Subviews, in frame: CGRect) {
        let height = frame.height
        var widths: [Int: CGFloat] = [:]
        var fillers: [Int] = []
        for index in indices {
            let piece = subviews[index][WorkspacePiece.self]
            if piece.isRowGap {
                widths[index] = 0
            } else if piece.fills {
                fillers.append(index)
            } else {
                widths[index] = subviews[index].sizeThatFits(ProposedViewSize(width: nil, height: height)).width
            }
        }
        let spare = max(frame.width - widths.values.reduce(0, +), 0)
        for index in fillers { widths[index] = (spare / CGFloat(fillers.count)).rounded(.down) }
        var x = frame.minX
        for index in indices {
            let width = widths[index] ?? 0
            subviews[index].place(at: CGPoint(x: x, y: frame.minY), anchor: .topLeading,
                                  proposal: ProposedViewSize(width: width, height: height))
            x += width
        }
    }
}

/// The gap between two bands, which can be dragged to make the band taller
/// or shorter — the row's `ColumnDivider` turned on its side.
struct RowDivider: View {
    @Binding var height: Double
    var range: ClosedRange<Double>
    /// Which side of the gap the band is on. The library and the list are
    /// above theirs, so dragging down makes them taller; the inspector is
    /// below its own, and the same drag makes it shorter.
    var resizes: VerticalEdge
    @State private var startHeight: Double?

    var body: some View {
        Color.clear
            .frame(maxWidth: .infinity)
            .frame(height: Column.gap)
            .contentShape(.rect)
            .onHover { hovering in
                if hovering { NSCursor.resizeUpDown.set() } else { NSCursor.arrow.set() }
            }
            .gesture(
                DragGesture(minimumDistance: 1, coordinateSpace: .global)
                    .onChanged { value in
                        let start = startHeight ?? height
                        startHeight = start
                        let travel = resizes == .top ? value.translation.height : -value.translation.height
                        height = min(max(start + travel, range.lowerBound), range.upperBound)
                    }
                    .onEnded { _ in startHeight = nil }
            )
    }
}
#endif

/// The measures a band across a tall window is drawn to.
///
/// One inset, and every radius from it. A rounded thing inside a rounded
/// thing only looks right when the two corners share a centre — the inner
/// radius is the outer one less the gap between them (`Corner.inner`). A
/// system segmented control (radius 6) eight points inside a panel's corner
/// (radius 22) was the corner that read as «안 맞는» (2026-12-11).
enum Band {
    /// From the band's edge to the controls of its head and the things in it.
    static let inset: CGFloat = 8
    /// The head's controls: one height, so they stand on one line.
    static let controlHeight: CGFloat = 30
    /// A control standing `inset` inside the band's corner.
    static var controlRadius: CGFloat { Corner.inner(Corner.panel, inset: inset) }
    /// The lit pill, standing `pillInset` inside a control.
    static let pillInset: CGFloat = 3
    static var pillRadius: CGFloat { Corner.inner(controlRadius, inset: pillInset) }
    /// A tile standing `inset` inside the band's corner: the same corner as
    /// a control's, since it is the same distance in.
    static var tileRadius: CGFloat { controlRadius }
    /// The wash of the thing chosen, and the ground of a control.
    static let chosen = Color.accentColor.opacity(0.14)
    static let ground = Color.primary.opacity(0.05)
}

/// The tabs in the head of a band: one soft track as wide as it is given,
/// the tabs sharing it evenly — the way a window's own tabs fill its width —
/// and one tinted pill that travels to the tab chosen. Not filling, it is as
/// wide as its words: a choice among a few, inside the band.
struct BandTabs<Item: Hashable>: View {
    struct Tab: Identifiable {
        let item: Item
        let title: String
        var symbol: String?
        var id: Item { item }
    }

    let tabs: [Tab]
    @Binding var selection: Item
    var fills = true
    /// The track's corner: the band's, measured in — or that of whatever
    /// else it stands in the corner of.
    var radius: CGFloat = Band.controlRadius
    @Namespace private var space

    var body: some View {
        HStack(spacing: 2) {
            ForEach(tabs) { tab in
                let chosen = tab.item == selection
                Button {
                    withAnimation(Motion.move) { selection = tab.item }
                } label: {
                    HStack(spacing: 6) {
                        if let symbol = tab.symbol {
                            Image(systemName: symbol).font(.system(size: 12, weight: .medium))
                        }
                        Text(tab.title).lineLimit(1)
                    }
                    .font(.system(size: 12.5, weight: chosen ? .semibold : .medium))
                    .foregroundStyle(chosen ? AnyShapeStyle(.tint) : AnyShapeStyle(.secondary))
                    .padding(.horizontal, fills ? 6 : 12)
                    .frame(maxWidth: fills ? .infinity : nil)
                    .frame(height: Band.controlHeight - Band.pillInset * 2)
                    .background {
                        if chosen {
                            RoundedRectangle(cornerRadius: Corner.inner(radius, inset: Band.pillInset), style: .continuous)
                                .fill(Band.chosen)
                                .matchedGeometryEffect(id: "pill", in: space)
                        }
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .pressable(cornerRadius: Corner.inner(radius, inset: Band.pillInset))
                .accessibilityAddTraits(chosen ? [.isSelected] : [])
            }
        }
        .padding(Band.pillInset)
        .background(RoundedRectangle(cornerRadius: radius, style: .continuous).fill(Band.ground))
    }
}

/// A small heading over a column of a band.
struct BandCaption: View {
    let text: String
    init(_ text: String) { self.text = text }

    var body: some View {
        Text(text)
            .font(.system(size: 11, weight: .semibold))
            .foregroundStyle(.secondary)
            .lineLimit(1)
    }
}

/// A row of a band: its name at the left in one quiet column, what it holds
/// beside it. Names line up down the column, so the eye reads the values.
struct BandRowStyle: LabeledContentStyle {
    var labelWidth: CGFloat = 62

    func makeBody(configuration: Configuration) -> some View {
        HStack(alignment: .center, spacing: 10) {
            configuration.label
                .font(.system(size: 12))
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .frame(width: labelWidth, alignment: .leading)
            configuration.content
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .frame(minHeight: 26)
    }
}

/// Somewhere to type, in a band. Quiet, it is words until the pointer or
/// the keyboard is there — a column of them reads as values, not as boxes
/// («아직도 서지정보 탭에는 블럭이 너무 많아서 산만», 2026-12-11) — and its
/// words start where a plain value's would, the box reaching out past them.
/// Not quiet, it keeps a faint ground: a memo, whose room is the point.
struct BandFieldBox<Content: View>: View {
    var quiet = true
    @ViewBuilder var content: Content
    @State private var hovering = false
    @FocusState private var focused: Bool

    private static var reach: CGFloat { 7 }

    var body: some View {
        content
            .focused($focused)
            .font(.system(size: 13))
            .padding(.horizontal, Self.reach)
            .padding(.vertical, 4)
            .frame(maxWidth: .infinity, minHeight: 26, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: Corner.control, style: .continuous)
                    .fill(focused ? Color.accentColor.opacity(0.10)
                        : Color.primary.opacity(hovering ? 0.07 : quiet ? 0 : 0.04))
            )
            .padding(.leading, quiet ? -Self.reach : 0)
            .onHover { hovering = $0 }
            .animation(Motion.tap, value: hovering)
            .animation(Motion.tap, value: focused)
    }
}
