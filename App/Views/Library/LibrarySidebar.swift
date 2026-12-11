import LibraryStore
import PaperCore
import SwiftUI

/// The source list: built-in scopes, collections, and tags.
///
/// Not a `List(selection:)`. The system paints a selected sidebar row in the
/// accent while the list has keyboard focus and in grey the moment focus
/// moves to the papers — which, on a panel, read as "inactive" and, on the
/// window's glass, read as a smudge. Which shelf you are on is not a fact
/// about where the keyboard is pointing, so each row marks itself: the
/// accent for its words on a pale tint of the accent behind them, the shape
/// the folder's name takes in the header and a passage takes in a note.
struct LibrarySidebar: View {
    @Environment(AppModel.self) private var app
    @State private var showsAllAuthors = false
    /// Folded to begin with, and remembered after that.
    ///
    /// The names are the longest run in the list and the least often wanted —
    /// a library of eighty papers has fifty of them, and they pushed the
    /// graph off the bottom of the source list. Somebody who opens the fold
    /// wants it open tomorrow too, so this is kept rather than reset with the
    /// view.
    @AppStorage("sidebarShowsAuthors") private var authorsAreShown = false
    @Bindable var model: LibraryModel

    /// Where the shelf you are on sits, in the list's own space — one shape
    /// for the whole list, so it can travel between rows.
    ///
    /// Held in an object the glass reads and this view does not. As a plain
    /// `@State` here, each step of a scroll — which moves the lit row, which
    /// changes the preference — drew the whole sidebar again, every row and
    /// every count, to move one shape.
    @State private var lit = LitPlace()
    /// Whether the pointer is over the search row, which is the only row
    /// that carries a control of its own.
    @State private var hoveringSearch = false
    /// And whether it is over the button itself, which answers on its own.
    @State private var hoveringDismiss = false

    @State private var isPresentingNewCollection = false
    /// The area being made or renamed, when the name sheet is up.
    @State private var areaPrompt: AreaPrompt?
    @State private var isPresentingNewProject = false
    @State private var isPresentingNewTag = false
    @State private var newCollectionName = ""

    var body: some View {
        list
            // The rows clip their own backgrounds, so a shape that travels
            // between them cannot live in one. It is drawn once, behind the
            // whole list, at whichever row is lit.
            .scrollContentBackground(.hidden)
            .background(alignment: .topLeading) {
                if !across { LitGlass(place: lit, model: model) }
            }
            .onPreferenceChange(LitShelf.self) { [lit] frame in lit.frame = frame }
            #if os(macOS)
            // Takes papers dropped on any row (`SidebarDrops`); clicks pass.
            .overlay { SidebarDropCatcher(model: model) }
            #endif
    }

    /// The way out of a search: a small round button in the row's corner, on
    /// the Mac while the pointer is over the row and on a touch screen
    /// always — there is no hovering with a finger, and a control that only
    /// appears under a pointer does not exist on an iPad.
    ///
    /// A button, not a character. An × drawn as text is something you have to
    /// guess is pressable; this is the thing a token or a tab is closed with
    /// everywhere else — a filled disc that darkens under the pointer, with a
    /// target bigger than the mark inside it.
    /// Whether the cross is on the row at all: under the pointer on the Mac,
    /// always on a touch screen.
    private var dismissShown: Bool {
        #if os(macOS)
        hoveringSearch
        #else
        true
        #endif
    }

    @ViewBuilder
    private var dismissSearch: some View {
        Button {
            model.clearSearchResults()
        } label: {
            Image(systemName: "xmark")
                .font(.system(size: 8, weight: .bold))
                .foregroundStyle(hoveringDismiss ? Color.primary : .secondary)
                .frame(width: 17, height: 17)
                .background {
                    Circle().fill(hoveringDismiss ? AnyShapeStyle(.tertiary) : AnyShapeStyle(.quaternary))
                }
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .onHover { hoveringDismiss = $0 }
        // In the corner, not over it. Hanging the button outside the row put
        // half of it past the edge a list row clips at, so the disc came out
        // with its top and its right side sliced off. Flush with the row's
        // own bounds is as far into the corner as it can go and still be
        // drawn whole.
        .padding(.top, 1)
        .padding(.trailing, 1)
        .opacity(dismissShown ? 1 : 0)
        .animation(Motion.tap, value: dismissShown)
        .animation(Motion.tap, value: hoveringDismiss)
        .accessibilityLabel(L("찾기 끝내기", "Clear Search"))
        .help(L("찾기 끝내기", "Clear Search"))
    }

    /// Whether the shelves stand across a band of a window that stands
    /// tall, rather than down a column (`RootView`).
    @Environment(\.shelvesAcross) private var across

    private var list: some View {
        Group {
            if across {
                shelvesAcross
                    .environment(\.shelvesAcross, true)
            } else {
                sections
            }
        }
        .navigationTitle(model.displayName)
        #if os(macOS)
        .sheet(isPresented: $isPresentingNewProject) {
            ProjectNameSheet { name in
                Task { if let id = await model.createProject(named: name) { model.scope = .projects(id) } }
            }
        }
        #endif
        .sheet(item: $areaPrompt) { prompt in
            AreaNameSheet(prompt: prompt) { name in
                Task {
                    switch prompt {
                    case let .create(parent):
                        if let made = await model.notes.createArea(named: name, inside: parent) {
                            model.scope = .knowledge(made)
                        }
                    case let .rename(area):
                        if let renamed = await model.notes.renameArea(area, to: name),
                           model.scope == .knowledge(area) {
                            model.scope = .knowledge(renamed)
                        }
                    }
                }
            }
        }
        .sheet(isPresented: $isPresentingNewCollection) {
            NewCollectionSheet(
                name: $newCollectionName,
                onCreate: { name in
                    Task { await model.addCollection(named: name) }
                }
            )
        }
        .sheet(isPresented: $isPresentingNewTag) {
            NewTagSheet { name, color in
                Task { await model.addTag(named: name, color: color) }
            }
        }
    }

    private var sections: some View {
        List {
            if !model.searchQuery.isEmpty {
                // A search is somewhere you can be, not a filter left switched
                // on somewhere off-screen — so it gets a row of its own, at the
                // top, and it can be dismissed from there.
                Section { shelfRows0 }
            }

            // The libraries, at the top, where the one library's name used to
            // sit. A library used to be a folder; now it is as many folders as
            // you point it at, each keeping its own records — and its own
            // notes, tags and collections — beside its own PDFs, so
            // disconnecting one leaves it exactly as it was.
            Section { shelfRows1 } header: {
                Text(L("라이브러리", "Libraries"))
                    // Lines the first row up with the first paper across the
                    // way: the list column's header is taller than this one,
                    // and the two rows underneath should sit level.
                    .padding(.bottom, 13)
            }

            // Three groups with air between them, because the shelves
            // answer three different questions: what a thing is, how far
            // through it you are, and what you did about it. Nine rows in one
            // run made you read all nine to find the one you wanted. No
            // headings — a name over three rows is a label for something that
            // does not need naming.
            Section { shelfRows2 } header: {
                // No name: these are not a category, they are the list. The
                // header is here only for the air a section gets from having
                // one — without it the shelves sit flush against the
                // libraries above them.
                Color.clear.frame(height: 8)
            }

            // How far through. One paper is on exactly one of these, and
            // dropping it on another is how it moves.
            Section { shelfRows3 } header: {
                Color.clear.frame(height: 8)
            }

            // What you did about it, and what is open right now — a row of
            // tabs, as a shelf. From here a paper is closed, or put beside
            // another.
            Section { shelfRows4 } header: {
                Color.clear.frame(height: 8)
            }

            // What to read next, and when: the week across every plan, then
            // each plan with how far through it is.
            Section(L("계획", "Plans")) { shelfRows5 }

            // The slip-box's places (1.1): what was written against a
            // source, what was written in one's own words — filed in areas
            // that are folders under the notes folder.
            Section(L("슬립박스", "Slip-Box")) { shelfRows6 }

            Section(L("컬렉션", "Collections")) { shelfRows7 }

            Section(L("태그", "Tags")) { shelfRows8 }

            authorsSection

            if Legacy.graph {
                Section {
                    Label {
                        Text(L("그래프", "Graph"))
                    } icon: {
                        GraphSymbol(colored: model.scope == .graph)
                    }
                    .scopeRow(.graph, in: model)
                }
            }
        }
        .hiddenScrollers()
        // The source list used to get this from being a split view's sidebar.
        // Laying the columns out ourselves means asking for it: without it the
        // rows come back with separator lines under them.
        #if os(macOS)
        .listStyle(.sidebar)
        .scrollContentBackground(.hidden)
        #endif
    }

    // MARK: Across a band

    /// The group in front across a band; the lit shelf's group on a change.
    @AppStorage("shelvesAcrossGroup") private var storedGroup: ShelfGroup = .library
    /// `--papertime-shelf-group=plans`: a probe's group, kept nowhere — and
    /// ahead of the one kept, which a probe before it may have left.
    private static let probeGroup = ShelfGroup(rawValue: Boot.setting("PAPERTIME_SHELF_GROUP") ?? "")
    private var groupInFront: ShelfGroup { Self.probeGroup ?? storedGroup }

    /// The shelves across a band of a window that stands tall: the groups as
    /// tabs filling the band's head — the way a window's tabs fill its width
    /// — and the one in front's shelves as tiles under them, each a block
    /// with its name and its count, sharing the band's width between them
    /// and running on to the right only when there are too many to share it.
    /// Rows in columns were a list laid on its side: eleven small rows with
    /// the band empty beside them, or three with it empty altogether («너무
    /// 조잡하고… 여백이 많으면 각 항목들을 그냥 큰 블럭으로», 2026-12-11).
    private var shelvesAcross: some View {
        VStack(alignment: .leading, spacing: 6) {
            BandTabs(
                tabs: shownGroups.map { .init(item: $0, title: $0.title, symbol: $0.symbol) },
                selection: Binding(get: { groupInFront }, set: { storedGroup = $0 })
            )
            GeometryReader { proxy in
                ScrollView(.horizontal) {
                    ShelfFlow(width: proxy.size.width, minTile: groupInFront == .library ? 80 : 150) {
                        shelfGroupRows(groupInFront)
                    }
                    .frame(height: proxy.size.height)
                }
                .scrollIndicators(.never)
            }
            .labelStyle(SidebarLabelStyle(symbolColor: nil))
            .font(.system(size: 13))
        }
        .padding(Band.inset)
        // The group of the shelf being shown is the one in front when the
        // band comes in; choosing another group stays until the shelf moves.
        .onAppear { storedGroup = ShelfGroup.of(model.scope) }
        .onChange(of: model.scope) { _, scope in
            let group = ShelfGroup.of(scope)
            if group != storedGroup { withAnimation(Motion.move) { storedGroup = group } }
        }
    }

    /// The groups with something in them; the library, plans and the
    /// slip-box always, since their rows are where new things are made.
    private var shownGroups: [ShelfGroup] {
        ShelfGroup.allCases.filter { group in
            switch group {
            case .authors: !model.authorRanking.isEmpty
            default: true
            }
        }
    }

    @ViewBuilder
    private func shelfGroupRows(_ group: ShelfGroup) -> some View {
        switch group {
        case .library:
            if !model.searchQuery.isEmpty {
                ShelfBreak(L("찾기", "Search"))
                shelfRows0
            }
            // Inside a folder the band is the way down to it and what is
            // one step further, and nothing else: the kinds and the reading
            // shelves beside a row of folders were one run of tiles nobody
            // could tell apart («구분이 안돼서 산만해», 2026-12-11). They are
            // back the moment you step out — the lit tile is the way out.
            if model.openFolder == nil {
                ShelfBreak(L("라이브러리", "Libraries"))
            } else {
                // The way down to where you are, held in one dashed outline:
                // the folders above, as a thing apart from the folders
                // inside («상위 폴더들은 한번 더 점선 박스로 묶는다던지»).
                ShelfBreak(tray: true)
            }
            shelfRows1
            if model.openFolder == nil {
                ShelfBreak(L("종류", "Kind"))
                shelfRows2
                ShelfBreak(L("읽기", "Reading"))
                shelfRows3
                ShelfBreak(L("모아 보기", "Gathered"))
                shelfRows4
            }
        case .plans: shelfRows5
        case .slipBox: shelfRows6
        case .collections: shelfRows7
        case .tags: shelfRows8
        case .authors:
            ForEach(model.authorRanking) { author in
                Label(author.name, systemImage: "person")
                    .count(author.count, current: model.scope == .author(author.key))
                    .scopeRow(.author(author.key), in: model)
            }
        }
    }

    // MARK: The shelves' rows, one run per section

    @ViewBuilder
    private var shelfRows0: some View {
                    Label {
                        VStack(alignment: .leading, spacing: 1) {
                            Text(L("찾은 것", "Search Results"))
                            Text(model.searchQuery)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                                .lineLimit(1)
                        }
                    } icon: {
                        Image(systemName: "magnifyingglass")
                    }
                    // The count steps aside for the button rather than
                    // sharing the corner with it: a number with a cross on
                    // top of it is two things in one place, and the one you
                    // can press has to win.
                    .count(dismissShown ? nil : model.searchResultCount,
                           current: model.scope == .searchResults)
                    .scopeRow(.searchResults, in: model)
                    // A search you have finished with should be as easy to
                    // put away as it was to open. It stayed until it was
                    // replaced, or until somebody thought to look in a
                    // context menu for it.
                    .overlay(alignment: .topTrailing) { dismissSearch }
                    .onHover { hoveringSearch = $0 }
                    .contextMenu {
                        Button(L("찾기 끝내기", "Clear Search")) { model.clearSearchResults() }
                    }
                }

    @ViewBuilder
    private var shelfRows1: some View {
                // Inside a folder, the other libraries step out of the way and
                // this one's own folders take their place. A term of lectures
                // is twenty folders, and a list that showed every library's
                // every folder at once would be the thing this was meant to
                // prevent — so the list shows one path at a time: the way down
                // to where you are, and what is one step further.
                ForEach(shownFolders, id: \.url) { source in
                    Label {
                        FolderName(name: source.url.lastPathComponent)
                    } icon: {
                        Image(systemName: source.provider.symbolName)
                    }
                    // What the library's own shelf shows: the PDFs at its top.
                    .count(model.directCount(in: source.url),
                           current: model.scope == .folder(source.url))
                    .scopeRow(.folder(source.url), in: model, whenCurrent: {
                        withAnimation(Motion.surface) { model.scope = model.homeScope }
                    })
                    .contextMenu {
                        Button {
                            #if os(macOS)
                            NSWorkspace.shared.activateFileViewerSelecting([source.url])
                            #endif
                        } label: {
                            Label(L("Finder에서 보기", "Show in Finder"), systemImage: "folder")
                        }
                        Button {
                            Task { await newPlan(from: .folder(source.url), named: source.url.lastPathComponent) }
                        } label: {
                            Label(L("계획으로 만들기", "Make a Plan"), systemImage: "point.topleft.down.to.point.bottomright.curvepath")
                        }
                        if source.url != model.location.url {
                            Divider()
                            Button(role: .destructive) {
                                Task { await app.disconnectFolder(at: source.url) }
                            } label: {
                                Label(L("연결 해제", "Disconnect"), systemImage: "eject")
                            }
                        }
                    }
                    .help(source.url.path(percentEncoded: false))
                }
                folderTree
                if model.openFolder == nil {
                    ShelfAddRow(title: L("라이브러리 더하기…", "Add Library…")) {
                        app.addLibraryFolder()
                    }
                }
            }

    @ViewBuilder
    private var shelfRows2: some View {
                // What a thing is — and, since 1.1, where the library starts.
                // «All» went (2026-11-18, the user's ask): one table cannot
                // have the right columns for papers, books and documents at
                // once, and a semester's slides under «Authors · Year ·
                // Venue» were a column of dashes. All three rows always show,
                // empty ones included — they are the three answers to one
                // question — and dropping a paper on one is how it changes
                // kind, the way dropping it on «읽음» marks it read.
                ForEach(ShelfKind.allCases, id: \.self) { kind in
                    let scope = LibraryModel.Scope.of(kind)
                    Label(kind.label, systemImage: kind.symbolName)
                        .count(kindCount(kind), current: model.scope == scope)
                        .scopeRow(scope, in: model)
                        .dropTarget(in: model) { await model.setKind(kind, for: $0) }
                }
            }

    @ViewBuilder
    private var shelfRows3: some View {
                Label(L("안 읽음", "Unread"), systemImage: "circle")
                    .count(model.counts.unread, current: model.scope == .unread)
                    .scopeRow(.unread, in: model)
                    .dropTarget(in: model) { await model.setReadingStatus(.unread, for: $0) }
                Label(L("읽는 중", "Reading"), systemImage: "circle.lefthalf.filled")
                    .count(model.counts.reading, current: model.scope == .reading)
                    .scopeRow(.reading, in: model)
                    .dropTarget(in: model) { await model.setReadingStatus(.reading, for: $0) }
                Label(L("읽음", "Read"), systemImage: "checkmark.circle")
                    .count(model.counts.read, current: model.scope == .read)
                    .scopeRow(.read, in: model)
                    .dropTarget(in: model) { await model.setReadingStatus(.read, for: $0) }
            }

    @ViewBuilder
    private var shelfRows4: some View {
                Label(L("즐겨찾기", "Favorites"), systemImage: "star")
                    .count(model.counts.favorites, current: model.scope == .favorites)
                    .scopeRow(.favorites, in: model)
                    .dropTarget(in: model) { await model.setFavorite(true, for: $0) }
                Label(L("살펴볼 것", "Needs Review"), systemImage: "exclamationmark.triangle")
                    .count(model.counts.needsReview, current: model.scope == .needsReview)
                    .scopeRow(.needsReview, in: model)
                Label(L("열린 문서", "Open Documents"), systemImage: "rectangle.on.rectangle")
                    .count(model.openPaperIDs.count, current: model.scope == .open)
                    .scopeRow(.open, in: model)
            }

    @ViewBuilder
    private var shelfRows5: some View {
                Label(L("이번 주", "This Week"), systemImage: "calendar")
                    .count(model.thisWeekCount, current: model.scope == .thisWeek)
                    .scopeRow(.thisWeek, in: model)
                ForEach(model.plans) { plan in
                    let papers = plan.readingOrder.compactMap(model.paper)
                    let read = papers.filter { $0.state.readingStatus == .read }.count
                    Label {
                        if across {
                            // A tile has the room: the name whole, and how
                            // far along as a line under it.
                            VStack(alignment: .leading, spacing: 7) {
                                Text(plan.name).lineLimit(2)
                                PlanBar(fraction: papers.isEmpty ? 0 : Double(read) / Double(papers.count))
                            }
                        } else {
                            HStack(spacing: 6) {
                                Text(plan.name).lineLimit(1)
                                Spacer(minLength: 2)
                                PlanDonut(fraction: papers.isEmpty ? 0 : Double(read) / Double(papers.count))
                            }
                        }
                    } icon: {
                        Image(systemName: "point.topleft.down.to.point.bottomright.curvepath")
                    }
                    .rowBadge(Text("\(read)/\(papers.count)").monospacedDigit()
                        .foregroundStyle(model.scope == .plan(plan.id) ? AnyShapeStyle(.tint) : AnyShapeStyle(.secondary)))
                    .scopeRow(.plan(plan.id), in: model)
                    .dropTarget(in: model) { await model.addToPlan(plan.id, papers: [$0]) }
                    .contextMenu {
                        Button(L("이름 바꾸기…", "Rename…")) { Task { await renamePlan(plan) } }
                        Divider()
                        Button(L("지우기…", "Delete…"), role: .destructive) { Task { await deletePlan(plan) } }
                    }
                }
                ShelfAddRow(title: L("새 계획…", "New Plan…")) {
                    Task { await newPlan(from: nil, named: nil) }
                }
                // What a plan is, said once, where the button is — until the
                // first one exists.
                if model.plans.isEmpty {
                    Text(L("한 계열의 논문을 모아 읽을 날을 정해요", "Gather a line of papers and give them days."))
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.leading, 2)
                }
            }

    @ViewBuilder
    private var shelfRows6: some View {
                ShelfBreak(L("노트", "Notes"))
                Label(L("문헌 노트", "Literature Notes"), systemImage: "text.quote")
                    .count(model.notes.literature.count, current: model.scope == .notes)
                    .scopeRow(.notes, in: model)
                Label(L("지식", "Knowledge"), systemImage: "lightbulb")
                    .count(model.notes.knowledge.count, current: model.scope == .knowledge(nil))
                    .scopeRow(.knowledge(nil), in: model)
                    .noteDropTarget { await model.notes.move($0, toArea: "") }
                ForEach(model.notes.areas, id: \.self) { area in
                    Label(KnowledgeArea.name(area), systemImage: "folder")
                        .count(model.notes.knowledge(in: area).count, current: model.scope == .knowledge(area))
                        .shelfIndent(CGFloat(KnowledgeArea.depth(area)) * 11)
                        .scopeRow(.knowledge(area), in: model)
                        .noteDropTarget { await model.notes.move($0, toArea: area) }
                        .contextMenu {
                            Button(L("안에 새 영역…", "New Area Inside…")) { areaPrompt = .create(inside: area) }
                            Button(L("이름 바꾸기…", "Rename…")) { areaPrompt = .rename(area) }
                            #if os(macOS)
                            Button(L("Finder에서 보기", "Show in Finder")) {
                                NSWorkspace.shared.activateFileViewerSelecting([model.notes.looseBox.appending(path: area, directoryHint: .isDirectory)])
                            }
                            #endif
                            Divider()
                            Button(L("영역 지우기 — 노트는 위로 옮겨요", "Delete Area — Notes Move Up"), role: .destructive) {
                                if model.scope == .knowledge(area) { model.scope = .knowledge(nil) }
                                Task { await model.notes.removeArea(area) }
                            }
                        }
                }
                if !model.notes.areas.isEmpty, !model.notes.knowledge(in: "").isEmpty {
                    Label(L("분류 안 함", "Unfiled"), systemImage: "tray")
                        .count(model.notes.knowledge(in: "").count, current: model.scope == .knowledge(""))
                        .shelfIndent(11)
                        .scopeRow(.knowledge(""), in: model)
                        .noteDropTarget { await model.notes.move($0, toArea: "") }
                }
                ShelfAddRow(title: L("새 영역…", "New Area…")) {
                    areaPrompt = .create(inside: "")
                }
                #if os(macOS)
                // What is being made from the reading: planned backwards from
                // a deadline. A paper dropped on a project is something it
                // draws on.
                ShelfBreak(L("프로젝트", "Projects"))
                Label(L("프로젝트", "Projects"), systemImage: "flag")
                    .count(model.activeProjects.count, current: model.scope == .projects(nil))
                    .scopeRow(.projects(nil), in: model)
                ForEach(model.activeProjects) { project in
                    Label(project.name, systemImage: project.status == .paused ? "pause.circle" : "circle.dotted")
                        // How long is left, the way the project's head says it.
                        .rowBadge(project.daysLeft(today: model.today).map {
                            Text(ProjectText.dday($0)).monospacedDigit()
                                .foregroundStyle(model.scope == .projects(project.id) ? AnyShapeStyle(.tint) : AnyShapeStyle(.secondary))
                        })
                        .shelfIndent(11)
                        .scopeRow(.projects(project.id), in: model)
                        .dropTarget(in: model) { await model.addToProject(project.id, papers: [$0]) }
                }
                ShelfAddRow(title: L("새 프로젝트…", "New Project…")) {
                    isPresentingNewProject = true
                }
                #endif
            }

    @ViewBuilder
    private var shelfRows7: some View {
                ForEach(model.collections.collections) { collection in
                    Label(collection.name, systemImage: symbolName(for: collection))
                        .count(model.counts.collections[collection.id] ?? 0, current: model.scope == .collection(collection.id))
                        .scopeRow(.collection(collection.id), in: model)
                        .dropTarget(in: model, isEnabled: !collection.isSmart) { paperID in
                            await model.addToCollection(collection.id, paperID: paperID)
                        }
                        .contextMenu {
                            Button(L("계획으로 만들기", "Make a Plan")) {
                                Task { await newPlan(from: .collection(collection.id), named: collection.name) }
                            }
                        }
                }
                ShelfAddRow(title: L("새 컬렉션…", "New Collection…")) {
                    newCollectionName = ""
                    isPresentingNewCollection = true
                }
            }

    @ViewBuilder
    private var shelfRows8: some View {
                ForEach(model.manifest.tags) { tag in
                    Label {
                        Text(tag.name)
                    } icon: {
                        Circle()
                            .fill(tag.color.swiftUIColor)
                            .frame(width: 10, height: 10)
                            .accessibilityHidden(true)
                    }
                    .count(model.counts.tags[tag.id] ?? 0, current: model.scope == .tag(tag.id))
                    .scopeRow(.tag(tag.id), in: model)
                    .dropTarget(in: model) { await model.addTag(tag.id, to: $0) }
                    .contextMenu {
                        Button(L("계획으로 만들기", "Make a Plan")) {
                            Task { await newPlan(from: .tag(tag.id), named: tag.name) }
                        }
                    }
                }
                // The way a tag comes to be. There was none: tags could be
                // worn — dropped onto, filtered by — but never made, so a
                // library that had none stayed that way.
                ShelfAddRow(title: L("새 태그…", "New Tag…")) {
                    isPresentingNewTag = true
                }
            }

    // MARK: Plans

    /// The New Plan sheet — named after a shelf and holding its papers when
    /// it is made from one, else holding whatever is picked in the list.
    private func newPlan(from shelf: LibraryModel.Scope?, named name: String?) async {
        let papers = shelf.map { model.paperIDs(in: $0) } ?? Array(model.selection)
        app.planning.sheet = .new(name: name ?? "", papers: papers)
    }

    private func renamePlan(_ plan: ReadingPlan) async {
        app.planning.prompt = .renamePlan(plan.id)
    }

    private func deletePlan(_ plan: ReadingPlan) async {
        app.planning.deleting = plan.id
    }

    /// Who is on the most papers here.
    ///
    /// A shelf has a shape, and this is it: the names that keep coming back.
    /// Ten of them fit without turning the source list into a directory; the
    /// rest are one click away.
    @ViewBuilder
    private var authorsSection: some View {
        let ranking = model.authorRanking
        if !ranking.isEmpty {
            Section(L("저자", "Authors"), isExpanded: $authorsAreShown) {
                ForEach(showsAllAuthors ? ranking : Array(ranking.prefix(10))) { author in
                    Label(author.name, systemImage: "person")
                        .count(author.count, current: model.scope == .author(author.key))
                        .scopeRow(.author(author.key), in: model)
                }
                if ranking.count > 10 {
                    Button(showsAllAuthors ? L("줄이기", "Show Fewer") : L("\(ranking.count)명 모두 보기", "Show All \(ranking.count)")) {
                        withAnimation(Motion.move) { showsAllAuthors.toggle() }
                    }
                    .buttonStyle(.plain)
                    .foregroundStyle(.secondary)
                    .font(.callout)
                }
            }
        }
    }

    /// Which libraries the top of the list shows.
    ///
    /// All of them, until one is opened — then only the one you are inside,
    /// because the others are not where you are and their folders are not
    /// what you asked for.
    private var shownFolders: [LibraryLocation] {
        guard let open = model.openFolder else { return model.sources }
        let trail = model.folderTrail(to: open)
        guard let root = trail.first else { return model.sources }
        return model.sources.filter { $0.url.path(percentEncoded: false) == root.path(percentEncoded: false) }
    }

    /// The way down to where you are, and what is one step further.
    ///
    /// The rows under the root are the trail — press one and you are there —
    /// and under the last of them, its own folders. Pressing the one you are
    /// already on goes back out, and pressing a library root when you are on
    /// it goes back to «모두»: a list you can get into and not out of is a
    /// list with a trapdoor, and the way out has to be the row you are
    /// looking at.
    @ViewBuilder
    private var folderTree: some View {
        if let open = model.openFolder {
            let trail = model.folderTrail(to: open)
            ForEach(Array(trail.dropFirst().enumerated()), id: \.element) { step, url in
                folderRow(url, depth: step + 1, isOpen: url == open)
                    .modifier(TrailStep())
            }
            // Across a band the two are told apart by where they stand:
            // the way here in one run, joined by arrows and outlined, and
            // what is inside beside it.
            if !model.subfolders(of: open).isEmpty {
                ShelfBreak()
            }
            ForEach(model.subfolders(of: open)) { node in
                folderRow(node.url, depth: trail.count, isOpen: false, count: node.count)
            }
        }
    }

    private func folderRow(_ url: URL, depth: Int, isOpen: Bool, count: Int? = nil) -> some View {
        Label(url.lastPathComponent, systemImage: isOpen ? "folder.fill" : "folder")
            .count(count ?? model.directCount(in: url),
                   current: model.scope == .folder(url))
            .shelfIndent(CGFloat(depth) * 11)
            .scopeRow(.folder(url), in: model, whenCurrent: {
                // Already here: the press means "out", and out of a library
                // root means out of the folders.
                withAnimation(Motion.surface) {
                    model.scope = model.folderAbove(url).map(LibraryModel.Scope.folder) ?? model.homeScope
                }
            })
    }

    private func kindCount(_ kind: ShelfKind) -> Int {
        switch kind {
        case .paper: model.counts.papers
        case .book: model.counts.books
        case .document: model.counts.documents
        }
    }

    private func symbolName(for collection: Collection) -> String {
        collection.isSmart ? "folder.badge.gearshape" : collection.symbolName
    }
}

/// Small name-only sheet for creating a manual collection.
private struct NewCollectionSheet: View {
    @Binding var name: String
    let onCreate: (String) -> Void

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                TextField(L("컬렉션 이름", "Collection Name"), text: $name)
            }
            .formStyle(.grouped)
            .navigationTitle(L("새 컬렉션", "New Collection"))
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(L("취소", "Cancel")) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(L("만들기", "Create")) {
                        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
                        guard !trimmed.isEmpty else { return }
                        onCreate(trimmed)
                        dismiss()
                    }
                    .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
        #if os(macOS)
        .frame(minWidth: 320, minHeight: 140)
        #endif
    }
}

/// A name and a colour for a new tag: the field, and the palette as a row of
/// swatches — a colour is seen, not read, so the swatches carry no names.
struct NewTagSheet: View {
    let onCreate: (String, Tag.Color) -> Void

    @State private var name = ""
    @State private var color: Tag.Color = .blue
    @Environment(\.dismiss) private var dismiss

    private var trimmed: String { name.trimmingCharacters(in: .whitespacesAndNewlines) }

    var body: some View {
        NavigationStack {
            Form {
                TextField(L("태그 이름", "Tag Name"), text: $name)
                HStack(spacing: 8) {
                    Text(L("색", "Color"))
                    Spacer()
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
                }
            }
            .formStyle(.grouped)
            .navigationTitle(L("새 태그", "New Tag"))
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(L("취소", "Cancel")) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(L("만들기", "Create")) {
                        guard !trimmed.isEmpty else { return }
                        onCreate(trimmed, color)
                        dismiss()
                    }
                    .disabled(trimmed.isEmpty)
                }
            }
        }
        #if os(macOS)
        .frame(minWidth: 380, minHeight: 170)
        #endif
    }
}

extension Tag.Color {
    /// Maps the library's persisted tag palette onto system colors, so tag
    /// swatches always match the platform's semantic palette.
    var swiftUIColor: Color {
        switch self {
        case .red: .red
        case .orange: .orange
        case .yellow: .yellow
        case .green: .green
        case .mint: .mint
        case .teal: .teal
        case .blue: .blue
        case .indigo: .indigo
        case .purple: .purple
        case .pink: .pink
        case .gray: .gray
        }
    }
}

/// Makes a sidebar row accept a dragged paper.
///
/// Filing a paper by dragging it onto the thing you want it filed under is the
/// gesture people already know from Finder and Mail, and it is faster than
/// finding the same action in a menu.
private struct PaperDropTarget: ViewModifier {
    let model: LibraryModel
    let isEnabled: Bool
    let handle: (UUID) async -> Void

    @State private var isTargeted = false

    func body(content: Content) -> some View {
        content
            // A ring, not the row's background — the background belongs to
            // whichever row is chosen, and a drop can land on any of them.
            .overlay(
                RoundedRectangle(cornerRadius: Corner.row, style: .continuous)
                    .strokeBorder(Color.accentColor.opacity(isTargeted ? 0.6 : 0), lineWidth: 1.5)
                    .padding(.horizontal, -8)
                    .padding(.vertical, -3)
            )
            #if os(macOS)
            // In AppKit, found by the catcher over the whole sidebar — see
            // `SidebarDrops`: SwiftUI's own drop in this list worked once.
            .background(SidebarDropMark(isEnabled: isEnabled, action: handle, lit: $isTargeted))
            #else
            .dropDestination(for: PaperTransfer.self) { items, _ in
                guard isEnabled, !items.isEmpty else { return false }
                // A drag that started on one of several selected rows brings
                // all of them.
                Task {
                    var seen: Set<UUID> = []
                    for item in items {
                        for id in model.draggedPapers(startingAt: item.id)
                        where seen.insert(id).inserted {
                            await handle(id)
                        }
                    }
                }
                return true
            } isTargeted: { targeted in
                isTargeted = isEnabled && targeted
            }
            #endif
    }
}

/// Makes a sidebar row take a dragged note — an area files it there.
private struct NoteDropTarget: ViewModifier {
    let handle: (String) async -> Void
    @State private var isTargeted = false

    func body(content: Content) -> some View {
        content
            .overlay(
                RoundedRectangle(cornerRadius: Corner.row, style: .continuous)
                    .strokeBorder(Color.accentColor.opacity(isTargeted ? 0.6 : 0), lineWidth: 1.5)
                    .padding(.horizontal, -8)
                    .padding(.vertical, -3)
            )
            #if os(macOS)
            .background(SidebarDropMark(isEnabled: true, noteAction: handle, lit: $isTargeted))
            #else
            .dropDestination(for: NoteTransfer.self) { items, _ in
                guard !items.isEmpty else { return false }
                Task { for item in items { await handle(item.id) } }
                return true
            } isTargeted: { isTargeted = $0 }
            #endif
    }
}

extension View {
    func noteDropTarget(_ handle: @escaping (String) async -> Void) -> some View {
        modifier(NoteDropTarget(handle: handle))
    }

    func dropTarget(
        in model: LibraryModel,
        isEnabled: Bool = true,
        handle: @escaping (UUID) async -> Void
    ) -> some View {
        modifier(PaperDropTarget(model: model, isEnabled: isEnabled, handle: handle))
    }
}


/// A row of the source list that stands for a scope: pressed, it becomes the
/// scope; when it is the scope, it says so in the accent.
private struct ScopeRow: ViewModifier {
    @Environment(AppModel.self) private var app
    let scope: LibraryModel.Scope
    let model: LibraryModel
    /// What pressing the row you are already on means. Nothing, for most
    /// rows — pressing «논문» twice should not take you somewhere. For a
    /// folder it means "out one level", which is the only way back out.
    var whenCurrent: (() -> Void)?

    private var isCurrent: Bool { model.scope == scope }

    /// The colour the chosen row's symbol takes. The source list's own icon
    /// colouring ignores the row's foreground style, so the label is drawn
    /// here, symbol first. States get the system's colours for states —
    /// reading is under way, read is done, review is wanted — and places
    /// take the accent, so the strip reads as one thing with a few meanings.
    private var symbolColor: Color { Self.symbolColor(for: scope) }

    static func symbolColor(for scope: LibraryModel.Scope) -> Color {
        switch scope {
        case .reading: .orange
        case .read: .green
        case .favorites: .yellow
        case .needsReview: .red
        default: .accentColor
        }
    }

    /// The three colours the graph draws its connections in, for its row.
    static let graphColors: [Color] = [.blue, .purple, .pink]
    @Environment(\.colorScheme) private var colorScheme

    /// The row's colour made fit for words: a yellow star reads, yellow
    /// type on a pale wash over a blue desktop does not. Deepened toward
    /// black in the light, lifted toward white in the dark.
    private var textColor: Color {
        symbolColor.mixed(with: colorScheme == .dark ? .white : .black, by: colorScheme == .dark ? 0.25 : 0.4)
    }

    /// A pale wash of a shelf's colour; for the graph, the three colours of
    /// its connections running into one another. Asked for by the one lit
    /// shape the list draws, which is not inside any row.
    static func ground(for scope: LibraryModel.Scope) -> AnyShapeStyle {
        if scope == .graph {
            return AnyShapeStyle(LinearGradient(
                colors: graphColors.map { $0.opacity(0.24) },
                startPoint: .leading, endPoint: .trailing
            ))
        }
        return AnyShapeStyle(symbolColor(for: scope).opacity(0.2))
    }

    @Environment(\.shelvesAcross) private var across

    func body(content: Content) -> some View {
        content
            // Across a band there is no list to draw one glass behind: each
            // shelf is a tile, and the lit one's ground is its own.
            .modifier(ShelfTile(isOn: across, ground: isCurrent ? Self.ground(for: scope) : nil))
            // Yellow is the one colour that cannot carry a line drawing on a
            // pale ground; the star takes the deepened gold the words use.
            .labelStyle(SidebarLabelStyle(symbolColor: isCurrent ? (scope == .favorites ? textColor : symbolColor) : nil))
            // The row's colour is the symbol's: name, count and ground
            // agree, rather than an orange symbol on a blue wash.
            .tint(textColor)
            .foregroundStyle(isCurrent ? AnyShapeStyle(textColor) : AnyShapeStyle(.primary))
            .fontWeight(isCurrent ? .medium : .regular)
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(.rect)
            .onTapGesture {
                if isCurrent, let whenCurrent {
                    whenCurrent()
                    app.sidebarRowPressed()
                    app.compactColumn = .sidebar
                    dismissPanel()
                    return
                }
                // Animated, so the lit shape travels from the row you were on
                // to this one rather than blinking out and in somewhere else.
                withAnimation(Motion.surface) { model.scope = scope }
                // The page lets go of what a pinned pane put there, and with
                // no list pane open one comes in (`Workspace.swift`).
                app.sidebarRowPressed()
                // On the iPad the list is the split view's first column and
                // the shelves came from a panel, which has done its job —
                // but not before the glass has been seen arriving. A panel
                // that vanishes on the touch takes the answer with it.
                app.compactColumn = .sidebar
                dismissPanel()
            }
            #if os(macOS)
            // Dragged onto a pane, the row shows there — in the middle of
            // it, or as a new pane at either edge (`Workspace.swift`).
            .modifier(ShelfDragSource(scope: scope, model: model))
            #endif
            // The row says where it is when it is the one lit; the list
            // draws the glass there. Nothing of its own: a row's background
            // is clipped to the row, and a shape clipped to where it starts
            // cannot be seen going anywhere.
            .listRowBackground(place)
    }

    /// Puts the shelves panel away once the glass has arrived.
    private func dismissPanel() {
        guard app.showsScopePanel else { return }
        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(280))
            withAnimation(AppModel.paneMotion) { app.showsScopePanel = false }
        }
    }

    @ViewBuilder
    private var place: some View {
        if isCurrent {
            GeometryReader { proxy in
                Color.clear.preference(key: LitShelf.self, value: proxy.frame(in: .global))
            }
        } else {
            Color.clear
        }
    }
}

#if os(macOS)
/// A sidebar row as something to drag: the item it stands for, by its pane
/// key. A row that cannot be pinned — the search, the graph — drags nothing.
private struct ShelfDragSource: ViewModifier {
    let scope: LibraryModel.Scope
    let model: LibraryModel

    func body(content: Content) -> some View {
        if let key = scope.paneKey {
            content.onDrag {
                .shelf(key)
            } preview: {
                Label(ShelfTitle.of(scope, in: model), systemImage: ShelfTitle.symbol(of: scope))
                    .font(.system(size: 12.5, weight: .semibold))
                    .padding(.horizontal, 12)
                    .frame(height: 28)
                    .background(Capsule().fill(.regularMaterial))
            }
        } else {
            content
        }
    }

}
#endif

/// The shelf you are on, lit: one piece of glass carrying the row's own
/// colour. It slides from row to row rather than being repainted in each,
/// which is the move the buttons along the foot of Music make — and it
/// says the thing a wash cannot: you came from there, you are here now.
private struct LitGlass: View {
    let place: LitPlace
    let model: LibraryModel

    var body: some View {
        // Rows and list both measured against the window, so the difference
        // is where the glass goes; a named space put it half a panel away.
        GeometryReader { proxy in
            if let litShelf = place.frame {
                let origin = proxy.frame(in: .global).origin
                let shape = RoundedRectangle(cornerRadius: Corner.row, style: .continuous)
                shape
                    .fill(ScopeRow.ground(for: model.scope))
                    .liquidGlass(.control, in: shape)
                    // The list's width, not the row's: every row is the same
                    // width, and a width taken from whichever row answered
                    // first was animated as it travelled, so the glass swelled
                    // out over the page on its way down.
                    .frame(width: max(proxy.size.width - 12, 0), height: litShelf.height)
                    .offset(x: 6, y: litShelf.minY - origin.y)
            }
        }
        .clipped()
    }
}

/// Where the lit row is, for the glass alone (see `LibrarySidebar.lit`).
@Observable
final class LitPlace {
    var frame: CGRect?
}

/// Where the lit shelf is. Only the row that is lit answers; the first
/// answer wins, and none at all means it has been scrolled out of sight.
struct LitShelf: PreferenceKey {
    static let defaultValue: CGRect? = nil
    static func reduce(value: inout CGRect?, nextValue: () -> CGRect?) {
        value = value ?? nextValue()
    }
}

/// The graph's symbol: three nodes joined by dotted edges, each node in one
/// of the colours the graph draws its connections in when the row is the
/// one chosen, and plain otherwise.
private struct GraphSymbol: View {
    let colored: Bool

    var body: some View {
        Canvas { context, size in
            let radius: CGFloat = 3
            let points = [
                CGPoint(x: size.width * 0.5, y: radius + 0.5),
                CGPoint(x: radius + 0.5, y: size.height - radius - 0.5),
                CGPoint(x: size.width - radius - 0.5, y: size.height - radius - 0.5),
            ]
            // Edges run from rim to rim, not through the nodes, so the three
            // circles stay circles.
            var edges = Path()
            for index in 0..<3 {
                let from = points[index], to = points[(index + 1) % 3]
                let length = hypot(to.x - from.x, to.y - from.y)
                let unit = CGPoint(x: (to.x - from.x) / length, y: (to.y - from.y) / length)
                edges.move(to: CGPoint(x: from.x + unit.x * (radius + 1), y: from.y + unit.y * (radius + 1)))
                edges.addLine(to: CGPoint(x: to.x - unit.x * (radius + 1), y: to.y - unit.y * (radius + 1)))
            }
            context.stroke(edges, with: .color(colored ? .secondary : .primary.opacity(0.55)),
                           style: StrokeStyle(lineWidth: 1.1, lineCap: .round))
            // Filled in colour when chosen; outlined, like the other rows'
            // symbols, when not.
            for (index, point) in points.enumerated() {
                let dot = CGRect(x: point.x - radius, y: point.y - radius, width: radius * 2, height: radius * 2)
                if colored {
                    context.fill(Path(ellipseIn: dot), with: .color(ScopeRow.graphColors[index]))
                } else {
                    context.stroke(Path(ellipseIn: dot), with: .color(.primary), lineWidth: 1.2)
                }
            }
        }
        .frame(width: 17, height: 16)
        .accessibilityHidden(true)
    }
}

/// A folder's name, as a chip.
///
/// The shape the library's name had in the header that used to stand over
/// this list, and the shape a passage from a paper takes in a note, for the
/// same reason in all three places: it names where something came from.
/// There is more than one library now, so the name belongs on the row of the
/// library it names rather than once at the top.
private struct FolderName: View {
    let name: String
    @Environment(\.shelvesAcross) private var across

    private var shape: RoundedRectangle {
        RoundedRectangle(cornerRadius: Corner.control - 2.5, style: .continuous)
    }

    var body: some View {
        Text(name)
            .foregroundStyle(.tint)
            // A tile has the lines for a whole name; a row has one.
            .lineLimit(across ? 3 : 1)
            .truncationMode(across ? .tail : .middle)
            .padding(.horizontal, 5)
            .padding(.vertical, 1.5)
            .background {
                shape
                    .fill(Color.accentColor.opacity(0.12))
                    .overlay(shape.strokeBorder(Color.accentColor.opacity(0.22), lineWidth: 0.5))
            }
    }
}

/// A source-list label whose symbol can be given a colour of its own.
/// Whether the shelves stand across a band (`LibrarySidebar.shelvesAcross`).
private struct ShelvesAcrossKey: EnvironmentKey {
    static let defaultValue = false
}

extension EnvironmentValues {
    var shelvesAcross: Bool {
        get { self[ShelvesAcrossKey.self] }
        set { self[ShelvesAcrossKey.self] = newValue }
    }
}

/// A row's badge: the list's own, or — across a band — words at its end.
private struct RowBadge: ViewModifier {
    let text: Text?
    @Environment(\.shelvesAcross) private var across

    func body(content: Content) -> some View {
        if across {
            // A tile's count stands in its top corner, across from its
            // symbol; its name has the foot to itself.
            content
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                .overlay(alignment: .topTrailing) {
                    if let text { text.font(.system(size: 15, weight: .semibold, design: .rounded)).fixedSize() }
                }
        } else {
            content.badge(text)
        }
    }
}

/// The groups of shelves a band across a tall window chooses between: one
/// at a time, so what is shown fits without a scroll (2026-12-11: «그룹
/// 3개를 버튼식으로 선택할 수 있게 하고, 해당 버튼에 해당하는 항목들만»).
enum ShelfGroup: String, CaseIterable, Identifiable {
    case library, plans, slipBox, collections, tags, authors

    var id: String { rawValue }

    var title: String {
        switch self {
        case .library: L("라이브러리", "Library")
        case .plans: L("계획", "Plans")
        case .slipBox: L("슬립박스", "Slip-Box")
        case .collections: L("컬렉션", "Collections")
        case .tags: L("태그", "Tags")
        case .authors: L("저자", "Authors")
        }
    }

    var symbol: String {
        switch self {
        case .library: "books.vertical"
        case .plans: "calendar"
        case .slipBox: "tray.full"
        case .collections: "folder"
        case .tags: "tag"
        case .authors: "person.2"
        }
    }

    /// The group a shelf is in — so the group with the lit row is the one
    /// in front when the shelf changes from somewhere else.
    static func of(_ scope: LibraryModel.Scope) -> ShelfGroup {
        switch scope {
        case .plan, .thisWeek: .plans
        case .notes, .knowledge, .projects: .slipBox
        case .collection: .collections
        case .tag: .tags
        case .author: .authors
        default: .library
        }
    }
}

/// The tiles of a band: as many rows as the band's height holds without a
/// tile growing taller than a tile should, filled a column at a time, and
/// every tile as wide as an even share of the band — between a least width,
/// under which the tiles run on to the right instead, and a most, past
/// which a tile is a banner. A `ShelfFlow.Break` starts a new column, a
/// little further off: the gap that says «another kind of shelf».
struct ShelfFlow: Layout {
    /// The band's width, which a sideways scroll view does not pass down.
    var width: CGFloat
    var minTile: CGFloat = 150
    var maxTile: CGFloat = 340
    var gap: CGFloat = 6
    /// Between two groups: wide enough to be seen as a gap at a glance —
    /// sixteen points between tiles six apart was not («언뜻 보면 전혀
    /// 구분이 안돼»), and each group has its heading besides.
    var groupGap: CGFloat = 26
    static let tallest: CGFloat = 132
    /// The room a group's heading takes over its tiles.
    static let captionHeight: CGFloat = 20
    /// Before a tile that is a step down from the one before it: room for
    /// the arrow between them.
    static let stepGap: CGFloat = 16

    /// Between a tray's outline and the tiles it holds.
    static let trayPad: CGFloat = 6

    struct Break: LayoutValueKey { static let defaultValue = false }
    struct Step: LayoutValueKey { static let defaultValue = false }
    struct Tray: LayoutValueKey { static let defaultValue = false }

    private enum Cell {
        case none
        case heading(column: Int, extra: CGFloat)
        case tile(column: Int, row: Int, extra: CGFloat)
        /// An outline round the columns from `first` to `last`.
        case tray(first: Int, last: Int, extra: CGFloat)
    }

    private func frames(_ subviews: Subviews, height: CGFloat) -> (frames: [CGRect], width: CGFloat) {
        let captioned = subviews.contains { $0[Break.self] && !$0[Tray.self] && $0.sizeThatFits(.unspecified).height > 0 }
        let trayed = subviews.contains { $0[Tray.self] }
        let pad = trayed ? Self.trayPad : 0
        let top = (captioned ? Self.captionHeight : 0) + pad
        let room = max(height - top - pad, 0)
        let rows = max(1, Int(((room + gap) / (Self.tallest + gap)).rounded(.up)))
        let tileHeight = max((room - CGFloat(rows - 1) * gap) / CGFloat(rows), 0)
        // Where each thing stands: its column, its row, and the room given
        // to wider gaps on its left — groups, steps, a tray's edges.
        var cells: [Cell] = []
        var column = 0, filled = 0, placed = false
        var extra: CGFloat = 0
        var heading: Int?
        var tray: (index: Int, first: Int, extra: CGFloat)?
        func closeTray() {
            guard let open = tray else { return }
            cells[open.index] = .tray(first: open.first, last: max(column - 1, open.first), extra: open.extra)
            extra += Self.trayPad
            tray = nil
        }
        for subview in subviews {
            if subview[Break.self] {
                if filled > 0 { column += 1; filled = 0 }
                closeTray()
                if placed { extra += groupGap - gap; placed = false }
                if subview[Tray.self] {
                    tray = (cells.count, column, extra)
                    extra += Self.trayPad
                } else {
                    heading = cells.count
                }
                cells.append(.none)
                continue
            }
            if filled == rows { column += 1; filled = 0 }
            // A step stands in a column of its own, after its arrow.
            if subview[Step.self] {
                if filled > 0 { column += 1; filled = 0 }
                extra += Self.stepGap - gap
            }
            if let index = heading {
                cells[index] = .heading(column: column, extra: extra)
                heading = nil
            }
            cells.append(.tile(column: column, row: filled, extra: extra))
            filled += 1
            placed = true
        }
        if filled > 0 { column += 1 }
        closeTray()
        let columns = CGFloat(column)
        guard columns > 0 else { return (cells.map { _ in .zero }, 0) }
        let spare = width - (columns - 1) * gap - extra
        let tileWidth = min(max((spare / columns).rounded(.down), minTile), maxTile)
        func x(_ column: Int, _ extra: CGFloat) -> CGFloat { CGFloat(column) * (tileWidth + gap) + extra }
        let frames = zip(subviews, cells).map { subview, cell -> CGRect in
            switch cell {
            case .none:
                return .zero
            case let .heading(column, extra):
                let size = subview.sizeThatFits(.unspecified)
                return CGRect(x: x(column, extra) + 3, y: 0, width: size.width, height: min(size.height, Self.captionHeight))
            case let .tile(column, row, extra):
                return CGRect(x: x(column, extra), y: top + CGFloat(row) * (tileHeight + gap), width: tileWidth, height: tileHeight)
            case let .tray(first, last, extra):
                // Its tiles stand `trayPad` further in than `extra`.
                let minX = x(first, extra)
                let maxX = x(last, extra + Self.trayPad) + tileWidth + Self.trayPad
                // Steps inside widen it: the last tile's own `extra` says by how much.
                let reach = cells.reduce(maxX) { reach, other in
                    if case let .tile(column, _, tileExtra) = other, column >= first, column <= last {
                        return max(reach, x(column, tileExtra) + tileWidth + Self.trayPad)
                    }
                    return reach
                }
                return CGRect(x: minX, y: top - Self.trayPad, width: reach - minX, height: room + Self.trayPad * 2)
            }
        }
        return (frames, columns * tileWidth + (columns - 1) * gap + extra)
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let height = proposal.height ?? Self.tallest
        return CGSize(width: frames(subviews, height: height).width, height: height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let placed = frames(subviews, height: bounds.height).frames
        for (subview, frame) in zip(subviews, placed) {
            subview.place(at: CGPoint(x: bounds.minX + frame.minX, y: bounds.minY + frame.minY), anchor: .topLeading,
                          proposal: ProposedViewSize(width: frame.width, height: frame.height))
        }
    }
}

private struct SidebarLabelStyle: LabelStyle {
    let symbolColor: Color?

    func makeBody(configuration: Configuration) -> some View {
        SidebarLabel(icon: configuration.icon, title: configuration.title, symbolColor: symbolColor)
    }
}

/// A shelf's label: symbol then name along a row — or, on a tile across a
/// band, the symbol at the top and the name at the foot.
private struct SidebarLabel<Icon: View, Title: View>: View {
    let icon: Icon
    let title: Title
    let symbolColor: Color?
    @Environment(\.shelvesAcross) private var across

    var body: some View {
        if across {
            VStack(alignment: .leading, spacing: 4) {
                icon
                    .font(.system(size: 15, weight: .medium))
                    .foregroundStyle(symbolColor.map(AnyShapeStyle.init) ?? AnyShapeStyle(.secondary))
                    .frame(height: 20, alignment: .center)
                Spacer(minLength: 2)
                title
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        } else {
            HStack(spacing: 7) {
                icon
                    .foregroundStyle(symbolColor.map(AnyShapeStyle.init) ?? AnyShapeStyle(.primary))
                    .frame(width: 20, alignment: .center)
                title
            }
        }
    }
}

/// A shelf as a tile of a band: a soft block, the lit one in its own wash.
/// Its corner is the band's, measured in (`Band.tileRadius`).
private struct ShelfTile: ViewModifier {
    let isOn: Bool
    let ground: AnyShapeStyle?
    @State private var hovering = false

    func body(content: Content) -> some View {
        if isOn {
            content
                .padding(.horizontal, 11)
                .padding(.vertical, 10)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                .background(
                    RoundedRectangle(cornerRadius: Band.tileRadius, style: .continuous)
                        .fill(ground ?? AnyShapeStyle(Color.primary.opacity(hovering ? 0.075 : 0.045)))
                )
                .onHover { hovering = $0 }
                .animation(Motion.tap, value: hovering)
        } else {
            content
        }
    }
}

/// The row that makes a new one of what its section holds; across a band,
/// a paler tile at the end of the tiles.
private struct ShelfAddRow: View {
    let title: String
    let action: () -> Void
    @Environment(\.shelvesAcross) private var across
    @State private var hovering = false

    var body: some View {
        Button(action: action) {
            if across {
                Label(title, systemImage: "plus")
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 11)
                    .padding(.vertical, 10)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                    .background(
                        RoundedRectangle(cornerRadius: Band.tileRadius, style: .continuous)
                            .fill(Color.primary.opacity(hovering ? 0.06 : 0.022))
                    )
                    .contentShape(.rect)
                    .onHover { hovering = $0 }
                    .animation(Motion.tap, value: hovering)
            } else {
                Label(title, systemImage: "plus.circle")
                    .foregroundStyle(.secondary)
                    .contentShape(.rect)
            }
        }
        .buttonStyle(.plain)
    }
}

/// How far along a plan is, as a line across its tile.
private struct PlanBar: View {
    let fraction: Double

    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .leading) {
                Capsule().fill(Color.primary.opacity(0.09))
                Capsule().fill(Color.green.opacity(0.85))
                    .frame(width: max(proxy.size.width * min(max(fraction, 0), 1), fraction > 0 ? 4 : 0))
            }
        }
        .frame(height: 4)
        .frame(maxWidth: 220)
        .accessibilityHidden(true)
    }
}

/// A row set in under the one it belongs to — in a list. Tiles stand side
/// by side, and one pushed in from its own edge is only a crooked tile.
private struct ShelfIndent: ViewModifier {
    let amount: CGFloat
    @Environment(\.shelvesAcross) private var across

    func body(content: Content) -> some View {
        content.padding(.leading, across ? 0 : amount)
    }
}

private extension View {
    func shelfIndent(_ amount: CGFloat) -> some View {
        modifier(ShelfIndent(amount: amount))
    }

    func scopeRow(
        _ scope: LibraryModel.Scope,
        in model: LibraryModel,
        whenCurrent: (() -> Void)? = nil
    ) -> some View {
        modifier(ScopeRow(scope: scope, model: model, whenCurrent: whenCurrent))
    }

    /// A count beside a source-list row, shown even when it is zero.
    ///
    /// `.badge(0)` draws nothing at all, so a row would lose its number exactly
    /// when the number is worth knowing — an empty collection reads as broken
    /// rather than empty.
    /// Nil takes the badge off the row, for a row that has something else to
    /// show in that corner.
    func count(_ value: Int?, current: Bool = false) -> some View {
        // On the row you are on, the same accent as the words: a pale number
        // beside a blue name looked like it belonged to a different row.
        rowBadge(
            value.map {
                Text($0, format: .number)
                    .monospacedDigit()
                    .foregroundStyle(current ? AnyShapeStyle(.tint) : AnyShapeStyle(.secondary))
            }
        )
    }

    /// A badge in a list; across a band, where there is no list to draw
    /// badges, the same words at the row's end.
    func rowBadge(_ text: Text?) -> some View {
        modifier(RowBadge(text: text))
    }
}

extension Color {
    /// This colour moved part of the way toward another.
    ///
    /// `mix(with:by:)` arrived with macOS 15; before it, AppKit's blend does
    /// the same sum in the same space, near enough for a wash behind words.
    func mixed(with other: Color, by fraction: Double) -> Color {
        if #available(macOS 15, iOS 18, *) {
            return mix(with: other, by: fraction)
        }
        #if os(macOS)
        let base = NSColor(self)
        return Color(nsColor: base.blended(withFraction: fraction, of: NSColor(other)) ?? base)
        #else
        return self
        #endif
    }
}

/// Where a band's tiles start another group (`ShelfFlow`), and the small
/// heading that group stands under. Nothing at all in a list, which has its
/// sections for this.
private struct ShelfBreak: View {
    let title: String?
    /// Whether the group it opens is held in a dashed outline.
    var tray = false
    @Environment(\.shelvesAcross) private var across

    init(_ title: String? = nil, tray: Bool = false) {
        self.title = title
        self.tray = tray
    }

    var body: some View {
        if across {
            Group {
                if tray {
                    RoundedRectangle(cornerRadius: Band.tileRadius + ShelfFlow.trayPad, style: .continuous)
                        .strokeBorder(Color.primary.opacity(0.22), style: StrokeStyle(lineWidth: 1, dash: [4, 4]))
                        .allowsHitTesting(false)
                        .layoutValue(key: ShelfFlow.Tray.self, value: true)
                } else if let title {
                    BandCaption(title).fixedSize()
                } else {
                    Color.clear.frame(width: 0, height: 0)
                }
            }
            .layoutValue(key: ShelfFlow.Break.self, value: true)
        }
    }
}

/// A step of the way down to the open folder: across a band, an arrow in
/// the gap before its tile, so the run reads «library › term › week».
private struct TrailStep: ViewModifier {
    @Environment(\.shelvesAcross) private var across

    func body(content: Content) -> some View {
        if across {
            content.overlay(alignment: .leading) {
                Image(systemName: "chevron.right")
                    .font(.system(size: 9, weight: .bold))
                    .foregroundStyle(.tertiary)
                    .frame(width: ShelfFlow.stepGap)
                    .offset(x: -ShelfFlow.stepGap)
                    .accessibilityHidden(true)
            }
            .layoutValue(key: ShelfFlow.Step.self, value: true)
        } else {
            content
        }
    }
}
