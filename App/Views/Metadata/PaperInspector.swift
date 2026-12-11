import LibraryStore
import PaperCore
import SwiftUI

#if os(macOS)
import AppKit
#else
import UIKit
#endif

/// Bibliographic and reading-state editor for the selected paper.
struct PaperInspector: View {
    let model: LibraryModel

    var body: some View {
        if let paper = model.selectedPaper {
            // One form for every paper, its drafts reset when the paper
            // changes (`onChange(of: paperID)`). It was `.id(paper.id)` — a
            // fresh form each time, which built its twenty-odd text fields
            // anew and measured the whole grouped form from nothing: 250 ms
            // of the main thread for every paper chosen, more than the rest
            // of opening the paper together (`--papertime-perf`, 2026-11-19).
            PaperInspectorForm(model: model, paperID: paper.id)
        } else {
            ContentUnavailableView(
                L("고른 논문이 없어요", "No Paper Selected"),
                systemImage: "doc.text.magnifyingglass",
                description: Text(L("논문을 고르면 서지를 보고 고칠 수 있어요.", "Choose a paper to see its details."))
            )
        }
    }
}

/// The editor form for one specific paper.
private struct PaperInspectorForm: View {
    let model: LibraryModel
    let paperID: UUID

    @State private var draft: CSLItem
    @State private var noteDraft: String
    /// The name of the file, as it is being typed. Committed on Return or on
    /// leaving the field, because a rename should not happen a letter at a
    /// time.
    @State private var nameDraft: String
    @State private var renameError: String?
    @FocusState private var nameIsFocused: Bool

    init(model: LibraryModel, paperID: UUID) {
        self.model = model
        self.paperID = paperID
        let paper = model.papers.first { $0.id == paperID }
        _draft = State(initialValue: paper?.meta.csl ?? CSLItem())
        _noteDraft = State(initialValue: paper?.state.summaryNote ?? "")
        _nameDraft = State(initialValue: paper?.documentURL.lastPathComponent ?? "")
    }

    private var paper: LoadedPaper? {
        model.papers.first { $0.id == paperID }
    }

    private var isDirty: Bool {
        guard let paper else { return false }
        return draft != paper.meta.csl
    }

    /// How wide the inspector is — a column beside the page, or a band
    /// across a window that stands tall.
    @State private var formWidth: CGFloat = 0
    /// The authors' editor, over the band's byline.
    @State private var editsAuthors = false
    /// The new tag's name and colour, over the tags.
    @State private var makesTag = false
    /// Whether the inspector is a band across a window that stands tall.
    @Environment(\.inspectorAcross) private var across
    /// The group in front across a band — chosen in the band's rail.
    @AppStorage(InfoGroup.storageKey) private var storedInfoGroup: InfoGroup = .overview
    private var infoGroup: InfoGroup { InfoGroup.probeGroup ?? storedInfoGroup }

    /// The parts of the form in a column, one under another.
    private enum Part { case lead, fields, reading, record }

    var body: some View {
        Group {
            if let paper {
                if across {
                    acrossBody(for: paper)
                } else {
                    form([.lead, .fields, .reading, .record], for: paper)
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .onGeometryChange(for: CGFloat.self) { ($0.size.width / 20).rounded(.down) * 20 } action: { formWidth = $0 }
        .onDisappear { saveNoteIfNeeded() }
        .onChange(of: paperID) { old, _ in
            // The paper left behind keeps its memo, as it did when its form
            // went away; an edit of its record not saved is let go, as then.
            if let before = model.papers.first(where: { $0.id == old }), noteDraft != before.state.summaryNote {
                let note = noteDraft
                Task { await model.setSummaryNote(note, for: old) }
            }
            let now = paper
            draft = now?.meta.csl ?? CSLItem()
            noteDraft = now?.state.summaryNote ?? ""
            nameDraft = now?.documentURL.lastPathComponent ?? ""
            renameError = nil
        }
        .alert(
            L("이름을 바꾸지 못했어요", "The File Kept Its Name"),
            isPresented: Binding(get: { renameError != nil }, set: { if !$0 { renameError = nil } })
        ) {
            Button(L("확인", "OK"), role: .cancel) { renameError = nil }
        } message: {
            Text(renameError ?? "")
        }
    }

    /// One form holding some of the parts.
    private func form(_ parts: [Part], for paper: LoadedPaper) -> some View {
        Form {
            ForEach(parts, id: \.self) { part in
                self.part(part, for: paper)
            }
        }
        .formStyle(.grouped)
        // A grouped form brings its own opaque background, which filled the
        // whole inspector panel white and left no glass to see.
        .scrollContentBackground(.hidden)
        // And its own scroller. The sweep is window-wide, but it runs off the
        // probes, and until this one there was none in the inspector: the
        // form's bar was only ever taken away when some other panel happened
        // to update after it appeared.
        .hiddenScrollers()
    }

    @ViewBuilder
    private func part(_ part: Part, for paper: LoadedPaper) -> some View {
        let kind = paper.meta.shelfKind
        switch part {
        case .lead:
            header(for: paper)

            // Before anything else: what is this? A form that asks a car
            // manual for its journal is a form that makes the reader
            // wrong, so the question comes before the fields it decides.
            // Once answered it goes away — it is asked once in the life
            // of a paper, and a form is no place for a switch that is
            // never touched again. Changing it later is in the ⋯ menu and
            // in the row's own menu.
            if paper.meta.kindIsUnanswered { kindQuestion(for: paper) }

            // Where it stands in the plans, and what is kept beside it:
            // the two things a reader planning a week asks of a paper.
            PlanInspectorSections(model: model, paper: paper)

            if kind == .paper, paper.meta.confidence == .needsReview, !paper.meta.candidates.isEmpty {
                candidatesSection(for: paper)
            }

            supplementsSection(for: paper)
        case .fields:
            switch kind {
            case .paper: detailsSection
            case .book: bookSection
            case .document: documentSection
            }
            authorsEditor(for: kind)
            saveRevertSection
        case .reading:
            readingStateSection(.all)
        case .record:
            if kind != .document {
                identifiersSection(for: paper)
            }
            // For both kinds: every paper here is a file with a name, and
            // the name is the one thing about it the app used to show and
            // refuse to change.
            fileSection(for: paper)
            provenanceFooter(for: paper)
        }
    }

    @ViewBuilder
    private func authorsEditor(for kind: ShelfKind) -> some View {
        switch kind {
        case .paper: AuthorListEditor(authors: $draft.author)
        case .book: AuthorListEditor(authors: $draft.author, title: L("지은이", "Written by"))
        case .document: AuthorListEditor(authors: $draft.author, title: L("쓴 사람", "Written by"))
        }
    }

    // MARK: - Across a band

    /// The inspector as a band across a window that stands tall.
    ///
    /// A band is wide and short, so it is read across: the groups stand in a
    /// rail at its left — where the width is — and the one chosen is laid
    /// out beside them in columns of plain rows, a name and what it holds.
    /// Nothing is boxed that is not somewhere to type: the grouped form's
    /// cards, three abreast, were a band of blocks («굳이 모든 걸 저렇게
    /// 블록으로 처리해야 해?», 2026-12-11), and the boxes of the first
    /// version of this were a grid of the same. What separates two columns
    /// is the room between them.
    private func acrossBody(for paper: LoadedPaper) -> some View {
        let kind = paper.meta.shelfKind
        return HStack(alignment: .top, spacing: 0) {
            infoRail
            ScrollView(.vertical) {
                Group {
                    switch infoGroup {
                    case .overview: bandOverview(for: paper, kind: kind)
                    case .details: bandDetails(for: kind)
                    case .reading: bandReading
                    case .file: bandFile(for: paper, kind: kind)
                    }
                }
                .labeledContentStyle(BandRowStyle())
                .padding(.leading, 24)
                .padding(.trailing, 18)
                .padding(.top, 4)
                .padding(.bottom, 14)
                .frame(maxWidth: .infinity, alignment: .topLeading)
            }
            .hiddenScrollers()
        }
    }

    /// Whether the band has the width for three columns; under it, two.
    private var bandIsWide: Bool { formWidth >= 1000 }
    private static let columnGap: CGFloat = 32

    /// The Info's groups, down the band's left edge — and, while the record
    /// has been typed in, the two buttons that keep or drop what was typed:
    /// in one place whichever group is showing.
    private var infoRail: some View {
        VStack(alignment: .leading, spacing: 2) {
            ForEach(InfoGroup.allCases) { item in
                let chosen = item == infoGroup
                Button {
                    withAnimation(Motion.move) { storedInfoGroup = item }
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: item.symbol)
                            .font(.system(size: 12.5, weight: .medium))
                            .frame(width: 18)
                        Text(item.title).lineLimit(1)
                    }
                    .font(.system(size: 13, weight: chosen ? .semibold : .regular))
                    .foregroundStyle(chosen ? AnyShapeStyle(.tint) : AnyShapeStyle(.primary))
                    .padding(.horizontal, 10)
                    .frame(maxWidth: .infinity, minHeight: 30, alignment: .leading)
                    .background(
                        RoundedRectangle(cornerRadius: Band.pillRadius, style: .continuous)
                            .fill(chosen ? Band.chosen : Color.clear)
                    )
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .pressable(cornerRadius: Band.pillRadius)
                .accessibilityAddTraits(chosen ? [.isSelected] : [])
            }
            Spacer(minLength: 8)
            if isDirty {
                HStack(spacing: 6) {
                    Button(L("되돌리기", "Revert")) {
                        if let paper { draft = paper.meta.csl }
                    }
                    .buttonStyle(.bordered)
                    .buttonBorderShape(.capsule)
                    Button(L("저장", "Save")) {
                        guard var meta = paper?.meta else { return }
                        meta.csl = draft
                        Task { await model.update(meta: meta, for: paperID) }
                    }
                    .buttonStyle(.borderedProminent)
                    .buttonBorderShape(.capsule)
                }
                .controlSize(.small)
                .transition(.opacity)
            }
        }
        .frame(width: 148)
        .padding(.leading, Band.inset)
        .padding(.bottom, Band.inset + 2)
        .animation(Motion.move, value: isDirty)
    }

    // MARK: Overview

    private func bandOverview(for paper: LoadedPaper, kind: ShelfKind) -> some View {
        let candidates = kind == .paper && paper.meta.confidence == .needsReview && !paper.meta.candidates.isEmpty
        return HStack(alignment: .top, spacing: Self.columnGap) {
            VStack(alignment: .leading, spacing: 14) {
                VStack(alignment: .leading, spacing: 5) {
                    Text(paper.meta.displayTitle)
                        .font(.title3.weight(.semibold))
                        .lineLimit(3)
                        .fixedSize(horizontal: false, vertical: true)
                        .textSelection(.enabled)
                    if !paper.meta.displayAuthors.isEmpty {
                        Text(paper.meta.displayAuthors)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .lineLimit(2)
                    }
                    confidenceBadge(for: paper.meta.confidence)
                        .font(.system(size: 12))
                        .padding(.top, 1)
                }
                if paper.meta.kindIsUnanswered {
                    kindQuestionBody(for: paper).frame(maxWidth: 340, alignment: .leading)
                }
                if candidates { candidatesSection(for: paper) }
                supplementsSection(for: paper)
                if !bandIsWide {
                    PlanInspectorSections(model: model, paper: paper, part: .plan)
                }
            }
            .frame(maxWidth: .infinity, alignment: .topLeading)
            if bandIsWide {
                PlanInspectorSections(model: model, paper: paper, part: .plan)
                    .frame(width: 250, alignment: .topLeading)
            }
            PlanInspectorSections(model: model, paper: paper, part: .materials)
                .frame(width: bandIsWide ? 290 : 260, alignment: .topLeading)
        }
    }

    // MARK: Details

    /// A record field across a band.
    private enum Field: Hashable {
        case title, subtitle, year, venue, volume, issue, pages, publisher, place, edition, isbn, doi, url, type, documentType
    }

    /// The fields below the title, by kind — the column's sections in order.
    private func gridFields(for kind: ShelfKind) -> [Field] {
        switch kind {
        case .paper: [.year, .venue, .volume, .issue, .pages, .publisher, .doi, .url, .type]
        case .book: [.year, .publisher, .place, .edition, .isbn, .doi, .url]
        case .document: [.publisher, .year, .url, .documentType]
        }
    }

    /// The record, read across: what the thing is called and who wrote it
    /// at the left with the room a title needs, and the rest in columns of
    /// short rows beside it.
    private func bandDetails(for kind: ShelfKind) -> some View {
        let fields = gridFields(for: kind)
        let half = (fields.count + 1) / 2
        return HStack(alignment: .top, spacing: Self.columnGap) {
            VStack(alignment: .leading, spacing: 7) {
                bandField(.title, kind: kind)
                bandField(.subtitle, kind: kind)
                LabeledContent(authorsTitle(for: kind)) { bandAuthors(for: kind) }
                if !bandIsWide {
                    ForEach(fields.prefix(half), id: \.self) { bandField($0, kind: kind) }
                }
            }
            .frame(maxWidth: .infinity, alignment: .topLeading)
            if bandIsWide {
                VStack(alignment: .leading, spacing: 7) {
                    ForEach(fields.prefix(half), id: \.self) { bandField($0, kind: kind) }
                }
                .frame(width: 236, alignment: .topLeading)
            }
            VStack(alignment: .leading, spacing: 7) {
                ForEach(fields.dropFirst(half), id: \.self) { bandField($0, kind: kind) }
            }
            .frame(width: 236, alignment: .topLeading)
        }
    }

    private func authorsTitle(for kind: ShelfKind) -> String {
        switch kind {
        case .paper: L("저자", "Authors")
        case .book: L("지은이", "Written by")
        case .document: L("쓴 사람", "Written by")
        }
    }

    /// The byline as words, and the editor one press away — the forty
    /// fields of twenty authors do not belong in a band.
    private func bandAuthors(for kind: ShelfKind) -> some View {
        Button {
            editsAuthors = true
        } label: {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(draft.author.isEmpty ? L("저자 없음", "No authors") : draft.author.map(\.displayName).joined(separator: ", "))
                    .font(.system(size: 13))
                    .foregroundStyle(draft.author.isEmpty ? .secondary : .primary)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
                Spacer(minLength: 4)
                Image(systemName: "pencil")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(.secondary)
            }
            .padding(.horizontal, 7)
            .padding(.vertical, 4)
            .frame(maxWidth: .infinity, minHeight: 26, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .pressable(cornerRadius: Corner.control)
        .padding(.leading, -7)
        .help(L("저자 고치기", "Edit the authors"))
        .popover(isPresented: $editsAuthors, arrowEdge: .top) {
            Form { authorsEditor(for: kind) }
                .formStyle(.grouped)
                .frame(width: 380, height: 420)
        }
    }

    /// What an empty field shows: that it is there, and empty.
    private static var blank: Text { Text("—") }

    private func bandField(_ field: Field, kind: ShelfKind) -> some View {
        LabeledContent(fieldTitle(field, kind: kind)) {
            switch field {
            case .type, .documentType:
                fieldControl(field)
                    .labelsHidden()
                    .fixedSize()
            default:
                BandFieldBox { fieldControl(field).labelsHidden() }
            }
        }
    }

    private func fieldTitle(_ field: Field, kind: ShelfKind) -> String {
        switch field {
        case .title: L("제목", "Title")
        case .subtitle: L("부제", "Subtitle")
        case .year: L("해", "Year")
        case .venue: L("학술지·학회", "Venue")
        case .volume: L("권", "Volume")
        case .issue: L("호", "Issue")
        case .pages: L("쪽", "Pages")
        case .publisher: kind == .document ? L("펴낸 곳", "From") : L("출판사", "Publisher")
        case .place: L("펴낸 곳", "Place")
        case .edition: L("판", "Edition")
        case .isbn: "ISBN"
        case .doi: "DOI"
        case .url: "URL"
        case .type: L("종류", "Type")
        case .documentType: L("종류", "Kind")
        }
    }

    @ViewBuilder
    private func fieldControl(_ field: Field) -> some View {
        switch field {
        // A title is the one field that runs long: it wraps rather than
        // being cut off at the column's edge.
        case .title: TextField("", text: stringBinding(\.title), prompt: Self.blank, axis: .vertical).lineLimit(1 ... 3).textFieldStyle(.plain)
        case .subtitle: TextField("", text: stringBinding(\.subtitle), prompt: Self.blank, axis: .vertical).lineLimit(1 ... 2).textFieldStyle(.plain)
        case .year: TextField("", text: yearBinding, prompt: Self.blank).textFieldStyle(.plain)
        case .venue: TextField("", text: stringBinding(\.containerTitle), prompt: Self.blank).textFieldStyle(.plain)
        case .volume: TextField("", text: stringBinding(\.volume), prompt: Self.blank).textFieldStyle(.plain)
        case .issue: TextField("", text: stringBinding(\.issue), prompt: Self.blank).textFieldStyle(.plain)
        case .pages: TextField("", text: stringBinding(\.page), prompt: Self.blank).textFieldStyle(.plain)
        case .publisher: TextField("", text: stringBinding(\.publisher), prompt: Self.blank).textFieldStyle(.plain)
        case .place: TextField("", text: stringBinding(\.publisherPlace), prompt: Self.blank).textFieldStyle(.plain)
        case .edition: TextField("", text: stringBinding(\.edition), prompt: Self.blank).textFieldStyle(.plain)
        case .isbn: TextField("", text: stringBinding(\.isbn), prompt: Self.blank).textFieldStyle(.plain)
        case .doi: TextField("", text: stringBinding(\.doi), prompt: Self.blank).textFieldStyle(.plain)
        case .url: TextField("", text: stringBinding(\.url), prompt: Self.blank).textFieldStyle(.plain)
        case .type:
            Picker("", selection: $draft.type) {
                ForEach(CSLType.allCases, id: \.self) { type in
                    Text(displayName(for: type)).tag(type)
                }
            }
            .pickerStyle(.menu)
            .buttonStyle(.borderless)
        case .documentType:
            Picker("", selection: $draft.type) {
                ForEach(Self.documentTypes.filter { $0 != .book || draft.type == .book }, id: \.self) { type in
                    Text(displayName(for: type)).tag(type)
                }
            }
            .pickerStyle(.menu)
            .buttonStyle(.borderless)
        }
    }

    // MARK: Reading

    private var bandReading: some View {
        let controls = VStack(alignment: .leading, spacing: 8) {
            LabeledContent(L("상태", "Status")) {
                BandTabs(
                    tabs: PaperState.ReadingStatus.allCases.map {
                        .init(item: $0, title: readingStatusLabel($0), symbol: $0.symbolName)
                    },
                    selection: readingStatusBinding, fills: false
                )
                .fixedSize()
            }
            LabeledContent(L("즐겨찾기", "Favorite")) {
                Toggle("", isOn: favoriteBinding)
                    .toggleStyle(.switch)
                    .controlSize(.small)
                    .labelsHidden()
            }
            LabeledContent(L("별점", "Rating")) { ratingStars }
        }
        let memo = VStack(alignment: .leading, spacing: 8) {
            BandCaption(L("메모", "Note"))
            BandFieldBox(quiet: false) {
                TextField("", text: $noteDraft, prompt: Text(L("이 논문에 대해 한두 줄", "A line or two on this paper")), axis: .vertical)
                    .lineLimit(4 ... 9)
                    .textFieldStyle(.plain)
                    .onSubmit { saveNoteIfNeeded() }
            }
        }
        return HStack(alignment: .top, spacing: Self.columnGap) {
            VStack(alignment: .leading, spacing: 16) {
                controls
                if !bandIsWide { tagsRow }
            }
            .frame(width: 330, alignment: .topLeading)
            if bandIsWide {
                tagsRow.frame(width: 230, alignment: .topLeading)
            }
            memo.frame(maxWidth: .infinity, alignment: .topLeading)
        }
    }

    // MARK: File

    private func bandFile(for paper: LoadedPaper, kind: ShelfKind) -> some View {
        let ids = paper.meta.identifiers
        let rows: [(String, String)] = kind == .document ? [] : [
            ("DOI", ids.doi), ("arXiv", ids.arxiv), ("PMID", ids.pmid), (L("BibTeX 키", "BibTeX Key"), paper.meta.bibKey),
        ].compactMap { pair in pair.1.flatMap { $0.isEmpty ? nil : (pair.0, $0) } }
        return HStack(alignment: .top, spacing: Self.columnGap) {
            VStack(alignment: .leading, spacing: 8) {
                // The name gets the column's whole width: it is the one
                // thing here that is long, and the one that is typed in.
                LabeledContent(L("이름", "Name")) {
                    BandFieldBox {
                        TextField("", text: $nameDraft)
                            .textFieldStyle(.plain)
                            .focused($nameIsFocused)
                            .onSubmit { commitName() }
                            .onChange(of: nameIsFocused) { _, focused in
                                if !focused { commitName() }
                            }
                    }
                }
                LabeledContent(L("쪽", "Pages")) {
                    Text("\(paper.meta.file.pageCount)").font(.system(size: 13)).monospacedDigit()
                }
                switch model.provenance(of: paper) {
                case .unknown?, nil: EmptyView()
                default: LabeledContent(L("원본", "Original")) { fileStanding(for: paper) }
                }
                LabeledContent("") {
                    Button {
                        #if os(macOS)
                        NSWorkspace.shared.activateFileViewerSelecting([paper.documentURL])
                        #endif
                    } label: {
                        Label(L("폴더에서 보기", "Show in Finder"), systemImage: "folder")
                    }
                    .buttonStyle(.bordered)
                    .buttonBorderShape(.capsule)
                    .controlSize(.small)
                }
            }
            .frame(maxWidth: .infinity, alignment: .topLeading)
            VStack(alignment: .leading, spacing: 8) {
                ForEach(rows, id: \.0) { row in
                    LabeledContent(row.0) {
                        HStack(spacing: 6) {
                            Text(row.1)
                                .font(.system(size: 13))
                                .lineLimit(1)
                                .truncationMode(.middle)
                                .textSelection(.enabled)
                            Button {
                                copyToPasteboard(row.1)
                            } label: {
                                Image(systemName: "doc.on.doc").font(.system(size: 11))
                            }
                            .buttonStyle(.plain)
                            .foregroundStyle(.secondary)
                            .help(L("\(row.0) 복사", "Copy \(row.0)"))
                            .accessibilityLabel(L("\(row.0) 복사", "Copy \(row.0)"))
                        }
                    }
                }
                LabeledContent(L("출처", "Source")) {
                    VStack(alignment: .leading, spacing: 1) {
                        Text(humanized(paper.meta.provenance.source)).font(.system(size: 13))
                        Text(paper.meta.provenance.fetchedAt.formatted(date: .abbreviated, time: .shortened))
                            .font(.system(size: 11))
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .frame(width: bandIsWide ? 340 : 280, alignment: .topLeading)
        }
        // The file can be renamed from somewhere else — Finder, another
        // device — and then the field is showing a name nobody uses.
        .onChange(of: paper.documentURL) { _, url in nameDraft = url.lastPathComponent }
    }

    // MARK: - Header

    @ViewBuilder
    private func header(for paper: LoadedPaper) -> some View {
        Section {
            VStack(alignment: .leading, spacing: 4) {
                Text(paper.meta.displayTitle)
                    .font(.title3.weight(.semibold))
                if !paper.meta.displayAuthors.isEmpty {
                    Text(paper.meta.displayAuthors)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                confidenceBadge(for: paper.meta.confidence)
            }
            .padding(.vertical, 4)
        }
    }

    @ViewBuilder
    private func confidenceBadge(for confidence: MetadataConfidence) -> some View {
        switch confidence {
        case .verified:
            Label(L("확인됨", "Confirmed"), systemImage: "checkmark.seal.fill")
                .foregroundStyle(.green)
        case .needsReview:
            Label(L("살펴볼 것", "Needs Review"), systemImage: "exclamationmark.triangle.fill")
                .foregroundStyle(.orange)
        case .manual:
            Label(L("직접 고침", "Edited by You"), systemImage: "person.fill.checkmark")
                .foregroundStyle(.blue)
        case .unparsed:
            Label(L("아직 모름", "Unresolved"), systemImage: "questionmark.circle")
                .foregroundStyle(.secondary)
        }
    }

    // MARK: - What is this?

    /// One question, asked once, with the app's own guess offered.
    ///
    /// Everything downstream hangs on the answer — which fields the form has,
    /// whether the record is looked up online at all, whether it turns up in
    /// a BibTeX export — so it is asked plainly rather than inferred and
    /// quietly acted on.
    @ViewBuilder
    private func kindQuestion(for paper: LoadedPaper) -> some View {
        Section {
            kindQuestionBody(for: paper).padding(.vertical, 4)
        }
    }

    private func kindQuestionBody(for paper: LoadedPaper) -> some View {
            VStack(alignment: .leading, spacing: 8) {
                Text(L("이 PDF는 무엇인가요?", "What is this PDF?"))
                    .font(.headline)
                Picker("", selection: kindBinding(for: paper)) {
                    Text(L("논문", "A paper")).tag(ShelfKind.paper)
                    Text(L("책", "A book")).tag(ShelfKind.book)
                    Text(L("일반 문서", "A document")).tag(ShelfKind.document)
                }
                .pickerStyle(.segmented)
                .labelsHidden()
                Text(hint(for: paper.meta.guessedKind))
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
    }

    /// The answer, and the way back from it.
    ///
    /// Before there is an answer the control still shows the app's guess, so
    /// pressing the one already marked is an answer too — "yes, that one" —
    /// rather than a press that appears to do nothing.
    private func kindBinding(for paper: LoadedPaper) -> Binding<ShelfKind> {
        Binding(
            get: { paper.meta.shelfKind },
            set: { kind in Task { await model.setKind(kind, for: paper.id) } }
        )
    }

    private func hint(for guess: DocumentKind?) -> String {
        switch guess {
        case .paper:
            L("논문 같아요 — 안에 DOI나 참고문헌이 보여요. 맞으면 그대로 눌러주세요.",
              "It looks like a paper — there is a DOI or a reference list in it. Press it again to agree.")
        case .document:
            L("논문은 아닌 것 같아요. 책이나 일반 문서면 학술지 같은 칸은 숨길게요.",
              "It doesn't look like a paper. As a book or a document, the journal fields go away.")
        case nil:
            L("고르면 이 칸들이 그에 맞게 바뀌어요.", "The fields below follow your answer.")
        }
    }

    // MARK: - Candidates

    @ViewBuilder
    private func candidatesSection(for paper: LoadedPaper) -> some View {
        Section(L("이 논문이 맞나요?", "Is this the right paper?")) {
            ForEach(paper.meta.candidates) { candidate in
                Button {
                    Task { await model.acceptCandidate(candidate, for: paperID) }
                } label: {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(candidate.csl.fullTitle ?? L("제목 없음", "Untitled"))
                            .font(.headline)
                        if !candidate.csl.author.isEmpty {
                            Text(candidate.csl.author.map(\.displayName).joined(separator: ", "))
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                        HStack(spacing: 8) {
                            if let year = candidate.csl.year {
                                Text(String(year))
                            }
                            if let venue = candidate.csl.containerTitle, !venue.isEmpty {
                                Text(venue)
                            }
                        }
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        if !candidate.matchExplanation.isEmpty {
                            Text(candidate.matchExplanation)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        Text(L("\(Int((candidate.score * 100).rounded()))% 일치", "\(Int((candidate.score * 100).rounded()))% match"))
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.blue)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .buttonStyle(.plain)
            }
        }
    }

    // MARK: - Supplements

    @ViewBuilder
    private func supplementsSection(for paper: LoadedPaper) -> some View {
        if let parent = model.parent(of: paperID) {
            Section(L("붙어 있는 논문", "Belongs To")) {
                Button {
                    model.selectedPaperID = parent.id
                } label: {
                    Label(parent.meta.displayTitle, systemImage: "doc.text")
                }
                .buttonStyle(.plain)
                Button(L("따로 논문으로 두기", "Make a Paper of Its Own")) {
                    Task { await model.detach(paperID) }
                }
            }
        } else {
            let attachments = model.attachments(of: paperID)
            if !attachments.isEmpty {
                Section(L("보충 자료", "Supplementary Material")) {
                    ForEach(attachments) { attachment in
                        HStack {
                            Button {
                                model.selectedPaperID = attachment.id
                            } label: {
                                Label(
                                    attachment.meta.displayTitle,
                                    systemImage: "paperclip"
                                )
                            }
                            .buttonStyle(.plain)
                            Spacer()
                            Button(L("떼기", "Detach")) {
                                Task { await model.detach(attachment.id) }
                            }
                            .buttonStyle(.borderless)
                        }
                    }
                }
            }

            if let suggested = model.suggestedParent(for: paperID) {
                Section {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(L("보충 자료 같아 보여요.", "This looks like supplementary material."))
                            .font(.subheadline)
                        Text(suggested.meta.displayTitle)
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                        Button(L("이 논문에 붙이기", "Attach to This Paper")) {
                            Task { await model.attach(paperID, to: suggested.id) }
                        }
                        .buttonStyle(.borderedProminent)
                        .buttonBorderShape(.capsule)
                    }
                    .padding(.vertical, 2)
                }
            }
        }
    }

    // MARK: - Editable fields

    private var detailsSection: some View {
        Section(L("서지 정보", "Details")) {
            firstFields
            laterFields
        }
    }

    @ViewBuilder
    private var firstFields: some View {
            TextField(L("제목", "Title"), text: stringBinding(\.title))
            TextField(L("부제", "Subtitle"), text: stringBinding(\.subtitle))
            TextField(L("해", "Year"), text: yearBinding)
                #if os(iOS)
                .keyboardType(.numberPad)
                #endif
            TextField(L("학술지·학회", "Venue"), text: stringBinding(\.containerTitle))
            TextField(L("권", "Volume"), text: stringBinding(\.volume))
            TextField(L("호", "Issue"), text: stringBinding(\.issue))
            TextField(L("쪽", "Pages"), text: stringBinding(\.page))
    }

    @ViewBuilder
    private var laterFields: some View {
            TextField(L("출판사", "Publisher"), text: stringBinding(\.publisher))
            TextField("DOI", text: stringBinding(\.doi))
            TextField("URL", text: stringBinding(\.url))
            Picker(L("종류", "Type"), selection: $draft.type) {
                ForEach(CSLType.allCases, id: \.self) { type in
                    Text(displayName(for: type)).tag(type)
                }
            }
    }

    /// The form a book gets: who published it, where, which edition, its
    /// ISBN — the fields `@book` carries, and none of a journal's.
    private var bookSection: some View {
        Section(L("책 정보", "Details")) {
            TextField(L("제목", "Title"), text: stringBinding(\.title))
            TextField(L("부제", "Subtitle"), text: stringBinding(\.subtitle))
            TextField(L("해", "Year"), text: yearBinding)
                #if os(iOS)
                .keyboardType(.numberPad)
                #endif
            TextField(L("출판사", "Publisher"), text: stringBinding(\.publisher))
            TextField(L("펴낸 곳", "Place"), text: stringBinding(\.publisherPlace))
            TextField(L("판", "Edition"), text: stringBinding(\.edition))
            TextField("ISBN", text: stringBinding(\.isbn))
            TextField("DOI", text: stringBinding(\.doi))
            TextField("URL", text: stringBinding(\.url))
        }
    }

    /// The form a document gets: what it is, who made it, when — and nothing
    /// about journals, volumes or DOIs, which it does not have.
    private var documentSection: some View {
        Section(L("문서 정보", "Details")) {
            TextField(L("제목", "Title"), text: stringBinding(\.title))
            TextField(L("부제", "Subtitle"), text: stringBinding(\.subtitle))
            TextField(L("펴낸 곳", "From"), text: stringBinding(\.publisher))
            TextField(L("해", "Year"), text: yearBinding)
                #if os(iOS)
                .keyboardType(.numberPad)
                #endif
            TextField("URL", text: stringBinding(\.url))
            Picker(L("종류", "Kind"), selection: $draft.type) {
                // «Book» is a shelf of its own since 1.1; a document that
                // already says it keeps the word so the picker shows it.
                ForEach(Self.documentTypes.filter { $0 != .book || draft.type == .book }, id: \.self) { type in
                    Text(displayName(for: type)).tag(type)
                }
            }
        }
    }


    /// The kinds a document can be. The bibliography's own list, minus the
    /// half of it that only a paper is.
    private static let documentTypes: [CSLType] = [
        .report, .book, .chapter, .manuscript, .webpage, .speech, .dataset, .software, .patent, .other,
    ]

    /// The file this paper is: its name, its length, and the way to it.
    ///
    /// The name is a field, and typing in it renames the file on disk. The
    /// library is a folder of PDFs under the names a person gave them, so a
    /// name you can read here but have to leave for Finder to fix is a name
    /// in the wrong place. Nothing else moves: the record is named after the
    /// paper's identifier, so marks, ink and notes stay where they are.
    @ViewBuilder
    private func fileSection(for paper: LoadedPaper) -> some View {
        Section(L("파일", "File")) {
            TextField(L("이름", "Name"), text: $nameDraft)
                .focused($nameIsFocused)
                .onSubmit { commitName() }
                .onChange(of: nameIsFocused) { _, focused in
                    if !focused { commitName() }
                }
            LabeledContent(L("쪽", "Pages"), value: "\(paper.meta.file.pageCount)")
            fileStanding(for: paper)
            Button(L("폴더에서 보기", "Show in Finder")) {
                #if os(macOS)
                NSWorkspace.shared.activateFileViewerSelecting([paper.documentURL])
                #endif
            }
        }
        // The file can be renamed from somewhere else — Finder, another
        // device — and then the field is showing a name nobody uses.
        .onChange(of: paper.documentURL) { _, url in nameDraft = url.lastPathComponent }
    }

    /// One quiet line on where the file stands against its import, and —
    /// only when another program wrote it out again — the way back. Said
    /// nowhere else: it is true of the file, not the paper.
    @ViewBuilder
    private func fileStanding(for paper: LoadedPaper) -> some View {
        switch model.provenance(of: paper) {
        case .pristine?:
            Text(L("원본 그대로예요.", "The file is as you imported it."))
                .font(.caption).foregroundStyle(.secondary)
        case .appended?:
            Text(L("원본은 그대로 두고 표시만 뒤에 덧붙였어요.", "The original is intact. Marks follow it."))
                .font(.caption).foregroundStyle(.secondary)
        case .rewritten?:
            VStack(alignment: .leading, spacing: 6) {
                Text(L("다른 앱이 파일을 다시 썼어요. 글자가 원본과 다를 수 있어요.", "Another app rewrote this file. Its text may differ from the original."))
                    .font(.caption).foregroundStyle(.secondary)
                #if os(macOS)
                if Legacy.restoreOriginalText {
                    Button(L("원본 글자 되살리기…", "Restore Original Text…")) {
                        model.chooseOriginal(for: paper.id)
                    }
                }
                #endif
            }
        case .unknown?, nil:
            EmptyView()
        }
    }

    /// Asks for the rename, and puts the name back if the disk says no.
    private func commitName() {
        guard let paper else { return }
        let current = paper.documentURL.lastPathComponent
        let wanted = nameDraft.trimmingCharacters(in: .whitespacesAndNewlines)
        guard wanted != current else {
            nameDraft = current
            return
        }
        Task {
            do {
                try await model.rename(paperID: paperID, to: wanted)
            } catch {
                renameError = Self.message(for: error)
                nameDraft = current
            }
        }
    }

    /// What went wrong, in the reader's own language. The store says which
    /// of the four it was; the words belong here, where the app knows which
    /// language it is being read in.
    private static func message(for error: Error) -> String {
        switch error as? LibraryStore.RenameFailure {
        case .empty:
            L("이름을 적어주세요.", "Type a name.")
        case .notAName:
            L("이름에 «/»나 «:»는 쓸 수 없어요.", "A name cannot contain a slash or a colon.")
        case .taken:
            L("같은 이름의 파일이 이미 있어요.", "A file with that name is already there.")
        case .missing:
            L("파일이 있던 자리에 없어요.", "Paper Time cannot find the file.")
        case nil:
            error.localizedDescription
        }
    }

    private var saveRevertSection: some View {
        Section {
            HStack {
                Button(L("되돌리기", "Revert")) {
                    if let paper { draft = paper.meta.csl }
                }
                .disabled(!isDirty)

                Spacer()

                Button(L("저장", "Save")) {
                    guard var meta = paper?.meta else { return }
                    meta.csl = draft
                    Task { await model.update(meta: meta, for: paperID) }
                }
                .buttonStyle(.borderedProminent)
                .buttonBorderShape(.capsule)
                .disabled(!isDirty)
            }
        }
    }

    private func stringBinding(_ keyPath: WritableKeyPath<CSLItem, String?>) -> Binding<String> {
        Binding(
            get: { draft[keyPath: keyPath] ?? "" },
            set: { draft[keyPath: keyPath] = $0.isEmpty ? nil : $0 }
        )
    }

    /// `CSLItem` stores the year inside `issued.dateParts`, so the plain-text
    /// field just reads/writes that first component.
    private var yearBinding: Binding<String> {
        Binding(
            get: { draft.issued?.year.map(String.init) ?? "" },
            set: { text in
                let digits = text.filter(\.isNumber)
                if digits.isEmpty {
                    draft.issued = nil
                } else if let year = Int(digits) {
                    draft.issued = CSLDate(year: year)
                }
            }
        )
    }

    private func displayName(for type: CSLType) -> String {
        switch type {
        case .articleJournal: L("학술지 논문", "Journal Article")
        case .paperConference: L("학회 논문", "Conference Paper")
        case .book: L("책", "Book")
        case .chapter: L("책의 장", "Book Chapter")
        case .thesis: L("학위 논문", "Thesis")
        case .report: L("보고서", "Report")
        case .dataset: L("데이터셋", "Dataset")
        case .software: L("소프트웨어", "Software")
        case .webpage: L("웹 페이지", "Web Page")
        case .patent: L("특허", "Patent")
        case .speech: L("발표", "Speech")
        case .manuscript: L("프리프린트 / 원고", "Preprint / Manuscript")
        case .other: L("그 밖", "Other")
        }
    }

    // MARK: - Reading state

    /// Reading state binds straight through to the model.
    ///
    /// It used to be edited in a local copy taken when the inspector appeared,
    /// which meant a change made anywhere else — the list, a drag onto the
    /// sidebar — never showed here, and a change made here was written from a
    /// snapshot that had since gone stale.
    /// Which of the reading rows a section holds: all, in a column; across
    /// a band, the controls, the tags and the memo each in their own.
    private enum ReadingRows { case all, controls, tags, memo }

    private func readingStateSection(_ rows: ReadingRows) -> some View {
        Section(rows == .all || rows == .controls ? L("읽기", "Reading") : rows == .tags ? L("태그", "Tags") : L("메모", "Note")) {
            if rows == .all || rows == .controls {
                Picker(L("상태", "Status"), selection: readingStatusBinding) {
                    ForEach(PaperState.ReadingStatus.allCases, id: \.self) { status in
                        Label(readingStatusLabel(status), systemImage: status.symbolName)
                            .tag(status)
                    }
                }

                Toggle(L("즐겨찾기", "Favorite"), isOn: favoriteBinding)

                ratingControl
            }

            if rows == .all || rows == .tags {
                tagsRow
            }

            if rows == .all || rows == .memo {
                TextField(L("메모", "Note"), text: $noteDraft, axis: .vertical)
                    .lineLimit(rows == .memo ? 6 ... 8 : 3 ... 8)
                    .onSubmit { saveNoteIfNeeded() }
            }
        }
    }

    /// Every tag the library has, as chips; the ones this paper wears are
    /// filled, and a press puts one on or takes it off. Tags are made in
    /// the sidebar («New Tag…»), which this row says when there are none.
    @ViewBuilder
    private var tagsRow: some View {
        let worn = Set(paper?.meta.tagIDs ?? [])
        let tags = model.manifest.tags
        VStack(alignment: .leading, spacing: across ? 8 : 6) {
            Text(L("태그", "Tags"))
                .font(across ? .system(size: 11, weight: .semibold) : .body)
                .foregroundStyle(across ? .secondary : .primary)
                // `--papertime-tags=1`: what the row shows, for a probe — a
                // photograph of the inspector is blank (`cacheDisplay`).
                .onAppear {
                    guard Boot.isSet("PAPERTIME_TAGS") else { return }
                    let said = tags.map { "\($0.name)(\($0.color.rawValue))\(worn.contains($0.id) ? "*" : "")" }.joined(separator: ", ")
                    FileHandle.standardError.write(Data("tags row: [\(said)]\n".utf8))
                }
            // A tag is made where it is wanted: here, on the paper it is
            // for. It was made only in the sidebar, and this row could say
            // so and do nothing («태그는 왜 여기서 추가할 수가 없지?»).
            do {
                ChipFlow(spacing: 6) {
                    ForEach(tags) { tag in
                        let on = worn.contains(tag.id)
                        Button {
                            var ids = paper?.meta.tagIDs ?? []
                            if on { ids.removeAll { $0 == tag.id } } else { ids.append(tag.id) }
                            Task { await model.setTags(ids, for: paperID) }
                        } label: {
                            HStack(spacing: 5) {
                                Circle().fill(tag.color.swiftUIColor).frame(width: 7, height: 7)
                                Text(tag.name)
                            }
                            .font(.callout)
                            .padding(.horizontal, 9)
                            .padding(.vertical, 3)
                            .background(
                                Capsule().fill(on ? tag.color.swiftUIColor.opacity(0.22) : Color.primary.opacity(0.05))
                            )
                            .overlay(Capsule().strokeBorder(on ? tag.color.swiftUIColor.opacity(0.6) : Color.clear, lineWidth: 1))
                            .foregroundStyle(on ? Color.primary : Color.secondary)
                            .contentShape(Capsule())
                        }
                        .buttonStyle(.plain)
                        .accessibilityAddTraits(on ? [.isSelected] : [])
                    }
                    Button {
                        makesTag = true
                    } label: {
                        Label(L("새 태그", "New Tag"), systemImage: "plus")
                            .labelStyle(.titleAndIcon)
                            .font(.callout)
                            .padding(.horizontal, 9)
                            .padding(.vertical, 3)
                            .background(Capsule().fill(Color.primary.opacity(0.05)))
                            .foregroundStyle(.secondary)
                            .contentShape(Capsule())
                    }
                    .buttonStyle(.plain)
                    .help(L("태그를 만들어 이 논문에 달아요", "Make a tag and put it on this paper"))
                    .popover(isPresented: $makesTag, arrowEdge: .bottom) {
                        NewTagPopover { name, color in
                            makesTag = false
                            Task {
                                let tag = await model.addTag(named: name, color: color)
                                await model.setTags((paper?.meta.tagIDs ?? []) + [tag.id], for: paperID)
                            }
                        }
                    }
                }
            }
        }
    }

    private var readingStatusBinding: Binding<PaperState.ReadingStatus> {
        Binding(
            get: { paper?.state.readingStatus ?? .unread },
            set: { newValue in
                Task { await model.setReadingStatus(newValue, for: paperID) }
            }
        )
    }

    private var favoriteBinding: Binding<Bool> {
        Binding(
            get: { paper?.state.isFavorite ?? false },
            set: { newValue in
                Task { await model.setFavorite(newValue, for: paperID) }
            }
        )
    }

    private var ratingControl: some View {
        let rating = paper?.state.rating ?? 0
        return HStack {
            Text(L("별점", "Rating"))
            Spacer()
            ratingStars
        }
    }

    private var ratingStars: some View {
        let rating = paper?.state.rating ?? 0
        return HStack(spacing: 2) {
                ForEach(1 ... 5, id: \.self) { value in
                    Button {
                        // Tapping the current rating clears it, which is the
                        // only way to get back to "no rating".
                        let newValue = rating == value ? nil : value
                        Task { await model.setRating(newValue, for: paperID) }
                    } label: {
                        Image(systemName: rating >= value ? "star.fill" : "star")
                    }
                    .buttonStyle(.plain)
                    .foregroundStyle(rating >= value ? .yellow : .secondary)
                    .accessibilityLabel(L("별 \(value)개", "\(value) star\(value == 1 ? "" : "s")"))
                    .accessibilityAddTraits(rating >= value ? [.isSelected] : [])
                }
        }
    }

    private func readingStatusLabel(_ status: PaperState.ReadingStatus) -> String {
        switch status {
        case .unread: L("안 읽음", "Unread")
        case .reading: L("읽는 중", "Reading")
        case .read: L("읽음", "Read")
        }
    }

    /// The note is the one field that must not save on every keystroke, so it
    /// only flushes on submit and when the inspector goes away.
    private func saveNoteIfNeeded() {
        guard let paper, noteDraft != paper.state.summaryNote else { return }
        Task { await model.setSummaryNote(noteDraft, for: paperID) }
    }

    // MARK: - Identifiers

    @ViewBuilder
    private func identifiersSection(for paper: LoadedPaper) -> some View {
        Section(L("식별자", "Identifiers")) {
            identifierRow(label: "DOI", value: paper.meta.identifiers.doi)
            identifierRow(label: "arXiv", value: paper.meta.identifiers.arxiv)
            identifierRow(label: "PMID", value: paper.meta.identifiers.pmid)
            identifierRow(label: L("BibTeX 키", "BibTeX Key"), value: paper.meta.bibKey)
        }
    }

    @ViewBuilder
    private func identifierRow(label: String, value: String?) -> some View {
        if let value, !value.isEmpty {
            HStack {
                Text(label)
                    .foregroundStyle(.secondary)
                Spacer()
                Text(value)
                    .textSelection(.enabled)
                Button {
                    copyToPasteboard(value)
                } label: {
                    Image(systemName: "doc.on.doc")
                }
                .buttonStyle(.plain)
                .accessibilityLabel(L("\(label) 복사", "Copy \(label)"))
            }
        }
    }

    private func copyToPasteboard(_ string: String) {
        #if os(macOS)
        let pasteboard = NSPasteboard.general
        pasteboard.clearContents()
        pasteboard.setString(string, forType: .string)
        #else
        UIPasteboard.general.string = string
        #endif
    }

    // MARK: - Provenance

    @ViewBuilder
    private func provenanceFooter(for paper: LoadedPaper) -> some View {
        Section {
            VStack(alignment: .leading, spacing: 2) {
                Text(L("출처: \(humanized(paper.meta.provenance.source))", "Source: \(humanized(paper.meta.provenance.source))"))
                Text(
                    L(
                        "\(paper.meta.provenance.fetchedAt.formatted(date: .abbreviated, time: .shortened))에 가져옴",
                        "Fetched \(paper.meta.provenance.fetchedAt.formatted(date: .abbreviated, time: .shortened))"
                    )
                )
            }
            .font(.caption)
            .foregroundStyle(.secondary)
        }
    }

    private func humanized(_ source: Provenance.Source) -> String {
        switch source {
        case .doiContentNegotiation: L("DOI 콘텐츠 협상", "DOI Content Negotiation")
        case .crossref: "Crossref"
        case .openAlex: "OpenAlex"
        case .arxiv: "arXiv"
        case .semanticScholar: "Semantic Scholar"
        case .pdfDocumentInfo: L("PDF 문서 정보", "PDF Document Info")
        case .onDeviceModel: L("온디바이스 모델", "On-Device Model")
        case .heuristic: L("조판 규칙으로 읽음", "Heuristic Extraction")
        case .importedBibTeX: L("BibTeX에서 들여옴", "Imported BibTeX")
        case .importedRIS: L("RIS에서 들여옴", "Imported RIS")
        case .manual: L("직접 적음", "Entered by You")
        }
    }
}


/// A new tag, named and coloured in a popover over the tags it joins.
private struct NewTagPopover: View {
    let onCreate: (String, Tag.Color) -> Void
    @State private var name = ""
    @State private var color: Tag.Color = .blue
    @FocusState private var typing: Bool

    private var trimmed: String { name.trimmingCharacters(in: .whitespacesAndNewlines) }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            TextField(L("태그 이름", "Tag Name"), text: $name)
                .textFieldStyle(.plain)
                .font(.system(size: 13))
                .padding(.horizontal, 10)
                .frame(height: 28)
                .background(Capsule().fill(Color.primary.opacity(0.06)))
                .focused($typing)
                .onSubmit(create)
            HStack(spacing: 7) {
                ForEach(Tag.Color.allCases, id: \.self) { candidate in
                    Button {
                        color = candidate
                    } label: {
                        Circle()
                            .fill(candidate.swiftUIColor)
                            .frame(width: 18, height: 18)
                            .overlay {
                                if candidate == color {
                                    Circle().strokeBorder(.primary.opacity(0.7), lineWidth: 2)
                                }
                            }
                            .contentShape(Circle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(candidate.rawValue)
                    .accessibilityAddTraits(candidate == color ? [.isSelected] : [])
                }
                Spacer(minLength: 8)
                Button(L("만들기", "Create"), action: create)
                    .buttonStyle(.borderedProminent)
                    .buttonBorderShape(.capsule)
                    .controlSize(.small)
                    .disabled(trimmed.isEmpty)
            }
        }
        .padding(14)
        .frame(width: 280)
        .onAppear { typing = true }
    }

    private func create() {
        guard !trimmed.isEmpty else { return }
        onCreate(trimmed, color)
    }
}

/// Chips laid left to right, wrapping to the next line when the row is
/// full — what an `HStack` cannot do, and a `Grid` cannot do with chips of
/// different widths.
struct ChipFlow: Layout {
    var spacing: CGFloat = 6

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width = proposal.width ?? .infinity
        var x: CGFloat = 0, y: CGFloat = 0, rowHeight: CGFloat = 0, widest: CGFloat = 0
        for view in subviews {
            let size = view.sizeThatFits(.unspecified)
            if x > 0, x + size.width > width {
                x = 0
                y += rowHeight + spacing
                rowHeight = 0
            }
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
            widest = max(widest, x - spacing)
        }
        return CGSize(width: width == .infinity ? widest : width, height: y + rowHeight)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var x = bounds.minX, y = bounds.minY, rowHeight: CGFloat = 0
        for view in subviews {
            let size = view.sizeThatFits(.unspecified)
            if x > bounds.minX, x + size.width > bounds.maxX {
                x = bounds.minX
                y += rowHeight + spacing
                rowHeight = 0
            }
            view.place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(size))
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }
    }
}

/// The groups of the inspector's Info across a band: chosen in the rail at
/// the band's left and shown beside it, by the one view (`acrossBody`) — two
/// views each reading the choice left the lit one behind the shown one.
enum InfoGroup: String, CaseIterable, Identifiable {
    case overview, details, reading, file

    static let storageKey = "infoAcrossGroup"
    /// `--papertime-info-group=details`: a probe's group, kept nowhere.
    static var probeGroup: InfoGroup? { Boot.setting("PAPERTIME_INFO_GROUP").flatMap(InfoGroup.init(rawValue:)) }

    var id: String { rawValue }

    var title: String {
        switch self {
        case .overview: L("개요", "Overview")
        case .details: L("서지 정보", "Details")
        case .reading: L("읽기", "Reading")
        case .file: L("파일", "File")
        }
    }

    var symbol: String {
        switch self {
        case .overview: "doc.text.magnifyingglass"
        case .details: "text.book.closed"
        case .reading: "book"
        case .file: "doc"
        }
    }
}

/// Whether the inspector is a band across a window that stands tall.
private struct InspectorAcrossKey: EnvironmentKey {
    static let defaultValue = false
}

extension EnvironmentValues {
    var inspectorAcross: Bool {
        get { self[InspectorAcrossKey.self] }
        set { self[InspectorAcrossKey.self] = newValue }
    }
}
