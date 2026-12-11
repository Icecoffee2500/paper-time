import LibraryStore
import PaperCore
import SwiftUI
#if os(macOS)
import AppKit
#endif

/// The paper's place in the plans, and what is kept beside it: two sections
/// at the top of the Info tab.
struct PlanInspectorSections: View {
    let model: LibraryModel
    let paper: LoadedPaper
    @Environment(\.undoManager) private var undoManager
    @Environment(AppModel.self) private var app
    @State private var showsDay = false
    @State private var linkText = ""
    @State private var message: String?
    @State private var dropping = false
    /// Which of the two it draws: both, down a column; across a band, each
    /// in a column of its own.
    var part: Part = .all
    enum Part { case all, plan, materials }
    @Environment(\.inspectorAcross) private var across

    var body: some View {
        if part != .materials { plan }
        if part != .plan { materials }
    }

    /// A section of a form — or, across a band, a small heading over plain
    /// rows: a band has no form to draw cards in.
    @ViewBuilder
    private func block<Content: View>(_ title: String, @ViewBuilder _ content: () -> Content) -> some View {
        if across {
            VStack(alignment: .leading, spacing: 8) {
                BandCaption(title)
                content()
            }
            .labeledContentStyle(BandRowStyle(labelWidth: 48))
            .frame(maxWidth: .infinity, alignment: .topLeading)
        } else {
            Section(title) { content() }
        }
    }

    private var plan: some View {
        block(L("계획", "Plan")) {
            LabeledContent(L("읽을 날", "Read On")) {
                let behind = model.isBehind(paper)
                let text = paper.schedule.map { PlanText.full($0) + (behind ? L(" · 밀림", " · Overdue") : "") } ?? L("정하기", "Set Date")
                let style: PlanText.ChipStyle = paper.schedule == nil ? .none : behind ? .behind : paper.schedule == model.today ? .today : .plain
                Button { showsDay = true } label: { DayChipLabel(text: text, style: style) }
                    .buttonStyle(.plain)
                    // Across a band the rows' values share a left edge: a
                    // chip with no ground is words, and starts where the
                    // words of the rows under it start.
                    .padding(.leading, across && (style == .none || style == .plain) ? -8 : 0)
                    .popover(isPresented: $showsDay, arrowEdge: .bottom) {
                        DayPicker(today: model.today, current: paper.schedule) { day in
                            showsDay = false
                            setDay(day)
                        }
                    }
            }
            LabeledContent(L("계획", "Plan")) {
                let plans = model.plans(containing: paper.id)
                VStack(alignment: across ? .leading : .trailing, spacing: 3) {
                    // In a column «없음» sits over the menu at the row's end;
                    // across, the menu says it — two lines for nothing were
                    // two left edges («위치가 이상한 것»).
                    if plans.isEmpty, !across {
                        Text(L("없음", "None")).foregroundStyle(.tertiary)
                    }
                    ForEach(plans) { plan in
                        Button {
                            model.scope = .plan(plan.id)
                        } label: {
                            Text(plan.name + (plan.section(of: paper.id).map { " · " + $0.name } ?? ""))
                                .lineLimit(1)
                        }
                        .buttonStyle(.plain)
                        .help(L("이 계획 보기", "Show this plan"))
                    }
                    let others = model.plans.filter { !$0.contains(paper.id) }
                    if across {
                        Menu {
                        ForEach(others) { plan in
                            Button(plan.name) { Task { await model.addToPlan(plan.id, papers: [paper.id]) } }
                        }
                        if !others.isEmpty { Divider() }
                        Button(L("새 계획…", "New Plan…")) { app.planning.sheet = .new(name: "", papers: [paper.id]) }
                        } label: {
                            HStack(spacing: 3) {
                                Text(L("계획에 넣기", "Add to Plan"))
                                Image(systemName: "chevron.down").font(.system(size: 8, weight: .bold))
                            }
                            .font(.system(size: 12))
                            .foregroundStyle(.secondary)
                            .frame(height: 22)
                            .contentShape(Rectangle())
                        }
                        .menuStyle(.button)
                        .buttonStyle(.plain)
                        .menuIndicator(.hidden)
                        .fixedSize()
                    } else {
                        Menu(L("계획에 넣기", "Add to Plan")) {
                        ForEach(others) { plan in
                            Button(plan.name) { Task { await model.addToPlan(plan.id, papers: [paper.id]) } }
                        }
                        if !others.isEmpty { Divider() }
                        Button(L("새 계획…", "New Plan…")) { app.planning.sheet = .new(name: "", papers: [paper.id]) }
                        }
                        .menuStyle(.borderlessButton)
                        .fixedSize()
                        .font(.caption)
                    }
                }
            }
            LabeledContent(L("진행", "Progress")) {
                ProgressCell(fraction: model.progress(of: paper), page: paper.state.lastPageIndex > 0 ? paper.state.lastPageIndex + 1 : 0,
                             pages: paper.meta.file.pageCount, isRead: paper.state.readingStatus == .read)
            }
        }

    }

    private var materialsFooter: some View {
        Text(L("파일을 여기로 끌어다 놓으면 PDF 옆에 복사해서 붙여요. PDF는 보충 자료가 돼요.",
                   "Drop files here to copy them beside the PDF. A PDF becomes a supplement."))
                .font(.caption)
                .foregroundStyle(.tertiary)
    }

    @ViewBuilder
    private var materialRows: some View {
            if let address = model.paperLink(of: paper) {
                MaterialRow(kind: .paper, title: MaterialLink.title(ofAddress: address),
                            detail: L("논문 · 서지에서 저절로", "Paper · From the record"),
                            open: { open(address: address) }, remove: nil, rename: nil, reveal: nil)
            }
            // The paper's supplements are its materials too: the PDFs a
            // conference hands out beside the paper, kept in the library
            // under it rather than in the list beside it.
            ForEach(model.attachments(of: paper.id)) { supplement in
                MaterialRow(
                    kind: .supplement, title: supplement.meta.file.originalName,
                    detail: L("보충 자료 · PDF", "Supplement · PDF"),
                    open: { model.selectedPaperID = supplement.id },
                    remove: { Task { await model.detach(supplement.id) } },
                    rename: nil,
                    reveal: { revealFile(supplement) }
                )
            }
            ForEach(paper.links) { link in
                MaterialRow(
                    kind: link.kind, title: link.displayTitle, detail: detail(of: link),
                    open: { open(link) },
                    remove: { Task { await model.removeLink(link.id, from: paper.id) } },
                    rename: { Task { await rename(link) } },
                    reveal: link.file == nil ? nil : { reveal(link) }
                )
            }
            HStack(spacing: 7) {
                Image(systemName: "link").foregroundStyle(.tertiary)
                TextField(L("주소를 붙여넣어요", "Paste a link"), text: $linkText)
                    .textFieldStyle(.plain)
                    .onSubmit { Task { await addLink() } }
            }
            .padding(.horizontal, 11)
            .frame(height: 30)
            .background(Capsule().fill(Color.primary.opacity(0.05)))
            if let line = detection {
                HStack(spacing: 6) {
                    if let kind = detectedKind { KindTile(kind: kind, width: 22, height: 20) }
                    Text(line).font(.system(size: 11.5)).foregroundStyle(.secondary)
                }
            }
    }

    private var materials: some View {
        Group {
            if across {
                VStack(alignment: .leading, spacing: 8) {
                    BandCaption(L("자료", "Materials"))
                    materialRows
                    materialsFooter.fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxWidth: .infinity, alignment: .topLeading)
            } else {
                Section {
                    materialRows
                } header: {
                    Text(L("자료", "Materials"))
                } footer: {
                    materialsFooter
                }
            }
        }
        .dropDestination(for: URL.self) { urls, _ in
            let files = urls.filter(\.isFileURL)
            guard !files.isEmpty else { return false }
            // A PDF is a supplement: it comes into the library and goes
            // under this paper, not into the list beside it.
            let pdfs = files.filter { $0.pathExtension.lowercased() == "pdf" }
            if !pdfs.isEmpty {
                Task {
                    let count = await model.importSupplements(pdfs, to: paper.id)
                    message = count > 0
                        ? L("보충 자료 \(count)개를 붙였어요.", count == 1 ? "Added 1 supplement." : "Added \(count) supplements.")
                        : L("이미 라이브러리에 있는 PDF예요.", "That PDF is already in the library.")
                }
                return true
            }
            Task {
                let count = await model.attachFiles(files, to: paper.id)
                message = count > 0 ? L("파일 \(count)개를 붙였어요.", count == 1 ? "Added 1 file." : "Added \(count) files.")
                    : L("파일을 붙이지 못했어요.", "Paper Time couldn't add the file.")
            }
            return true
        }
    }

    private var detectedKind: MaterialKind? {
        MaterialLink.address(linkText).map(MaterialLink.kind(ofAddress:))
    }

    private var detection: String? {
        if let message, linkText.isEmpty { return message }
        let text = linkText.trimmingCharacters(in: .whitespaces)
        guard !text.isEmpty else { return nil }
        guard let kind = detectedKind else { return L("주소가 아니에요", "That isn't an address") }
        return kind.detected + L(" · Enter로 붙여요", " · Press Return to add")
    }

    private func detail(of link: PaperMaterial) -> String {
        if link.file != nil { return link.kind.name + L(" · 파일 · PDF 옆에 있어요", " · File beside the PDF") }
        return link.kind.name + " · " + MaterialLink.host(of: link.url ?? "")
    }

    private func addLink() async {
        switch await model.addLink(linkText, to: paper.id) {
        case let .added(kind):
            linkText = ""
            message = kind.added
        case .notAnAddress:
            message = nil
        case .failed:
            message = L("붙이지 못했어요.", "Couldn't add it.")
        }
    }

    private func setDay(_ day: PlanDay?) {
        Task { @MainActor in
            let before = await model.setDays([paper.id: day])
            guard let undoManager else { return }
            undoManager.registerUndo(withTarget: model) { model in
                MainActor.assumeIsolated { _ = Task { await model.setDays(before) } }
            }
            undoManager.setActionName(L("날짜 바꾸기", "Change Day"))
        }
    }

    private func open(_ link: PaperMaterial) {
        #if os(macOS)
        model.open(link, of: paper)
        #endif
    }

    private func open(address: String) {
        #if os(macOS)
        model.openAddress(address)
        #endif
    }

    private func revealFile(_ supplement: LoadedPaper) {
        #if os(macOS)
        NSWorkspace.shared.activateFileViewerSelecting([supplement.documentURL])
        #endif
    }

    private func reveal(_ link: PaperMaterial) {
        #if os(macOS)
        if let url = model.materialURL(link, of: paper) { NSWorkspace.shared.activateFileViewerSelecting([url]) }
        #endif
    }

    private func rename(_ link: PaperMaterial) async {
        #if os(macOS)
        app.planning.prompt = .renameMaterial(paper: paper.id, link: link.id)
        #endif
    }
}

/// One material: a tinted tile, its name, what and where it is.
struct MaterialRow: View {
    let kind: MaterialKind
    let title: String
    let detail: String
    let open: () -> Void
    let remove: (() -> Void)?
    let rename: (() -> Void)?
    let reveal: (() -> Void)?
    @State private var hovering = false

    var body: some View {
        HStack(spacing: 9) {
            KindTile(kind: kind, width: 26, height: 26)
            VStack(alignment: .leading, spacing: 1) {
                Text(title).font(.system(size: 12.5, weight: .medium)).lineLimit(1).truncationMode(.middle)
                Text(detail).font(.system(size: 11)).foregroundStyle(.tertiary).lineLimit(1)
            }
            Spacer(minLength: 4)
            if let remove {
                Button(action: remove) {
                    Image(systemName: "xmark").font(.system(size: 9, weight: .bold)).foregroundStyle(.secondary)
                        .frame(width: 20, height: 20)
                        .background(Circle().fill(Color.primary.opacity(0.06)))
                }
                .buttonStyle(.plain)
                .opacity(hovering ? 1 : 0)
                .help(L("빼기", "Remove"))
                .accessibilityLabel(L("자료 빼기", "Remove Material"))
            }
        }
        .contentShape(Rectangle())
        .onHover { hovering = $0 }
        .onTapGesture(perform: open)
        .help(L("눌러서 열기", "Click to open"))
        .contextMenu {
            Button(L("열기", "Open"), action: open)
            if let reveal { Button(L("Finder에서 보기", "Show in Finder"), action: reveal) }
            if let rename { Button(L("이름 바꾸기…", "Rename…"), action: rename) }
            if let remove {
                Divider()
                Button(L("빼기", "Remove"), role: .destructive, action: remove)
            }
        }
    }
}

/// The materials list as the inspector shows it, outside a form — for
/// `ImageRenderer`, which draws a form empty (`PlanProbe`).
struct MaterialsPreview: View {
    let model: LibraryModel
    let paper: LoadedPaper

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(L("자료", "Materials")).font(.system(size: 11, weight: .semibold)).foregroundStyle(.tertiary)
            if let address = model.paperLink(of: paper) {
                MaterialRow(kind: .paper, title: MaterialLink.title(ofAddress: address),
                            detail: L("논문 · 서지에서 저절로", "Paper · From the record"),
                            open: {}, remove: nil, rename: nil, reveal: nil)
            }
            ForEach(model.attachments(of: paper.id)) { supplement in
                MaterialRow(kind: .supplement, title: supplement.meta.file.originalName,
                            detail: L("보충 자료 · PDF", "Supplement · PDF"),
                            open: {}, remove: {}, rename: nil, reveal: nil)
            }
            ForEach(paper.links) { link in
                MaterialRow(kind: link.kind, title: link.displayTitle,
                            detail: link.kind.name + " · " + MaterialLink.host(of: link.url ?? ""),
                            open: {}, remove: {}, rename: nil, reveal: nil)
            }
            HStack(spacing: 7) {
                Image(systemName: "link").foregroundStyle(.tertiary)
                Text("youtube.com/watch?v=cql-talk").font(.system(size: 12.5))
                Spacer()
            }
            .padding(.horizontal, 11)
            .frame(height: 30)
            .background(Capsule().fill(Color.primary.opacity(0.05)))
            HStack(spacing: 6) {
                KindTile(kind: .video, width: 22, height: 20)
                Text(MaterialKind.video.detected + L(" · Enter로 붙여요", " · Press Return to add"))
                    .font(.system(size: 11.5)).foregroundStyle(.secondary)
            }
        }
    }
}
