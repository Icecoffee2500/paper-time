import Foundation

/// What this version of the app can do, written down once.
///
/// Two audiences out of one list. `highlights` is what a reader is shown on
/// the first run of a new version — the few things worth interrupting someone
/// for. `groups` is the whole catalogue, which is what they go back to when
/// they are looking for something and cannot remember what it was called.
///
/// Keeping both here means the release notes cannot drift away from the
/// feature list, which is the usual fate of two documents describing one app.
/// Shortcuts are named rather than spelled: every key in this app can be
/// changed, so the page reads the reader's own and not the one that shipped.
enum ReleaseNotes {
    static var version: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "0.1.0"
    }

    /// A string in both languages, in the order this app cares about them.
    ///
    /// Korean first because that is who is reading it. The rest of the app's
    /// interface is still English — this page is the one place a reader is
    /// being *told* something rather than shown a control, and a paragraph is
    /// where reading in a second language actually costs you something.
    ///
    /// Carried here rather than in a string catalogue on purpose: it is one
    /// file of prose, the two versions have to be edited together to stay
    /// true, and a catalogue would put them in two places. When the rest of
    /// the interface is translated this should move there with it.
    struct Text2 {
        let ko: String
        let en: String

        init(_ ko: String, _ en: String) {
            self.ko = ko
            self.en = en
        }

        var value: String { Language.prefersKorean ? ko : en }

        /// Kept as a name of its own because the demos read it, but the
        /// answer now comes from `Language`, which Settings can override.
        static var prefersKorean: Bool { Language.prefersKorean }
    }

    static func string(_ ko: String, _ en: String) -> String { Text2(ko, en).value }

    /// Shown on the first run of a version and in About, one at a time,
    /// grouped by where you are when you want it: copying, marking, reading,
    /// notes, the library. Sixteen, not everything — the whole catalogue is
    /// `groups`.
    static let highlights: [Highlight] = [
        Highlight(
            symbol: "function",
            title: Text2("Ultracopy — 수식은 LaTeX으로, 글은 글로", "Ultracopy — the words as words, the mathematics as LaTeX"),
            detail: Text2(
                "PDF에서 수식이 든 문단을 ⌘C로 복사하면 수식이 글자 부스러기로 깨져 나온다. Ultracopy(⇧⌘C)는 같은 선택에서 글은 그대로, 수식은 그대로 쓸 수 있는 LaTeX으로 돌려준다. 아래에서 둘을 직접 눌러 비교해 보라.",
                "⌘C on a passage with an equation in it gives you the formula as a spill of characters. Ultracopy (⇧⌘C) gives the same selection back with the words as words and the mathematics as LaTeX you can paste as it is. Press both below and compare."
            ),
            action: .ultracopy,
            demo: .ultracopy,
            area: .copying
        ),
        Highlight(
            symbol: "highlighter",
            title: Text2("표시는 PDF 안에 남고, 여기서는 더 예쁘다", "Your marks go into the PDF — and look better here"),
            detail: Text2(
                "형광펜과 밑줄이 옆에 붙은 데이터베이스가 아니라 파일 자체에 기록된다. 미리보기든 아이패드든 십 년 뒤든 표시는 그대로다. 그리고 이 앱 안에서는 형광펜의 끝이 둥글고 글자가 살 만큼 연하며, 밑줄은 눈에 띄게 짙고, 마우스를 올리면 밝아진다. 수식이 든 줄에서 다른 앱은 상자가 줄 높이만큼 자라지만, 여기서는 글자의 잉크를 재서 사람이 그은 것처럼 딱 맞게 덮는다 — 파일은 그대로 두고 그리는 법만 바꾼 것이라 다른 앱에서는 볼 수 없는 생김새다. 노트의 인용구도 같은 모양이다. 아래에서 둘을 나란히 보라.",
                "Highlights and underlines are written into the file itself, not into a database beside it — Preview, an iPad, ten years from now, the marks are there. And in here a highlight has rounded ends and stays pale enough to read through, an underline is dark enough to see, and either brightens under the pointer. On a line carrying a formula, other apps grow the box to the height of the line; here the ink of the letters is measured and the band fits them the way a hand-drawn stroke does. The file is untouched; only the drawing is ours, which is why no other PDF app looks like this. A quotation in a note wears the same shape. Compare the two side by side below."
            ),
            demo: .annotations,
            area: .marking
        ),
        Highlight(
            symbol: "pencil.and.outline",
            title: Text2("맥에서도 자유롭게 그린다 — 도형·화살표·카드·펜", "Draw freely on the Mac: shapes, arrows, cards, pen"),
            detail: Text2(
                "PDF 앱의 필기는 딱딱하다 — 네모 하나, 메모 아이콘 하나. 여기서는 펜을 들면(⇧⌘D) 쪽 위에 Figma의 도구 줄이 뜬다: 선택 V, 프레임 F, 도형(네모 R·동그라미 O·선 L·화살표 A), 펜(P·형광펜 H·지우개 E), 글 T — 한 글자로 바꾼다. 화살표는 가운데 손잡이를 끌면 XMind처럼 구부러지고, 상자를 두 번 누르면 그 안에 글을 쓰고, 글은 종이 위에 바로 쓴다. 프레임 안에 넣고(F), 묶고(⌘G), 줄이나 열로 정렬한다(⇧A). 오른쪽 인스펙터에 위치·크기·간격·투명도·모서리·채움·외곽선·글자 크기가 숫자로 있다. 형광펜은 아이패드처럼 글자에 맞춰지고, 지우개는 선·도형·하이라이트를 함께 지운다. 모두 ⌘Z. 그리고 전부 PDF 안에 표준 주석으로도 기록되어 아이패드·아이폰·Preview에서 같은 자리에 보인다. 아래 카드를 끌어 보라 — 화살표가 따라온다.",
                "Drawing in a PDF app is stiff: one box, one note icon. Here, take the pencil out (⇧⌘D) and Figma's tool rack floats over the page: Select V, Frame F, the shapes (rectangle R, ellipse O, line L, arrow A), the pen (P, highlighter H, eraser E), Text T — one letter each. An arrow bends when its middle handle is pulled, the way XMind's do; double-click a box to write inside it; text is typed straight onto the page. Put things in a frame (F), group them (⌘G), line them up in a row or a column (⇧A). The inspector on the right has position, size, gap, opacity, corners, fill, stroke and text size as numbers. The highlighter fits itself to the words as on the iPad; the eraser takes strokes, shapes and highlights together. All of it undoes with ⌘Z. And all of it is written into the PDF as standard annotations too, so the iPad, the iPhone and Preview show it in the same place. Drag the card below — the arrow follows."
            ),
            action: .draw,
            demo: .sketch,
            area: .marking
        ),
        Highlight(
            symbol: "book",
            title: Text2("책처럼 펼쳐서 읽는다", "Read it like a book"),
            detail: Text2(
                "⌘3이면 1·2쪽이 마주 보며 창을 가득 채운다. ←→나 스페이스로 장을 넘기고, 트랙패드로 넘겨도 된다. 아래에는 지금 몇 쪽인지와 얼마나 읽었는지가 있고, ⇧⌘L이면 두 쪽 사이 여백에 이 논문의 목차가 떠서 절로 바로 간다. ⌘1은 연속 스크롤, ⌘2는 한 장씩 — 배치를 바꿔도 보던 쪽은 그대로다.",
                "⌘3 and pages 1 and 2 face each other across the window. ← → or the space bar turn the page, and so does a swipe. Underneath, which pages these are and how far in you are; ⇧⌘L drops the paper's own table of contents into the gutter between the pages, and a section is one click away. ⌘1 scrolls, ⌘2 shows one page — and changing layout keeps the page you were on."
            ),
            action: .layoutBook,
            demo: .book,
            area: .reading
        ),
        Highlight(
            symbol: "book.pages",
            title: Text2("책에서 절 사이를 오간다", "A book you move through by section"),
            detail: Text2(
                "두 쪽이 마주 보고, ←→와 스페이스와 트랙패드로 장을 넘긴다. 다른 앱은 PDF의 쪽을 그대로 나란히 놓아서 논문마다 여백이 달라지고 펼침면이 한쪽으로 몰리지만, 여기서는 쪽을 글에 맞춰 잘라 — 스캔한 교과서까지 — 좌우 여백이 같고 두 쪽 사이는 늘 같은 폭이며, 여백에 세로로 찍힌 arXiv 도장은 지워진다. 아래에는 지금 몇 쪽인지와 얼마나 읽었는지. ⇧⌘L이면 이 논문의 목차가 두 쪽 사이 여백에 떠서 — 글자는 가리지 않고 — 절을 누르는 대로 그리로 간다. 목차는 Esc나 다른 곳을 누르기 전까지 남는다. 아래에서 '다른 PDF 앱'을 눌러 비교해 보라.",
                "Two pages face each other; ← →, the space bar and a swipe turn them. Other apps set the PDF's pages side by side as they are, so the margins change from paper to paper and the spread sits off to one side; here each page is cropped to its text — a scanned textbook included — so the margins match on both sides, the gutter is always the same width, and the arXiv stamp running up the margin is painted out. Underneath, which pages these are and how far in you are. ⇧⌘L floats this paper's table of contents into the gutter between the pages, covering no words, and each section is one click; it stays until Escape or a click elsewhere. Press \"Other PDF apps\" below and compare."
            ),
            action: .floatingList,
            demo: .bookReading,
            area: .reading
        ),
        Highlight(
            symbol: "rectangle.center.inset.filled",
            title: Text2("논문만 남긴다", "Only the paper"),
            detail: Text2(
                "⇧⌘F 한 번에 사이드바·목록·인스펙터가 비켜서고 논문만 남는다. 열려 있던 것은 기억해 두고, 나올 때 그대로 돌려준다. 그 안에서도 ⇧⌘L로 목차를 불러 절을 옮겨 다닐 수 있다.",
                "One ⇧⌘F and the sidebar, the list and the inspector step aside, leaving the paper. What was open is remembered and given back on the way out. ⇧⌘L still brings the table of contents, so you can move between sections without leaving."
            ),
            action: .focus,
            demo: .focus,
            area: .reading
        ),
        Highlight(
            symbol: "sidebar.left",
            title: Text2("창은 내가 접는 대로 있는다", "The window folds to what you are doing"),
            detail: Text2(
                "사이드바·목록·논문·인스펙터가 각자 자기 키로 숨는다. 남은 것이 빈자리를 나눠 갖는 대신, 숨은 것 뒤에 있던 것이 드러난다. 패널 사이의 틈을 끌면 크기가 바뀐다.",
                "The sidebar, the list, the paper and the inspector each hide on their own key — revealing what was behind rather than stretching to fill the gap. Drag the space between two of them to resize."
            ),
            action: .sidebar,
            demo: .panes,
            area: .reading
        ),
        Highlight(
            symbol: "quote.opening",
            title: Text2("인용한 구절은 주소를 갖는다", "A passage keeps its address"),
            detail: Text2(
                "선택한 글을 노트로 보내면 인용구로 앉는다. 누르면 그 글이 있던 페이지의 정확한 자리로 돌아간다.",
                "Send the selected text to a note and it arrives as a quotation you can click to go back to the exact place on the page it came from."
            ),
            action: .linkToNote,
            demo: .passageLink,
            area: .notes
        ),
        Highlight(
            symbol: "text.quote",
            title: Text2("쪽에서 노트로 돌아가요", "From the page back to your note"),
            detail: Text2(
                "⌘L로 노트에 넣은 구절을 쪽 위에서도 연한 강조색으로 칠해요. 줄 가운데서 시작한 인용은 그 낱말부터 칠해요. 칠한 곳을 누르면 오른쪽 노트 칸이 그 노트를 열고, 인용으로 가서 잠깐 반짝여요. 노트의 쪽수를 누르면 쪽으로 가고, 쪽의 칠한 구절을 누르면 노트로 와요. 아래에서 눌러 보세요.",
                "A passage you quote with ⌘L stays tinted on the page, in a pale shade of your accent colour, from the very word it starts with. Click it and the note opens at that quotation, which glows for a moment. The page number in the note takes you to the page, and the tinted passage brings you back. Try it below."
            ),
            demo: .quoteLink,
            area: .notes
        ),
        Highlight(
            symbol: "tray.full",
            title: Text2("PDF 더미가 아니라 슬립박스", "A slip-box, not a pile of PDFs"),
            detail: Text2(
                "노트는 그것을 쓰게 만든 논문 아래가 아니라 한곳에 모여 산다. [[…]]로 서로 잇고, 이 앱 없이도 읽히는 평범한 Markdown 파일이다.",
                "Notes live together rather than under the paper that caused them, link to each other with [[…]], and are plain Markdown files you can read without this app."
            ),
            action: .newNote,
            demo: .slipBox,
            area: .notes
        ),
        Highlight(
            symbol: "textformat.superscript",
            title: Text2("수식은 짧게 쳐도 돼요 — LaTeX 단축 입력", "Math in shorthand: LaTeX Shortcuts"),
            detail: Text2(
                "노트에 수식을 적다 보면 \\frac{}{}를 치는 사이에 생각을 놓쳐요. 이제 //를 치면 분수가, x1을 치면 x_{1}이, sr을 치면 제곱이 되고, Tab을 누르면 다음 칸으로 가요. Obsidian의 Latex Suite를 그대로 따라서, 쓰던 손이 그대로 통해요. 아래에서 눌러 보세요.",
                "A thought gets lost somewhere inside \\frac{}{}. Now // is a fraction, x1 is x_{1}, sr is a square, and Tab moves on to the next field. These are Latex Suite's own snippets, and they behave as they do in Obsidian. Try it below."
            ),
            demo: .latexShortcuts,
            area: .notes
        ),
        Highlight(
            symbol: "folder",
            title: Text2("라이브러리가 열려요", "The libraries open"),
            detail: Text2(
                "폴더를 여럿 열 수 있게 되자 사이드바가 길어지기만 했어요 — 한 학기를 폴더로 나눠 두면 논문보다 폴더가 먼저 스무 개가 되니까요. 이제 라이브러리를 누르면 나머지는 물러나고 그 안의 폴더들이 들여쓰여 서요. 폴더를 누르면 또 그 안이 열리고, 목록에는 그 아래의 논문이 전부 나와요. 나가는 길은 지금 눌린 그 줄이에요. 아래에서 눌러 보세요.",
                "Opening several folders only made the sidebar longer — somebody filing a term has twenty folders before they have twenty papers. Press a library now and the others step aside while its own folders appear, indented. Press one of those and it opens in turn, with every paper beneath it in the list. The way back out is the row you are on. Press below and see."
            ),
            demo: .folderTree,
            area: .library
        ),
        Highlight(
            symbol: "magnifyingglass",
            title: Text2("한 칸에서 전부 찾는다", "One field finds all of it"),
            detail: Text2(
                "⌘K — 또는 논문 목록을 위로 끝까지 당기면 — 한 칸이 뜬다. 치면 논문·노트·지도·초안·저자·컬렉션·태그·명령을 찾고, 같은 제목이면 최근에 연 것이 먼저다. 치지 않으면 빈칸이 아니라 제안이다: '이어 읽기'(어디까지 읽었고 몇 쪽 남았는지 — 끝이 가까울수록 끌리는 법), '읽었으니'(방금 읽은 논문과 드문 낱말을 나누는 아직 안 읽은 논문, 나누는 낱말과 함께 — 아는 것을 새 쪽에서 보게 하는 호기심의 틈), '다시 보기'(몇 주 전 읽고 노트를 남긴 논문 — 잊히기 직전이 다시 볼 때다), '이번 주 새로'. 논문 안의 글자를 찾는 것은 ⌘F 쪽이다.",
                "⌘K — or pull the paper list down past its top — and one field appears. Type, and it finds papers, notes, maps, drafts, authors, collections, tags and commands, the recently opened first among equals. Type nothing, and it offers rather than waits: Continue (how far you got and how few pages are left — the last stretch pulls hardest), Because you read (unread papers that share their rarer words with the one you just read, the words named — a known thing seen from a new side), Revisit (read weeks ago, with your notes — just before it fades is the time), New this week. ⌘F is the other one: the words inside the open paper."
            ),
            action: .searchEverything,
            demo: .search,
            area: .library
        ),
        Highlight(
            symbol: "sparkle.magnifyingglass",
            title: Text2("낱말이 아니라 뜻으로 찾아요", "Search by meaning, not by the word"),
            detail: Text2(
                "«모델이 왜 잊는지»라고 치면, 그 낱말이 하나도 없는 구절도 나와요 — «첫 과제의 정확도가 두 번째 과제를 배우자 급히 떨어진다» 같은 문장이요. 찾기(⌘K)의 정확히 맞는 결과 아래에 «뜻이 비슷한 구절»로 서요. 작은 모델이 이 맥에서만 돌고, 논문은 밖으로 나가지 않아요. 아래에서 질문을 바꿔 보세요.",
                "Type “why do models forget” and the passages that answer it come up even when none of those words is in them — “accuracy on the first task drops sharply once the second is trained.” They stand under the exact matches in Search Everything (⌘K), as Similar in Meaning. A small model runs on this Mac, and the papers never leave it. Try another question below."
            ),
            demo: .meaning,
            area: .library
        ),
        Highlight(
            symbol: "macwindow.on.rectangle",
            title: Text2("라이브러리가 어느 데스크톱에서나 열린다", "One library, on every desktop"),
            detail: Text2(
                "표시는 PDF 파일 안에 쓰이고 라이브러리는 그냥 폴더다. 그래서 같은 폴더를 맥에서도, 윈도우에서도, 리눅스에서도 연다 — 하이라이트도 손글씨도 굽은 화살표도 그대로. 계정도 서버도 내보내기도 없고, 클라우드 폴더든 USB든 파일이 닿는 곳이면 된다. 아래에서 표시 하나가 셋에 닿는 것을 눌러 보라.",
                "The marks are written into the PDF and the library is only a folder, so the same folder opens on a Mac, on Windows and on Linux — the highlights, the handwriting, the bent arrows, all of it. No account, no server, nothing exported: a cloud folder or a memory stick will do. Press below and watch one mark reach all three."
            ),
            demo: .crossPlatform,
            area: .library
        ),
        Highlight(
            symbol: "bubble.and.pencil",
            title: Text2("이제 같이 만들어요", "Now we build it together"),
            detail: Text2(
                "무언가 이상하거나 아쉬우면 ⌥⌘/ 를 눌러주세요. 방금 그 화면이 이미 찍힌 채로 창이 열리니까 어디서 그랬는지 설명하지 않아도 돼요. 논문에 쓰던 그 화살표와 네모로 바로 표시하면 되고, 보이면 안 되는 곳은 가리개로 덮으면 돼요. 보내주신 건 배포 페이지의 목록에 올라가고, 고쳐지면 체크가 붙어요 — 적어주신 이름과 함께요.",
                "When something is wrong, or missing, press ⌥⌘/. The sheet opens with the screenshot already taken, so you never have to explain where you were. Mark it up with the same arrow and box you use on papers, and cover anything private. What you send lands on the list on the download page and gets a check when it is fixed — with the name you chose beside it."
            ),
            demo: .feedback,
            area: .library
        ),
    ]

    /// What changed, version by version.
    ///
    /// The title is the keyword — what the thing is called, so the line can be
    /// scanned — and the sentence under it is what it does, kept folded away
    /// until asked for. A changelog is read by someone looking for whether the
    /// thing they care about moved; making them read a paragraph to find out
    /// is what makes changelogs go unread.
    static let releases: [Release] = [
        Release(
            version: "1.1.3",
            date: Text2("2026년 12월", "December 2026"),
            note: Text2(
                "모니터를 세우면 창도 세로로 서요. 라이브러리, 목록, 논문, 정보가 위에서 아래로 쌓이고, 칸마다 넓어진 폭을 써서 한눈에 보여요.",
                "Turn your display upright and the window turns with it. The library, the list, the paper and the inspector stack top to bottom, and each uses the full width so you see it at a glance."
            ),
            added: [
                Entry(
                    Text2("세로로 선 창", "A window that stands tall"),
                    Text2(
                        "창이 넓이보다 높으면 칸이 위에서 아래로 쌓여요 — 라이브러리, 논문 목록, 논문, 정보 순서이고, 논문이 언제나 가장 길어요. 칸 사이를 끌면 높이가 바뀌고, 창을 다시 눕히면 원래 배치로 돌아가요.",
                        "When the window is taller than it is wide, the panes stack: the library, the list, the paper and the inspector, with the paper always the tallest. Drag between them to change their heights. Turn the window back and the side-by-side layout returns."
                    )
                ),
                Entry(
                    Text2("세로 창의 라이브러리와 정보", "The library and inspector, across"),
                    Text2(
                        "세로 창에서는 라이브러리의 선반이 넓은 타일로 서요 — 탭으로 라이브러리·계획·슬립박스·컬렉션·태그를 고르고, 타일마다 이름과 수가 보여요. 정보는 Info·Marks·Notes·Tools 탭이 띠 머리로 내려오고, 개요·서지 정보·읽기·파일을 왼쪽에서 골라 이름과 값의 줄로 읽어요. 정보는 처음에 닫혀 있고 단축키로 열려요.",
                        "In a tall window the library’s shelves are wide tiles: choose Library, Plans, Slip-Box, Collections or Tags in the tabs, and each tile shows its name and count. The inspector’s Info, Marks, Notes and Tools tabs move down into its band, and you choose Overview, Details, Reading or File at the left and read each as rows of names and values. The inspector starts closed and opens on its key."
                    )
                ),
                Entry(
                    Text2("정보에서 태그 만들기", "Make a tag in the inspector"),
                    Text2(
                        "정보의 태그 줄 끝에 «새 태그»가 있어요. 이름과 색을 고르면 태그가 생기고 보고 있는 논문에 바로 달려요.",
                        "The inspector’s tags end with New Tag. Name it, pick a color, and the tag is made and put on the paper you are looking at."
                    )
                ),
                Entry(
                    Text2("논문 위아래로", "Papers above and below"),
                    Text2(
                        "논문 둘을 나란히 열면 세로 창에서는 위아래로 서요. 논문을 쪽의 위나 아래 가장자리에 놓아도 위아래로 열리고, «나란히 열기» 메뉴에도 «위에»·«아래에»가 있어요.",
                        "Two papers side by side stand one above the other in a tall window. Drop a paper on the top or bottom edge of the page to open it above or below, or choose Top Half or Bottom Half from Open Side by Side."
                    )
                ),
                Entry(
                    Text2("계획 표의 열 너비", "Column widths in plans"),
                    Text2(
                        "표 머리의 열 사이를 끌면 그 열의 너비가 바뀌어요. 두 번 누르면 처음 너비로 돌아가고, 오른쪽 클릭 메뉴에서 한 번에 되돌려요.",
                        "Drag between two columns in a table’s header to resize the column. Double-click to restore its width, or reset them all from the header’s menu."
                    )
                ),
            ],
            fixed: [
                Entry(
                    Text2("띄운 정보 창", "The floating inspector"),
                    Text2(
                        "다크 모드에서 띄운 정보 창의 유리가 어두워져서 글자가 또렷해요. 세로 창에서는 띄운 창도 가로로 길게 떠요.",
                        "In Dark Mode the floating inspector’s glass is darker, so its words are clear. In a tall window it floats wide, like the band it came from."
                    )
                ),
                Entry(
                    Text2("세로 창의 «+»", "«+» in a tall window"),
                    Text2(
                        "칸을 더하는 «+»가 세로 창에서는 맨 아래 한 줄로 서요.",
                        "In a tall window, the «+» that adds a pane is a row of its own under the panes."
                    )
                ),
            ]
        ),
        Release(
            version: "1.1.2",
            date: Text2("2026년 11월", "November 2026"),
            note: Text2(
                "필기의 글자 색을 외곽선과 따로 골라요. 외곽선을 없애도 글자 색은 남아요.",
                "Choose the color of a drawing’s words apart from its stroke. Take the stroke away and the words keep their color."
            ),
            added: [],
            fixed: [
                Entry(
                    Text2("글 카드의 글자 색", "A card’s text color"),
                    Text2(
                        "글자 색이 외곽선 색 하나에 묶여 있어서 글자만 칠할 수 없었고, 외곽선을 없애면 색을 고를 칸도 사라졌어요. 이제 Tools의 «글»에 글자 색이 따로 있고, 외곽선 색을 바꿔도 글자는 그대로예요.",
                        "The words took the stroke’s color, so they couldn’t be colored on their own — and with the stroke removed there was no color to choose. Text color now has its own row under Text in Tools, and changing the stroke leaves the words alone."
                    )
                ),
                Entry(
                    Text2("치는 중인 카드", "A card while you type"),
                    Text2(
                        "글을 치는 동안 고른 색이 다 친 뒤에야 보이던 것을 고쳤어요.",
                        "A color chosen while typing in a card showed only after the typing ended."
                    )
                ),
            ]
        ),
        Release(
            version: "1.1.1",
            date: Text2("2026년 11월", "November 2026"),
            note: Text2(
                "노트에 서식이 생겼어요. 글꼴과 크기, 글자 색, 정렬, 그림까지 인스펙터의 패널에서 고르고, 긴 목록은 가볍게 넘어가요.",
                "Notes take formatting. Choose the font, the size, a color, the alignment and pictures in the inspector’s panel, and long lists scroll lightly."
            ),
            added: [
                Entry(
                    Text2("노트 서식", "Note format"),
                    Text2(
                        "노트 위의 붓 단추를 누르면 인스펙터의 Tools 탭이 서식 패널이 돼요. 문단 스타일, 글꼴, 크기, 굵게·기울임·밑줄·취소선, 정렬, 목록을 골라요. 노트는 여전히 Markdown 파일이에요.",
                        "Press the brush over a note and the inspector’s Tools tab becomes its format panel: paragraph style, font, size, bold, italic, underline, strikethrough, alignment and lists. The note is still a Markdown file."
                    ),
                    demo: .noteFormat, featured: true, devices: [.mac]
                ),
                Entry(
                    Text2("글자 색", "Text color"),
                    Text2(
                        "형광펜과 같은 다섯 색으로 글자를 칠해요. 고른 글 위에 뜨는 막대에서 형광펜 단추를 누르면 글자 색으로 바뀌어요. 형광펜과 글자 색은 함께 쓸 수 있어요.",
                        "Color words in the highlighter’s five colors. On the bar over a selection, press the highlighter button to switch to text color. A highlight and a color go together."
                    )
                ),
                Entry(
                    Text2("노트의 그림", "Pictures in notes"),
                    Text2(
                        "그림을 붙여 넣거나 끌어다 놓으면 문단 사이에 놓여요. 그림 파일은 노트 옆 폴더에 함께 있어서 폴더를 옮겨도 따라가요.",
                        "Paste or drop a picture and it sits between paragraphs. The file is kept in a folder beside the notes, so it moves with them."
                    )
                ),
                Entry(
                    Text2("눈에 띄는 글머리표", "Bullets you can see"),
                    Text2(
                        "글머리표가 글자와 같은 색으로, 한 단 크게 찍혀요.",
                        "Bullets are set in the text’s own color, a size larger."
                    )
                ),
            ],
            fixed: [
                Entry(
                    Text2("느린 스크롤", "Slow scrolling"),
                    Text2(
                        "옆 목록과 논문 목록을 넘길 때 창 전체를 다시 배치하던 것을 고쳤어요. 옆 목록은 한 걸음이 스무 배쯤 빨라졌어요.",
                        "Scrolling the sidebar or the paper list laid out the whole window again at every step. The sidebar now takes about a twentieth of the time."
                    )
                ),
                Entry(
                    Text2("클라우드 폴더 훑기", "Walking the cloud folder"),
                    Text2(
                        "3초마다 라이브러리 폴더 전체를 훑던 것을 기록과 PDF만 묻도록 줄였어요.",
                        "The library folder was walked whole every three seconds. Only records and PDFs are asked about now."
                    )
                ),
                Entry(
                    Text2("낱말 속 형광펜", "A highlight inside a word"),
                    Text2(
                        "낱말 한가운데서 시작한 형광펜이 기호째 보이던 것을 고쳤어요.",
                        "A highlight begun in the middle of a word showed its marks instead of the color."
                    )
                ),
                Entry(
                    Text2("제목에 보이던 태그", "Tags in a note’s title"),
                    Text2(
                        "색을 입힌 첫 줄이 노트 목록에서 태그째 보이던 것을 고쳤어요.",
                        "A note whose first line was colored showed its tags in the list of notes."
                    )
                ),
            ]
        ),
        Release(
            version: "1.1.0",
            date: Text2("2026년 11월", "November 2026"),
            note: Text2(
                "읽기 계획과 프로젝트가 생겼어요. 칸에는 무엇이든 끌어다 띄우고, 슬립박스는 문헌 노트와 지식으로 나뉘어요.",
                "Reading plans and projects are here. Drag anything into a pane to show it there, and the slip-box splits into literature notes and knowledge."
            ),
            added: [
                Entry(
                    Text2("계획", "Plans"),
                    Text2(
                        "옆 목록의 «새 계획…»으로 만들어요. 섹션으로 계열을 나누고, 위의 동그라미 줄이 차례와 읽은 것을 한눈에 보여줘요. 표와 달력 두 가지로 봐요.",
                        "Make one with New Plan… in the sidebar. Sections split it into lines of work, and the row of circles at the top shows the order and what you’ve read. See it as a table or a calendar."
                    )
                ),
                Entry(
                    Text2("읽을 날", "A day to read it"),
                    Text2(
                        "날짜 칸에 «금요일», «12/3», «+1주»처럼 적거나, 달력에서 끌어요. «고르게 나누기»는 요일과 하루 편수만 물어보고 한 번에 정해요. 밀렸으면 «한 주 미루기».",
                        "Type Fri, 12/3 or +1w in the date, or drag on the calendar. Spread Out asks only which days and how many a day, then dates them all. Behind? Push a Week."
                    )
                ),
                Entry(
                    Text2("이번 주", "This Week"),
                    Text2(
                        "모든 계획에서 이번 주 논문만 모여요. 밀린 논문은 빨간 경고 없이 맨 위에 올라오고, 한 번에 오늘로 옮길 수 있어요.",
                        "Every plan’s papers for this week, in one place. Overdue ones rise to the top with no red warnings, and move to today in one click."
                    )
                ),
                Entry(
                    Text2("자료", "Materials"),
                    Text2(
                        "인스펙터에 주소를 붙여넣으면 코드·슬라이드·영상·노트북을 알아채서 붙여요. 파일은 끌어다 놓으면 PDF 옆에 복사돼요.",
                        "Paste a link in the inspector and it’s kept as code, slides, a video or a notebook. Drop a file and it’s copied beside the PDF."
                    )
                ),
                Entry(
                    Text2("모든 선반이 표예요", "Every shelf is a table"),
                    Text2(
                        "저자·해·학회가 열로 줄 맞춰 서고, 열 머리를 누르면 정렬돼요. 계획은 섹션 안에서 정렬되고, 한 번 더 누르면 계획 순서로 돌아와요. 표가 좁으면 제목은 그대로 두고 나머지 열을 옆으로 넘겨 봐요.",
                        "Authors, year and venue stand in their own columns; click a column to sort. A plan sorts within its sections, and a third click brings back its order. In a narrow table the title stays put and the other columns slide sideways."
                    )
                ),
                Entry(
                    Text2("논문 · 책 · 문서", "Papers, Books, Documents"),
                    Text2(
                        "«모두» 대신 세 선반에서 시작해요. 종류마다 열이 달라요. 책은 지은이·출판사·진행, 문서는 폴더·쪽·더한 날이에요. 여러 종류가 섞인 선반은 위의 칩으로 하나씩 봐요. 옆 목록의 종류 위로 끌어다 놓으면 종류가 바뀌어요.",
                        "The library starts on three shelves instead of All, each with its own columns: books show authors, publisher and progress; documents show folder, pages and the day they were added. A shelf with more than one kind shows one at a time, picked with the chips above it. Drag something onto a kind in the sidebar to change what it is."
                    )
                ),
                Entry(
                    Text2("프로젝트", "Projects"),
                    Text2(
                        "슬립박스의 «새 프로젝트…»로 투고나 시험처럼 마감이 있는 일을 계획해요. 마감까지 며칠 남았는지, 이정표, 할 일 보드와 타임라인이 한 쪽에 서요. 옆 칸에 논문 목록을 띄워 두고 끌어다 할 일이나 자료에 놓아요.",
                        "Plan work with a deadline — a submission, an exam — from New Project… in the slip-box. The days left, the milestones, and the steps as a board or a timeline share one page. Keep a paper list in the pane beside it and drag papers onto a step or into the materials."
                    ),
                    demo: .projectBoard,
                    featured: true
                ),
                Entry(
                    Text2("문헌 노트와 지식", "Literature notes and knowledge"),
                    Text2(
                        "슬립박스가 둘로 나뉘어요. 문헌 노트에는 논문·책·문서에 붙은 노트만, 지식에는 직접 쓴 노트가 서요. 지식은 영역으로 나눠 두고, 노트를 영역 위로 끌어다 놓아 옮겨요.",
                        "The slip-box splits in two: literature notes holds the notes attached to a paper, book or document, and knowledge holds the notes you write yourself. Sort knowledge into areas, and drag a note onto an area to move it there."
                    )
                ),
                Entry(
                    Text2("칸에 무엇이든 띄워요", "Put anything in any pane"),
                    Text2(
                        "옆 목록의 계획이나 선반을 칸 위로 끌어 놓으면 그 칸에 떠요. 가장자리에 놓으면 옆에 새 칸이 생겨요(네 칸까지). 닫은 칸은 아래 «다시 열기»나 ⇧⌘T로 돌아오고, 오른쪽 «+»에서도 열어요. 논문은 칸 위로 끌면 옆에 나란히 열려요(같은 논문 둘도 돼요). 인스펙터는 «띄우기»나 «+» 메뉴로 창 위에 띄울 수 있어요.",
                        "Drag a plan or a shelf from the sidebar onto a pane to show it there, or onto a pane’s edge to open it beside (up to four panes). A closed pane comes back with Reopen, ⇧⌘T, or the + at the right. Drag a paper onto a pane to open it side by side — the same paper twice if you like. Float the inspector over the window when the panes are full, from its own button or the + menu."
                    )
                ),
                Entry(
                    Text2("실린 곳으로 서지를", "Filed where it was published"),
                    Text2(
                        "arXiv에 올라온 논문이 학회나 저널에 실렸으면 그 기록으로 가져와요. NeurIPS·ICLR·ICML처럼 DOI가 없는 학회는 PDF 첫 쪽의 게재 문구로 알아봐요.",
                        "A paper on arXiv that has since appeared at a conference or in a journal is filed under that venue. Venues with no DOI, like NeurIPS, ICLR and ICML, are read from the camera-ready line on the first page."
                    )
                ),
                Entry(
                    Text2("서지 모두 다시 가져오기", "Refresh All Metadata"),
                    Text2(
                        "라이브러리 메뉴에서 이미 있는 서지를 새로 가져와요. 직접 고친 기록과 인용 키는 그대로예요. arXiv로 남은 논문은 앱이 가끔 저절로 다시 확인해요.",
                        "Look every record up again from the Library menu. What you edited, and every citation key, stays as it is. Papers still filed as arXiv are checked again on their own from time to time."
                    )
                ),
                Entry(
                    Text2("보충 자료는 자료로", "Supplements in materials"),
                    Text2(
                        "보충 자료 PDF는 어느 논문 것인지 확실하면 목록 대신 그 논문의 자료로 들어가요. 자료에 PDF를 끌어다 놓아도 돼요.",
                        "A supplementary PDF goes into its paper’s materials, not the list, when it’s clear which paper it belongs to. You can also drop a PDF on the materials."
                    )
                ),
            ],
            fixed: [
                Entry(
                    Text2("폴더는 제 PDF만", "A folder shows its own PDFs"),
                    Text2(
                        "옆 목록에서 폴더를 고르면 그 폴더에 바로 든 PDF만 나와요. 안쪽 폴더의 PDF는 그 폴더를 고르면 보여요. 폴더 옆 숫자도 같은 수예요.",
                        "Choosing a folder in the sidebar lists only the PDFs directly in it; the ones in a folder inside it show when you choose that folder. The count beside each folder matches."
                    )
                ),
                Entry(
                    Text2("찾은 논문으로 목록도 가요", "The list goes to what you found"),
                    Text2(
                        "전부 찾기(⌘K)에서 논문을 고르면 논문만 열리고 목록은 제자리에 있던 것을 고쳤어요. 이제 목록도 그 논문의 줄로 가고, 지금 선반에 없으면 그 종류의 선반으로 바뀌어요.",
                        "Choosing a paper in Search Everything (⌘K) opened it but left the list where it was. The list now goes to its row too, switching to the paper’s own shelf when it isn’t on the one you’re looking at."
                    ),
                    devices: [.mac]
                ),
                Entry(
                    Text2("옆 목록에 끌어다 놓기", "Dropping on the sidebar"),
                    Text2(
                        "목록의 줄을 끌 수 없던 것과, 끌어도 옆 목록의 종류·읽기 상태·즐겨찾기·계획에 놓이지 않던 것을 고쳤어요. 여러 편을 골라 한 번에 끌어도 돼요.",
                        "Rows in the list could not be dragged, and a drag that did start would not drop on a kind, a reading status, Favorites or a plan in the sidebar. Both work now, and several papers can be dragged at once."
                    )
                ),
                Entry(
                    Text2("창이 화면을 넘던 것", "A window wider than the screen"),
                    Text2(
                        "표 옆에서 인스펙터를 열면 창이 화면보다 넓어지고, 화면에 맞추다 앱이 끝날 수 있었어요. 이제 인스펙터 자리는 표에서 나오고 논문은 읽을 폭을 지켜요.",
                        "Opening the inspector beside the table could widen the window past the screen, and fitting it back could quit the app. Now the inspector takes its room from the table, and the paper keeps a width you can read."
                    )
                ),
                Entry(
                    Text2("ECCV와 AAAI의 서지", "ECCV and AAAI records"),
                    Text2(
                        "ECCV 논문이 «Lecture Notes in Computer Science»로 나오던 것을 학회 이름으로, AAAI 논문을 학회 논문으로 바로잡았어요.",
                        "ECCV papers now name their proceedings instead of Lecture Notes in Computer Science, and AAAI papers are filed as conference papers."
                    )
                ),
            ]
        ),
        Release(
            version: "1.0.0",
            date: Text2("2026년 11월", "November 2026"),
            note: Text2(
                "베타를 뗐어요. 1.0은 논문을 읽고, 표시하고, 수식째 복사하는 앱이에요 — 그 둘레에 붙었던 것 몇 가지는 2.0으로 미뤄 뒀어요.",
                "The beta is over. 1.0 is an app for reading a paper, marking it and copying it formulas and all — a few things that had grown around that wait for 2.0."
            ),
            added: [
                Entry(
                    Text2("논문인지 문서인지, 둘 중 하나", "A paper, or a document"),
                    Text2(
                        "종류가 넷에서 둘로 줄었어요. 책은 논문 쪽이에요 — 종류를 «책»으로 두면 BibTeX에 @book으로 나가요. 강의 슬라이드는 문서예요. 옛 기록은 그대로 읽혀요.",
                        "Four kinds became two. A book is a paper — set its type to Book and it exports as @book. Lecture slides are documents. Old records read as they are."
                    )
                ),
                Entry(
                    Text2("영역으로 묶인 소개", "A showcase in five areas"),
                    Text2(
                        "환영 시트와 정보의 소개가 복사·표시·읽기·노트·라이브러리 다섯 영역으로 묶였어요. 위의 캡슐을 누르면 그 영역으로 건너뛰어요.",
                        "The welcome sheet and About group their pages into five areas — copy, mark, read, notes, library. Press a capsule above the card to jump to one."
                    )
                ),
                Entry(
                    Text2("Zotero·Bookends에서 옮겨 오기 안내", "Moving in from Zotero and Bookends"),
                    Text2(
                        "설명서에 두 앱에서 내보내는 순서를 적었어요. Zotero는 «파일 내보내기»를 켜야 PDF가 짝이 맞아요. RIS 내보내기의 파일 경로도 이제 읽어요.",
                        "The manual walks through exporting from both apps. In Zotero, turn on Export Files so the PDFs pair up. RIS exports’ file paths are read now too."
                    )
                ),
            ],
            removed: [
                Entry(
                    Text2("2.0으로 미룬 것", "Set aside for 2.0"),
                    Text2(
                        "손글씨 읽기, 지도·초안·공명, 논문 그래프, 빈 찾기 칸의 제안, 원본 글자 되살리기, 논문 없는 노트의 폴더 고르기, 그리고 아이패드·아이폰 앱이에요. 파일은 그대로 읽히고 — 0.9에서 만든 지도도 열려요 — 만드는 단추만 내렸어요. 1.0은 데스크톱 앱이에요.",
                        "Handwriting, maps, drafts and resonance, the paper graph, the empty search field’s offers, Restore Original Text, choosing a folder for notes without a paper, and the iPad and iPhone apps. The files still read — a map made in 0.9 still opens — only the controls that make them are gone. 1.0 is a desktop app."
                    )
                ),
            ],
            fixed: [
                Entry(
                    Text2("RIS로 가져올 때 PDF가 짝이 안 맞던 것", "RIS imports never found their PDFs"),
                    Text2(
                        "Zotero와 EndNote가 RIS에 PDF 경로를 적는 L1 줄을 읽지 않아서, RIS로 가져온 기록은 전부 PDF 없이 들어왔어요.",
                        "The L1 line where Zotero and EndNote put the PDF’s path was not read, so every record imported from RIS came in without its document."
                    )
                ),
                Entry(
                    Text2("DOI를 넣었는데 아무 일도 없던 것", "A DOI that did nothing"),
                    Text2(
                        "열린 사본이 없는 논문은 출판사의 파일도 짚어 봐요 — 구독 중인 네트워크면 받아져요. 회사 네트워크가 OpenAlex를 막으면 그렇다고 말하고, 못 받으면 PDF를 끌어다 놓으라고 해요.",
                        "A paper without an open copy is also tried at its publisher — on a subscribed network it comes through. When a network blocks OpenAlex the sheet says so, and when nothing comes it asks for the PDF itself."
                    )
                ),
            ]
        ),
        Release(
            version: "0.9.37",
            date: Text2("2026년 11월", "November 2026"),
            note: Text2(
                "막대의 색 점과 밑줄이 애플의 색이 됐고, 노트 막대의 모서리가 매끈해졌어요.",
                "The bars' colour dots and the underlines are Apple's colours now, and the note bar's corners are clean."
            ),
            added: [],
            fixed: [
                Entry(
                    Text2("탁하던 점과 밑줄", "Muddy dots and underlines"),
                    Text2(
                        "막대의 색 점이 형광펜의 색이 아니라 글자가 될 깊은 색이라 탁해 보였고, 밑줄과 취소선도 띠 색을 어둡게 한 것이었어요. 이제 점과 선은 애플의 노랑·초록·파랑·분홍·보라예요. 글자의 색은 그대로예요.",
                        "The dots in the bars were the deep shade the words take, not the highlighter's colour, and read as muddy; underlines and strikethroughs were the band's colour darkened. Dots and lines are now Apple's yellow, green, blue, pink and purple. The words' colour is unchanged."
                    )
                ),
                Entry(
                    Text2("노트 막대 뒤의 네모 모서리", "Square corners behind the note bar"),
                    Text2(
                        "노트에서 글을 고르면 뜨는 막대 뒤에 회색 네모 모서리가 비쳤어요. 막대의 유리를 쪽 위의 막대와 같은 방식으로 다시 만들어 캡슐 밖에는 아무것도 없어요.",
                        "Grey square corners showed behind the bar over a selection in a note. The bar's glass is built the way the page's bar is now, and nothing stands outside the capsule."
                    )
                ),
            ]
        ),
        Release(
            version: "0.9.36",
            date: Text2("2026년 11월", "November 2026"),
            note: Text2(
                "확대한 쪽에서 형광펜 글자가 흐리게 보이던 것을 고쳤어요.",
                "Highlighted words on a zoomed page are no longer blurry."
            ),
            added: [],
            fixed: [
                Entry(
                    Text2("확대하면 흐려지던 형광펜 글자", "Blurry highlighted words when zoomed"),
                    Text2(
                        "쪽을 확대하면 형광펜 아래의 글자가 사진처럼 흐려졌어요. 확대는 쪽을 늘여 보이는 것이라 글자 그림이 함께 늘어났던 거예요. 이제 확대 배율에 맞춰 다시 그려서 어느 배율에서도 주변 글자만큼 선명해요.",
                        "Words under a highlight went soft on a zoomed page: the zoom stretches the page, and the picture of the words stretched with it. The words are now drawn again at the zoom, as sharp as the words around them at any scale."
                    )
                ),
            ]
        ),
        Release(
            version: "0.9.35",
            date: Text2("2026년 10월", "October 2026"),
            note: Text2(
                "형광펜이 애플 노트처럼 보여요. 글자는 그 색의 진한 잉크가 되고, 그 아래 연한 띠가 깔려요. 노트에서도 ==글==으로 같은 하이라이트를 써요.",
                "Highlights now look the way they do in Apple Notes: the words turn a deep shade of the colour over a pale band of it. In notes, ==words== gets the same highlight."
            ),
            added: [
                Entry(
                    Text2("애플 노트식 형광펜", "Apple Notes-style highlights"),
                    Text2(
                        "논문의 형광펜은 글자 자체를 그 색의 진한 잉크로 바꾸고, 그 아래 연한 띠가 글자보다 조금 아래까지 둥글게 깔려요. 띠 밖의 글자는 건드리지 않아요. 파일에는 전과 같은 표시가 쓰이고, 그리는 법만 달라요. 밤에는 잉크가 밝은 색이 되고요.",
                        "A highlight on the page recolours the words themselves in a deep shade of its colour, and lays a pale, rounded band under them that hangs a little below the letters. Letters outside the band are left alone. The file carries the same mark as before; only the drawing changed. At night the ink turns light."
                    ),
                    demo: .annotations,
                    featured: true
                ),
                Entry(
                    Text2("노트의 하이라이트", "Highlights in notes"),
                    Text2(
                        "==글==이 노트에서 하이라이트가 돼요. 색은 =={pink}글==처럼 이름을 앞에 적어요 — 논문 형광펜의 다섯 색(yellow·green·blue·pink·purple) 그대로예요. 선택한 글 위에 뜨는 막대에 다섯 색의 점이 서고, ⇧⌘H가 기본 색을 둘러요. 파일은 보통 Markdown이라 다른 앱에서도 글이 읽혀요.",
                        "==words== is a highlight in a note. A colour goes in front, as =={pink}words== — the page's five highlighter colours (yellow, green, blue, pink, purple). The bar over a selection shows the five as dots, and ⇧⌘H puts on the default. The file stays ordinary Markdown, so the words read anywhere."
                    )
                ),
                Entry(
                    Text2("같은 논문을 여러 칸에", "One paper in several panes"),
                    Text2(
                        "한 논문을 두 칸에 띄워요 — 한 칸은 그림, 한 칸은 그 그림을 인용한 글. 목록이나 열린 논문 팝업에서 끌어다 놓으면 이미 떠 있는 논문도 칸이 하나 더 생겨요. 칸의 제목을 끌면 그 칸이 옮겨가요. 칸의 ×는 그 칸만 닫고, 논문은 다른 칸에 없을 때만 닫혀요.",
                        "Put one paper in two panes — the figure in one, the text that cites it in the other. Dragged from the list or the open-papers popup, a paper already showing gets one more pane; dragged by a pane's title, the pane moves. A pane's × closes that pane, and the paper only when no other pane shows it."
                    )
                ),
                Entry(
                    Text2("노트의 화살표", "Arrows in notes"),
                    Text2(
                        "노트에서 ->는 →로, <-는 ←로 보여요. 파일에는 친 그대로 남고, 커서가 있는 줄에서는 적힌 그대로 보여요.",
                        "In a note, -> shows as → and <- as ←. The file keeps what you typed, and the line under the caret shows it as written."
                    )
                ),
                Entry(
                    Text2("주소로 논문 더하기", "Add a paper by address"),
                    Text2(
                        "파일 메뉴의 «주소로 논문 더하기…»(⌥⌘O)에 arXiv 번호나 주소, DOI, PDF 주소를 넣으면 논문을 받아 더해요. DOI는 OpenAlex에서 열린 사본을 찾아 받고, 열린 사본이 없는 논문은 그렇다고 말해요. 서지는 그 번호로 바로 찾아요.",
                        "Add Paper by Address… in the File menu (⌥⌘O) takes an arXiv number or address, a DOI, or the address of a PDF, fetches the paper and adds it. A DOI is looked up at OpenAlex for an open copy, and a paper without one says so. The metadata is resolved from that identifier directly."
                    ),
                    action: .addByAddress
                ),
                Entry(
                    Text2("PDF 파일 없이 읽기", "Reading without PDF files"),
                    Text2(
                        "설정 → 라이브러리의 «PDF를 파일로 저장하지 않기»를 켜면, 주소로 더한 논문의 PDF를 폴더에 쓰지 않고 열 때마다 다시 받아요. 표시와 필기, 노트는 .papertime 폴더에 그대로 남아요. PDF 파일이 보안 프로그램에 잡히는 회사 컴퓨터를 위한 거예요. 집에서는 같은 폴더가 동기화되면 그 논문도 주소에서 열려요.",
                        "With Keep PDFs Out of Files on (Settings → Library), a paper added by address is not written to the folder; Paper Time fetches it again each time it opens. Marks, ink and notes stay in the .papertime folder as always. For a company computer whose security software takes PDF files — and at home, the same folder synced opens those papers from their addresses too."
                    )
                ),
            ],
            fixed: [
                Entry(
                    Text2("형광펜 글자가 번지지 않아요", "Highlighted words no longer smear"),
                    Text2(
                        "형광펜 아래의 글자가 번져 보이고, 옆 낱말의 첫 글자까지 물들던 것을 고쳤어요. 잉크는 띠 안에서만, 화면의 픽셀에 맞춰 그려요.",
                        "Words under a highlight looked smeared, and the colour reached the first letter of the next word. The ink now stays inside the band and is drawn to the screen's pixels."
                    )
                ),
            ]
        ),
        Release(
            version: "0.9.34",
            date: Text2("2026년 10월", "October 2026"),
            note: Text2(
                "태그를 이제 만들 수 있어요. 옆 목록에서 만들고, 정보 탭과 줄의 메뉴에서 붙이고 떼요.",
                "You can now make tags: in the sidebar, and put them on in the Info tab or a row's menu."
            ),
            added: [
                Entry(
                    Text2("태그 만들기", "Making Tags"),
                    Text2(
                        "태그는 끌어다 놓을 수는 있었는데 만들 길이 없었어요. 옆 목록 «태그» 구역의 «새 태그…»에서 이름과 색을 골라 만들어요. 정보 탭의 «읽기» 절에 태그 칩이 서고, 누르면 붙고 다시 누르면 떨어져요. 목록 줄의 오른쪽 클릭 메뉴에도 «태그»가 있어요.",
                        "Tags could be dropped onto but never made. New Tag… in the sidebar's Tags section takes a name and a colour. The Info tab's Reading section shows every tag as a chip — press one to put it on, again to take it off — and a row's right-click menu has Tags too."
                    )
                ),
            ],
            fixed: []
        ),
        Release(
            version: "0.9.33",
            date: Text2("2026년 10월", "October 2026"),
            note: Text2(
                "라이브러리의 폴더 트리가 이제 폴더를 전부 보여줘요. 새로 만든 폴더도, 논문을 아직 들이지 않은 폴더도 보이고, 하위 폴더에 넣은 PDF도 바로 들어와요.",
                "The library’s folder tree now shows every folder. A folder you just made, or one whose papers haven’t been added yet, is there, and a PDF put into a subfolder comes in right away."
            ),
            added: [],
            fixed: [
                Entry(
                    Text2("보이지 않던 하위 폴더", "Subfolders That Didn’t Show"),
                    Text2(
                        "라이브러리의 하위 폴더가 하나만 보이고 나머지는 안 보였어요. 트리를 디스크가 아니라 «이미 들여온 논문»에서만 읽었기 때문이에요. 논문을 아직 들이지 않은 폴더와 빈 폴더는 트리에 없었어요. 이제 폴더 트리는 디스크에 있는 폴더를 전부 보여줘요. 새로 만든 폴더도 바로 나타나요.",
                        "Only one subfolder of a library showed, and the others didn’t. The tree was read from the papers already added, not from the disk, so a folder whose papers hadn’t been added yet, or an empty one, wasn’t in it. The tree now shows every folder on the disk, and a folder you just made appears right away."
                    )
                ),
                Entry(
                    Text2("점 파일 옆의 폴더", "A Folder Beside a Dot-File"),
                    Text2(
                        "Finder가 남기는 .DS_Store 같은 점 파일 바로 앞에 나열된 하위 폴더는 그 안의 PDF가 하나도 읽히지 않았어요. 폴더를 걷다가 점 파일을 만나면 «그 아래로 내려가지 않기»를 불렀는데, 그 호출이 점 파일이 아니라 직전 하위 폴더를 건너뛰었기 때문이에요. 그래서 하위 폴더 하나만 보이고 다음 폴더는 영영 안 보였어요. 이제 폴더에서만 건너뛰어요.",
                        "A subfolder listed just before a dot-file such as Finder’s .DS_Store had none of its PDFs read. When the walk met a dot-file it asked to skip what was beneath it, and that call skipped the previous subfolder, not the file. That is why one subfolder showed and the next never did. It now skips only folders."
                    )
                ),
                Entry(
                    Text2("하위 폴더에 넣은 PDF", "PDFs Put Into a Subfolder"),
                    Text2(
                        "맥에서 하위 폴더에 넣은 PDF와 다른 기계에서 온 기록을 앱이 알아채지 못했어요. 폴더 감시가 라이브러리 맨 위 폴더만 보고 있었기 때문이에요. 이제 라이브러리 아래 어디가 바뀌어도 알아채요.",
                        "On the Mac, a PDF put into a subfolder and a record arriving from another machine went unnoticed, because the folder watcher only looked at the top of the library. It now notices a change anywhere under the library."
                    )
                ),
            ]
        ),
        Release(
            version: "0.9.31",
            date: Text2("2026년 10월", "October 2026"),
            note: Text2(
                "노트의 목록이 이제 예상대로 움직여요. 넓은 번호 뒤의 글이 사라지지 않고, ⌘Z는 목록 동작을 하나씩 되돌려요.",
                "Lists in notes now behave the way you expect. Words after a wide number stay in sight, and ⌘Z undoes list actions one at a time."
            ),
            added: [],
            fixed: [
                Entry(
                    Text2("넓은 번호 뒤의 글", "Words After Wide Numbers"),
                    Text2(
                        "«iii.», «iv.», «10.»처럼 넓은 번호 뒤에 쓴 글이 화면 밖으로 밀려나 보이지 않았어요. 번호가 설 자리가 글머리표만큼 좁았기 때문이에요. 이제 번호는 글 바로 앞에 오른쪽으로 맞춰 서고, 한 목록의 글은 모두 같은 자리에서 시작해요.",
                        "Words after a wide number like “iii.”, “iv.”, or “10.” were pushed out of sight, because a number had only as much room as a bullet. Numbers now sit right-aligned just before the words, and every item in a list starts its words in the same place."
                    )
                ),
                Entry(
                    Text2("목록의 되돌리기", "Undo in Lists"),
                    Text2(
                        "목록에서 ⌘Z가 엉뚱하게 움직였어요. 글머리표 목록은 한 번에 통째로 사라지고, 번호 목록은 번호 없는 빈 줄을 남겼어요. Return과 Backspace가 만든 변화를 앱이 글자 입력으로 잘못 읽었기 때문이에요. 이제 Return, Tab, Backspace 같은 목록 동작은 하나씩 되돌아가요.",
                        "⌘Z behaved oddly in lists. A whole bulleted list could vanish at once, and a numbered list left an empty line with no number behind, because the app read the changes Return and Backspace made as typing. Now each list action, such as Return, Tab, or Backspace, undoes on its own."
                    )
                ),
                Entry(
                    Text2("글머리표 옆의 캐럿", "The Caret Beside a Bullet"),
                    Text2(
                        "글머리표나 번호를 누르고 글자를 치면 항목이 깨지거나 표시가 두 번 들어갔어요. 항목 글 맨 앞에서 ←를 누르면 캐럿이 줄을 넘지 못했어요. 이제 캐럿은 늘 표시 뒤의 글에 서고, ←와 →는 표시를 한 번에 넘어가요.",
                        "Clicking a bullet or a number and typing could break the item or write its marker twice, and ← at the start of an item’s words couldn’t leave the line. The caret now always rests in the words after a marker, and the arrow keys step over a marker in one press."
                    )
                ),
                Entry(
                    Text2("항목을 나누고 합치기", "Splitting and Joining Items"),
                    Text2(
                        "줄 맨 앞에서 Return을 누르면 원래 번호가 글자로 남아 «3. 2. b»가 됐어요. 줄 끝에서 Delete를 누르면 다음 항목의 번호가 글로 딸려 왔어요. 이제 둘 다 항목을 깔끔하게 나누고 합쳐요. 목록 중간에 항목을 넣거나 빼면 파일에 적힌 번호도 화면과 같게 바뀌어요.",
                        "Return at the start of a line left the old number behind as words, like “3. 2. b”, and Delete at the end of a line pulled the next item’s number in as text. Both now split and join items cleanly. When you add or remove an item mid-list, the numbers written in the file change to match what you see."
                    )
                ),
                Entry(
                    Text2("토글과 여러 항목", "Toggles and Several Items"),
                    Text2(
                        "맥에서 토글 아래 둘째 줄부터는 토글 밖으로 나갔어요. 이제 들여 쓴 줄에서 Return을 누르면 같은 깊이로 이어져요. 여러 항목을 골라 Tab을 누르면 첫 항목만 옮겨졌는데, 이제 고른 항목이 모두 함께 움직여요. 윈도우와 리눅스에서도 «- []» 뒤에 띄어쓰기를 치면 할 일이 돼요.",
                        "On the Mac, the second line under a toggle fell out of it. Return on an indented line now keeps the indent. Selecting several items and pressing Tab used to move only the first; now they all move together. On Windows and Linux, typing a space after “- []” now makes a to-do too."
                    )
                ),
            ]
        ),
        Release(
            version: "0.9.30",
            date: Text2("2026년 10월", "October 2026"),
            note: Text2(
                "노트의 번호 목록을 들여쓰면 이제 «a.»부터 나와요. Tab으로 옮긴 항목이 번호와 함께 제자리를 찾아요.",
                "Numbered lists in notes count from “a.” when you indent an item, and Tab moves an item to the right place with its number."
            ),
            added: [],
            fixed: [
                Entry(
                    Text2("노트의 번호 목록", "Numbered Lists in Notes"),
                    Text2(
                        "Tab으로 들인 항목이 «a.»가 아니라 «b.»부터 나왔어요. 번호를 목록에서의 차례가 아니라 그 줄에 적힌 숫자로 그렸기 때문이에요. 이제 안쪽 목록은 늘 «a.»부터 나와요. Tab과 ⇧Tab은 아래 항목까지 함께 옮기고 번호를 다시 맞춰요. 맥에서 Tab을 누르면 캐럿이 글 맨 앞으로 가서, 이어 친 글이 앞에 들어가던 것도 고쳤어요.",
                        "An item moved in with Tab started at “b.” instead of “a.”, because the number shown was the one written in front of it, not its place in the list. Nested lists now count from “a.”, and Tab and Shift-Tab move an item together with what’s under it and renumber the list. On the Mac, Tab no longer sends the caret to the start of the item."
                    )
                ),
            ]
        ),
        Release(
            version: "0.9.29",
            date: Text2("2026년 10월", "October 2026"),
            note: Text2(
                "⌘L로 인용한 구절을 쪽 위에 연한 강조색으로 칠해요. 누르면 그 인용이 있는 노트로 가요.",
                "Passages you quote with ⌘L are tinted on the page in a pale shade of your accent colour. Click one to go to the quotation in your note."
            ),
            added: [
                Entry(
                    Text2("인용한 구절에 색칠", "Tinted Quotations"),
                    Text2(
                        "⌘L로 노트에 넣은 구절을 쪽 위에 연한 강조색으로 칠해요. 여백의 세로줄로는 인용이 어디서 시작하는지 알 수 없었어요. 이제 줄 가운데서 시작한 인용은 그 낱말부터 칠해요. 칠한 곳을 누르면 노트가 열리고 인용이 반짝여요. 끌면 전처럼 글자를 고를 수 있어요.",
                        "A passage you quote with ⌘L is now tinted on the page, in a pale shade of your accent colour. The rule in the margin couldn’t show where a quotation began; now one that starts mid-line is tinted from its first word. Click the tint to open the note at the quotation. Drag across it to select the words, as before."
                    ),
                    demo: .quoteLink
                ),
            ],
            fixed: [
                Entry(
                    Text2("악센트가 있는 i", "Accented i"),
                    Text2(
                        "«naïve»처럼 악센트가 붙은 i를 인용하거나 Ultracopy로 복사하면 i가 엉뚱한 명령어로 바뀌었어요. 이제 쓴 그대로 «naïve»로 들어가요.",
                        "Quoting or Ultracopying an accented i, as in “naïve”, turned the i into a stray command. Now it comes out as written."
                    )
                ),
            ]
        ),
        Release(
            version: "0.9.28",
            date: Text2("2026년 10월", "October 2026"),
            note: Text2(
                "⌘L로 인용한 구절 옆에 세로줄이 서요. 누르면 그 인용이 있는 노트로 가요.",
                "Passages you quote with ⌘L get a rule beside them on the page. Click it to go to the quotation in your note."
            ),
            added: [
                Entry(
                    Text2("쪽에서 노트로", "From the Page to the Note"),
                    Text2(
                        "⌘L로 노트에 넣은 구절 옆 여백에 노트의 인용과 같은 세로줄이 서요. 줄을 누르면 오른쪽 노트 칸이 그 노트를 열고 인용으로 가서 반짝여요. 구절을 오른쪽 클릭해도 «노트에서 보기»가 있어요. 링크는 노트 안에만 있어서 인용을 지우면 줄도 사라지고, PDF 파일은 그대로예요.",
                        "A passage you quote with ⌘L gets the note's quotation rule beside it, in the page's margin. Click the rule and the note opens at the quotation, which glows for a moment. Control-click the passage for Show in Note. The link lives only in the note: delete the quotation and the rule goes with it, and the PDF stays as it was."
                    )
                ),
            ],
            fixed: [
                Entry(
                    Text2("다른 탭에서 누른 ⌘L", "⌘L From Another Tab"),
                    Text2(
                        "인스펙터가 정보나 표시 탭에 있을 때 ⌘L을 누르면 노트가 열리지 않아서 인용이 어디에도 들어가지 않았어요. 이제 노트 탭이 앞으로 오고 인용이 들어가요.",
                        "With the inspector on Info or Marks, ⌘L opened no note, so the quotation went nowhere. Now the Notes tab comes forward with the quotation in it."
                    )
                ),
                Entry(
                    Text2("인용 번호가 든 인용", "Citations in Quotations"),
                    Text2(
                        "인용한 문장에 [48] 같은 번호가 있으면 노트에서 «[»가 사라지고 글자 모양이 둘로 갈라졌어요. 이제 쓴 그대로 보여요.",
                        "When a quoted sentence held a citation like [48], the note dropped the [ and set the words in two styles. Now it shows as written."
                    )
                ),
            ]
        ),
        Release(
            version: "0.9.27",
            date: Text2("2026년 10월", "October 2026"),
            note: Text2(
                "노트의 코드 블록이 앱의 다른 편집기처럼 둥글고 맑아졌어요.",
                "Code blocks in notes are rounder and brighter, like the app’s other editors."
            ),
            added: [
                Entry(
                    Text2("둥글고 맑은 코드 블록", "Softer Code Blocks"),
                    Text2(
                        "코드 블록의 모서리를 앱의 다른 편집기만큼 둥글게 했어요. 칙칙한 회색 대신 옅은 파란 바탕을 쓰고, 다크 모드에서는 Xcode 편집기처럼 푸른빛이 도는 바탕을 써요. 테두리와 머리 아래의 선은 걷어 냈어요. 언어 이름은 강조색 칩에, 복사 단추는 흰 알약에 담았어요. PDF로 내보낸 노트도 같은 모양이에요.",
                        "Code blocks now have the rounded corners of the app’s other editors. A pale blue replaces the dull grey, and in dark mode the box takes on the blue-grey of Xcode’s editor. The outline and the rule under the header are gone: the language sits in a chip in your accent colour, and Copy is a white pill. Exported PDFs match."
                    ),
                    demo: .noteCodeBlock
                ),
            ],
            fixed: []
        ),
        Release(
            version: "0.9.26",
            date: Text2("2026년 10월", "October 2026"),
            note: Text2(
                "노트의 코드 블록이 코드 편집기처럼 보여요. 언어 이름과 복사 단추, 줄 번호, 색이 붙어요.",
                "A block of code in a note now looks like a code editor, with its language, a Copy button, line numbers and colour."
            ),
            added: [
                Entry(
                    Text2("코드 편집기 같은 코드 블록", "Code Blocks Like an Editor"),
                    Text2(
                        "백틱 세 개(```)와 언어 이름으로 연 블록이 둥근 상자로 보여요. 위에는 언어 이름과 복사 단추가, 왼쪽에는 줄 번호가 서고, 코드는 Xcode와 같은 색으로 보여요. 라이트 모드와 다크 모드에서 각자 맞는 색을 쓰고, PDF로 내보낸 노트에서도 같아요. 펜스에 커서를 두면 적은 그대로 보여서 언어를 고칠 수 있어요.",
                        "A block opened with three backticks (```) and a language shows as a rounded box. The language and a Copy button sit at the top, line numbers run down the side, and the code takes Xcode’s colours, light and dark. Exported PDFs show it the same way. Put the cursor on a fence to see it as written and change the language."
                    ),
                    demo: .noteCodeBlock
                ),
                Entry(
                    Text2("코드를 쓰는 키", "Keys for Writing Code"),
                    Text2(
                        "```python을 치고 Return을 누르면 블록이 닫히고 커서가 그 안에 서요. 블록 안에서 Return은 들여쓰기를 이어 가고, 콜론이나 여는 괄호 뒤에서는 한 단계 더 들여요. Tab과 ⇧Tab은 네 칸씩 들이고 내밀어요. 괄호와 따옴표는 짝을 지어 주지만 별표나 달러는 그대로 두고, ⌘B·⌘I는 코드를 건드리지 않아요.",
                        "Type ```python and press Return, and the block closes with the cursor inside. In a block, Return keeps the indent, and adds a step after a colon or an opening bracket. Tab and ⇧Tab indent and outdent by four spaces. Brackets and quotes come in pairs, but stars and dollars stay single, and ⌘B and ⌘I leave code alone."
                    )
                ),
            ],
            fixed: [
                Entry(
                    Text2("백틱 세 개", "Three Backticks"),
                    Text2(
                        "백틱을 한 번에 하나씩 세 번 치면 자동으로 붙는 짝 때문에 네 개가 되어서 코드 블록이 열리지 않았어요. 이제 세 번째 백틱이 펜스를 만들어요.",
                        "Typing three backticks one at a time left four, because each one brought its pair, so the code block never opened. Now the third backtick makes the fence."
                    )
                ),
            ]
        ),
        Release(
            version: "0.9.25",
            date: Text2("2026년 10월", "October 2026"),
            note: Text2(
                "노트에서 ⌘Z가 방금 한 일을 정확히 되돌려요. ⌘B나 ⌘I 뒤에 눌러도 별표만 걷혀요.",
                "⌘Z in a note undoes exactly what was just done. After ⌘B or ⌘I, it takes off just the stars."
            ),
            added: [],
            fixed: [
                Entry(
                    Text2("엉뚱하게 되돌리던 ⌘Z", "⌘Z Undid the Wrong Thing"),
                    Text2(
                        "노트에서 ⌘B나 ⌘I 뒤에 ⌘Z를 누르면 다른 글자가 지워지거나, 화면에서는 되돌아갔는데 저장된 노트에는 남아 있었어요. 이제 되돌리기와 다시 하기가 노트의 원문을 기준으로 움직여서, 커서를 다른 줄로 옮긴 뒤에도 방금 한 일만 정확히 되돌리고 고른 범위도 그대로 돌아와요.",
                        "In a note, ⌘Z after ⌘B or ⌘I could delete other characters, or change the screen while the saved note kept what had been undone. Undo and Redo now work on the note’s Markdown, so they take back exactly the last change, even after the cursor has moved to another line, and bring the selection back with it."
                    )
                ),
                Entry(
                    Text2("한 번에 되돌리는 단위", "What One ⌘Z Takes Back"),
                    Text2(
                        "이어서 친 글은 한 번에, 굵게·기울임·붙여넣기·인용 넣기는 하나씩 되돌려요. 한글도 글자마다가 아니라 이어서 친 만큼 되돌려요.",
                        "Words typed in one go come back as one step, and bold, italics, a paste or an inserted quotation each as one. Korean comes back as typed, not one syllable at a time."
                    )
                ),
                Entry(
                    Text2("글 카드의 되돌리기", "Undo in Text Cards"),
                    Text2(
                        "쪽 위 글 카드에서 ⌘Z를 누르면 글은 되돌아가는데 카드 크기와 저장된 글은 그대로였어요. 이제 같이 바뀌어요.",
                        "⌘Z in a text card on the page changed the words but not the card’s size or what was saved. Now both follow."
                    )
                ),
            ]
        ),
        Release(
            version: "0.9.24",
            date: Text2("2026년 10월", "October 2026"),
            note: Text2(
                "노트의 굵게와 기울임이 한글에도 적용되고, 쓰고 있는 줄에서도 바로 보여요. 코드는 노션처럼 보여요.",
                "Bold and italics now work on Korean in notes, and show on the line you are writing. Code looks the way Notion sets it."
            ),
            added: [
                Entry(
                    Text2("노션 같은 코드", "Code as Notion Sets It"),
                    Text2(
                        "백틱으로 감싼 글이 조금 작은 고정폭 글꼴에 붉은 글씨, 둥근 회색 바탕으로 보여요. 제목 안에서는 제목 크기를 따르고, 표 칸과 PDF로 내보낸 노트에서도 같아요.",
                        "Words in backticks show in a slightly smaller monospaced face, in red on a rounded grey. In a heading they follow the heading’s size, and tables and exported PDFs show them the same way."
                    )
                ),
                Entry(
                    Text2("쓰는 줄에서도 보이는 강조", "Emphasis as You Write"),
                    Text2(
                        "커서가 있는 줄에서도 별표 두 개 안의 글은 굵게, 하나 안의 글은 기울여 보여요. 별표는 강조색으로 남아서 바로 고칠 수 있어요.",
                        "On the line with the cursor, words between two stars show bold and words between one star lean as you type them. The stars stay in the accent colour, ready to change."
                    )
                ),
                Entry(
                    Text2("굵은 기울임", "Bold Italics"),
                    Text2(
                        "별표 세 개로 감싸면 굵으면서 기울어진 글이 돼요. ⌘B 다음 ⌘I를 누른 결과도 이렇게 보여요.",
                        "Three stars on each side make words bold and italic, which is also what ⌘B then ⌘I give you."
                    )
                ),
                Entry(
                    Text2("표 안의 강조", "Emphasis in Tables"),
                    Text2(
                        "표 칸 안의 굵게, 기울임, 코드도 표로 볼 때 그대로 보여요.",
                        "Bold, italics and code inside table cells show in the table."
                    )
                ),
            ],
            fixed: [
                Entry(
                    Text2("한글 굵게와 기울임", "Bold and Italics in Korean"),
                    Text2(
                        "노트의 한글은 굵게나 기울임을 해도 그대로였어요. 한글 글꼴이 늘 보통 굵기로만 붙어 있었기 때문이에요. 이제 굵게는 굵은 한글로, 기울임은 옆의 라틴 글자와 같은 각도로 기울어 보여요. 한글 제목도 이제 제 굵기로 보여요.",
                        "Korean in notes stayed the same in bold and italics: its typeface was only ever attached at regular weight. Bold Korean is now bold, italic Korean leans at the angle of the Latin beside it, and Korean headings have their weight too."
                    )
                ),
                Entry(
                    Text2("고른 채 누른 ⌘B", "⌘B Over a Selection"),
                    Text2(
                        "글을 고르고 ⌘B나 선택 막대의 B를 누르면, 선택을 풀 때까지 굵게가 보이지 않았어요. 이제 누르는 순간 보여요.",
                        "After choosing words and pressing ⌘B, or B on the selection bar, the bold did not show until the selection was let go. It shows at once now."
                    )
                ),
                Entry(
                    Text2("굵은 낱말 끝으로 가던 커서", "The Cursor Jumped Past Bold Words"),
                    Text2(
                        "굵거나 기울인 낱말의 가운데를 누르면 커서가 별표 뒤로 갔어요. 이제 누른 자리에 서요.",
                        "Clicking in the middle of a bold or italic word put the cursor after its closing stars. It now stays where you click."
                    )
                ),
                Entry(
                    Text2("제목 없는 노트 링크", "Note Links Without a Title"),
                    Text2(
                        "제목 없이 쓴 노트 링크가 저장할 때마다 아이디를 제목 자리에 한 번 더 적은 꼴로 바뀌었어요. 이제 쓴 그대로 남아요. 똑같은 링크 둘을 붙여 쓰면 하나가 사라질 수 있던 것도 고쳤어요.",
                        "A note link written without a title was saved with its id written again as the title. It now stays as you wrote it, and two identical links side by side no longer lose one."
                    )
                ),
            ]
        ),
        Release(
            version: "0.9.23",
            date: Text2("2026년 10월", "October 2026"),
            note: Text2(
                "손으로 쓴 글과 수식도 올가미로 잡아 LaTeX으로 복사해요. 이 맥에서 도는 손글씨 모델이 읽어요.",
                "Handwritten words and formulas copy as LaTeX too: catch them with the lasso, and a handwriting model on this Mac reads them."
            ),
            added: [
                Entry(
                    Text2("손글씨 읽기", "Handwriting"),
                    Text2(
                        "손으로 쓴 노트나 스캔한 쪽을 수식 올가미로 잡고 ⇧⌘C를 누르면, 글은 글로, 수식은 $…$로 복사돼요. ⌘L이면 노트에 들어가요. 설정 → 읽기에서 손글씨 모델을 한 번 받으면, 그 뒤로는 이 맥에서만 읽고 밖으로 보내지 않아요.",
                        "Catch handwritten notes or a scanned page with the formula lasso and press ⇧⌘C: the words copy as words and the formulas as $…$. ⌘L quotes them in the note. Download the handwriting model once in Settings → Reading; from then on it reads on this Mac and sends nothing anywhere."
                    ),
                    action: .lasso,
                    demo: .handwriting,
                    featured: true
                ),
                Entry(
                    Text2("읽는 동안 보이는 낱말", "Words as They Are Read"),
                    Text2(
                        "손글씨를 읽는 동안 올가미 위 띠에 지금까지 읽은 낱말이 따라 나와요. 읽는 중인지 멈춘 것인지 바로 보여요.",
                        "While the handwriting is read, the strip over the lasso shows the words read so far, so you can see it working."
                    )
                ),
                Entry(
                    Text2("펜으로 쓴 수식도", "Your Own Pen Too"),
                    Text2(
                        "Paper Time 펜으로 여백에 쓴 수식도 올가미가 읽어요. 쪽 위에 얹힌 펜 글씨와 도형까지 함께 그림에 담아 읽어요.",
                        "Formulas written in the margin with Paper Time’s pen read too: the ink and the shapes over the page go into the picture that is read."
                    )
                ),
                Entry(
                    Text2("모델 받기", "Downloading the Model"),
                    Text2(
                        "모델은 커서(6 GB, 작은 것은 3 GB) 앱에 넣지 않고 원할 때 받아요. 받는 동안 얼마나 왔는지 숫자로 보이고, 멈췄다가 이어 받을 수 있고, 받은 파일은 하나하나 확인해요.",
                        "The models are large — 6 GB, or 3 GB for the smaller one — so they are not in the app; you download one when you want it. The download shows how far it has got, stops and picks up where it left off, and checks every file it brings."
                    )
                ),
            ],
            fixed: [
                Entry(
                    Text2("가는 펜이 사라지던 것", "The Thin Pen Vanished"),
                    Text2(
                        "맥에서 가장 가는 펜(1.5 pt)으로 쓴 획이 손을 떼면 사라졌고, 3 pt 펜은 2 pt로 그려졌어요. PencilKit이 펜의 크기를 굵기와 다르게 읽기 때문이었어요. 이제 고른 굵기 그대로 그려지고, PDF에도 화면과 같은 굵기로 들어가요.",
                        "Strokes made with the Mac’s thinnest pen (1.5 pt) vanished when you let go, and the 3 pt pen drew 2 pt: PencilKit reads a pen point’s size differently from its width. Strokes now draw at the width you picked, and the PDF gets the width the page shows."
                    )
                ),
                Entry(
                    Text2("빈 곳에서 지어낸 수식", "Formulas Made Up From Nothing"),
                    Text2(
                        "올가미가 빈 곳을 잡으면 모델이 없는 수식을 지어낼 수 있었어요. 이제 빈 그림은 읽지 않고, 읽을 글이 없다고 말해요.",
                        "A lasso round empty paper could make a model invent a formula. An empty picture is no longer read, and the lasso says there is nothing to read."
                    )
                ),
            ]
        ),
        Release(
            version: "0.9.22",
            date: Text2("2026년 10월", "October 2026"),
            note: Text2(
                "슬라이드처럼 수식 앞에 이름표가 붙은 줄도, 두 단 논문에서 옆 단과 높이가 조금 어긋난 줄도 수식을 온전히 복사해요.",
                "Formulas copy whole on lines with a label in front, as on slides, and on lines that sit a little off the other column's."
            ),
            added: [],
            fixed: [
                Entry(
                    Text2("이름표가 붙은 수식", "Formulas With a Label"),
                    Text2(
                        "«MC : ∑ⁿᵢ₌₁ (…)²»처럼 수식 앞에 낱말이 있으면 ∑ 위아래의 n과 i=1이 따로 떨어져 나왔어요. 이제 ∑에 붙은 채로 복사되고, 번호 (1)은 같은 줄에 남아요.",
                        "When a word stood before a formula, as in “MC : ∑ⁿᵢ₌₁ (…)²”, the n and i=1 over and under the sum came out on lines of their own. They now stay with the sum, and the number (1) stays on its line."
                    )
                ),
                Entry(
                    Text2("글꼴이 밝힌 기울임", "Slant the Font Declares"),
                    Text2(
                        "이름에 Italic이 없는 기울인 글꼴(URW Gothic의 BookObli 같은)의 변수가 \\mathrm으로 똑바로 나왔어요. 이제 글꼴이 스스로 밝힌 기울기를 읽어요.",
                        "Variables in a slanted font whose name doesn’t say Italic, such as URW Gothic’s BookObli, came out upright as \\mathrm. The font’s own slant now decides."
                    )
                ),
                Entry(
                    Text2("두 단 논문의 수식", "Formulas in Two-Column Papers"),
                    Text2(
                        "옆 단의 줄과 높이가 조금 어긋난 줄에서 분수, ∑의 극한, 큰 괄호가 떨어져 나가 다른 줄에 붙었어요. 이제 줄마다 제 높이와 제 단에서 읽어요.",
                        "On a line set a few points off the other column’s line, fractions, the limits of a sum and big brackets broke away and joined another line. Each line now reads from its own baseline, in its own column."
                    )
                ),
                Entry(
                    Text2("기울인 제목과 참고문헌", "Italic Headings and References"),
                    Text2(
                        "본문 이탤릭으로 변수를 쓰는 논문에서 기울인 소제목이나 학회 이름이 수식으로 복사됐어요. 세 글자 이상 이어진 이탤릭은 이제 낱말로 읽어요.",
                        "In papers that set their variables in the text italic, italic headings and conference names copied as formulas. Three or more italic letters in a row now read as a word."
                    )
                ),
                Entry(
                    Text2("굵은 글자와 괄호", "Bold Letters and Brackets"),
                    Text2(
                        "굵은 글자 옆의 괄호까지 굵게 감싸서 \\mathbf{TD(}\\lambda)처럼 짝이 어긋났어요. 이제 괄호와 쉼표는 \\mathbf 밖에 두고, 86.35나 CIFAR-10은 한 덩어리로 둬요.",
                        "A bracket beside bold letters went inside the bold too, and pairs came apart as in \\mathbf{TD(}\\lambda). Brackets and commas now stay outside \\mathbf, and 86.35 or CIFAR-10 stays whole."
                    )
                ),
                Entry(
                    Text2("보이지 않는 글자", "Invisible Text"),
                    Text2(
                        "스캔한 쪽이나 손글씨 노트에 OCR이 깔아 둔 보이지 않는 글자를 수식으로 읽어서 엉뚱한 식이 나왔어요. 이제 그런 글자는 건너뛰고, 올가미는 쪽의 그림에서 읽어요.",
                        "On scanned pages and handwritten notes, the invisible text an OCR layer puts under the ink was read as formulas, and wrong ones came out. That text is now skipped, and the lasso reads the page’s picture instead."
                    )
                ),
            ]
        ),
        Release(
            version: "0.9.21",
            date: Text2("2026년 10월", "October 2026"),
            note: Text2(
                "올가미가 잡은 수식은 글자 자체가 강조색으로 물들고, 올가미가 켜져 있다는 것이 보이고, 슬라이드의 산세리프 수식도 읽혀요.",
                "The letters the lasso catches turn the accent colour, the lasso shows when it is on, and the sans-serif formulas of slides read too."
            ),
            added: [
                Entry(
                    Text2("글자가 물드는 올가미", "A Lasso That Colours the Letters"),
                    Text2(
                        "잡은 수식을 상자로 두르지 않고, 그 수식의 글자만 강조색으로 물들여요. 바로 앞의 «Targets:»는 검은색 그대로라서, 복사될 글자가 정확히 어디까지인지 보여요.",
                        "Instead of a box round the formula, its letters turn the accent colour — and only its letters: the “Targets:” right before it stays black, so you see exactly what will be copied."
                    ),
                    action: .lasso
                ),
                Entry(
                    Text2("올가미가 켜진 것이 보여요", "The Lasso Shows It Is On"),
                    Text2(
                        "⌥⌘L로 켜면 커서가 십자가 되고, 쪽 위에 «수식 올가미» 띠가 뜨고, 제목 줄의 올가미 단추가 켜져요. Esc로 끝내요.",
                        "Turn it on with ⌥⌘L and the cursor becomes a crosshair, a “Formula Lasso” strip appears over the page and the lasso button in the title row lights up. Esc puts it away."
                    )
                ),
            ],
            fixed: [
                Entry(
                    Text2("여백을 자른 PDF의 수식", "Formulas in Cropped PDFs"),
                    Text2(
                        "쪽의 여백을 잘라 둔 PDF에서 ⇧⌘C와 ⌘L이 엉뚱한 줄을 읽어 낱말이 잘려 나왔어요. 이제 자른 쪽에서도 고른 그대로 읽어요.",
                        "In a PDF whose pages were cropped, ⇧⌘C and ⌘L read lines a little off and words came out cut short. They now read what you selected."
                    )
                ),
                Entry(
                    Text2("슬라이드의 수식", "Formulas on Slides"),
                    Text2(
                        "Beamer 슬라이드처럼 산세리프로 짠 수식(cmbright, sansmath, Fira Math, newtxsf, arev)이 글이 아니라 수식으로 읽혀요. 전에는 y_t가 «yt»로, max가 \\mathsf{max}로 나왔어요. 글머리표 줄은 목록 항목이 돼요.",
                        "Formulas set in a sans face — Beamer slides, cmbright, sansmath, Fira Math, newtxsf, arev — read as formulas rather than words. y_t used to come out as “yt” and max as \\mathsf{max}. Bulleted lines become list items."
                    )
                ),
            ]
        ),
        Release(
            version: "0.9.20",
            date: Text2("2026년 10월", "October 2026"),
            note: Text2(
                "노트에서 기호가 색으로 보이고, 괄호와 $가 짝으로 들어오고, 선택하면 굵게·기울임 단추가 뜨고, «-- »가 토글이 돼요.",
                "Notes colour their syntax, pair brackets and dollars as you type, offer bold and italic over a selection, and fold with a toggle."
            ),
            added: [
                Entry(
                    Text2("수식 올가미", "Formula Lasso"),
                    Text2(
                        "⌥⌘L로 올가미를 켜고 수식 위에 사각형을 그리면 그 수식에 딱 맞게 잡혀요. 그대로 ⇧⌘C면 LaTeX으로 복사되고, ⌘L이면 노트에 들어가요. 표 안이나 드래그가 엇나가는 PDF에서도 되고, 스캔한 쪽이나 그림으로 넣은 수식은 이 컴퓨터에서 그림을 읽어 LaTeX으로 만들어요.",
                        "Turn on the lasso with ⌥⌘L and draw a rectangle over a formula: it snaps to the formula. ⇧⌘C then copies it as LaTeX and ⌘L quotes it in the note — inside tables too, and in PDFs where a drag goes astray. A scanned page or a formula pasted as a picture is read off the picture, on this computer."
                    ),
                    action: .lasso
                ),
                Entry(
                    Text2("기호의 색", "Syntax in Colour"),
                    Text2(
                        "쓰고 있는 줄에서 $와 **, [[ 같은 기능이 있는 글자가 강조색으로 보여요. 제목의 #과 인용의 >도 그 줄에서는 보이고 고칠 수 있어요.",
                        "On the line you are typing, the characters that do something — $, **, [[ — show in the accent colour. A heading’s # and a quotation’s > show there too, and can be changed."
                    )
                ),
                Entry(
                    Text2("자동 짝", "Pairs as You Type"),
                    Text2(
                        "괄호, 따옴표, $, 백틱, *를 치면 짝이 함께 들어오고 캐럿은 그 사이에 서요. 닫는 기호를 치면 건너뛰고, 빈 짝 사이에서 Backspace를 치면 둘 다 지워져요.",
                        "Brackets, quotes, $, backticks and * bring their partner along, with the caret between. Typing the closer steps over it; Backspace between an empty pair removes both."
                    )
                ),
                Entry(
                    Text2("선택 위의 단추", "Buttons Over a Selection"),
                    Text2(
                        "글을 선택하면 그 위에 굵게·기울임·코드·수식 단추가 떠요. ⌘B, ⌘I, ⌘E, ⌘⇧M과 같은 일을 해요.",
                        "Select some words and bold, italic, code and math buttons appear over them — the same as ⌘B, ⌘I, ⌘E and ⌘⇧M."
                    )
                ),
                Entry(
                    Text2("토글", "Toggles"),
                    Text2(
                        "줄 머리에 «-- »를 치면 토글이 돼요. ▾를 누르면 들여 쓴 자식 줄이 접히고, 파일에는 «+ » 목록으로 남아 다른 앱에서도 읽혀요.",
                        "Type “-- ” at the start of a line for a toggle. Click ▾ to fold the indented lines under it; the file keeps a “+ ” list, which every other app reads."
                    )
                ),
            ],
            fixed: [
                Entry(
                    Text2("한글 자판의 ⌘B", "⌘B on a Korean Keyboard"),
                    Text2(
                        "두벌식이 켜져 있어도 ⌘B·⌘I·⌘E가 들어요. 전에는 B 키가 «ㅠ»로 읽혀 아무 일도 안 했어요.",
                        "⌘B, ⌘I and ⌘E work with a Korean keyboard layout. The B key used to read as “ㅠ” and nothing happened."
                    )
                ),
                Entry(
                    Text2("줄 머리로 가기", "Home on a List Line"),
                    Text2(
                        "⌘←와 ⌘⇧←가 글머리표 뒤의 글 시작에 먼저 서고, 한 번 더 누르면 줄의 맨 앞으로 가요 — Notion과 Obsidian처럼.",
                        "⌘← and ⌘⇧← stop after the bullet first, and at the very start of the line on a second press — as in Notion and Obsidian."
                    )
                ),
            ]
        ),
        Release(
            version: "0.9.19",
            date: Text2("2026년 10월", "October 2026"),
            note: Text2(
                "제목과 인용도 쓰는 줄에서 그대로 조판돼요. Ultracopy는 그림으로 그린 분수 막대를 읽고, 표의 줄은 글로, 캡션의 둘째 줄은 제 줄로 복사해요.",
                "A heading stays a heading and a quotation keeps its bar on the line you are typing. Ultracopy reads a fraction bar drawn as a picture, copies a table's rows as text, and keeps a caption's second line on its own line."
            ),
            added: [
                Entry(
                    Text2("캐럿 줄의 제목과 인용", "Headings and Quotations Under the Caret"),
                    Text2(
                        "제목과 인용도 쓰는 줄에서 그대로 조판돼요. «#»과 «>»는 보이지 않아요. 글머리에서 Backspace를 치면 보통 글로 돌아와요.",
                        "A heading stays set as one and a quotation keeps its bar on the line you are typing; the “#” and “>” stay out of sight. Backspace at the start of the words turns the line back into text."
                    )
                ),
            ],
            fixed: [
                Entry(
                    Text2("줄 위의 분수", "Fractions on the Line"),
                    Text2(
                        "첨자가 달린 글자 바로 뒤에 선 ½ 같은 작은 분수를 분수로 읽어요. 전에는 분자가 위첨자, 분모가 아래첨자로 갈려 ∇^{1}_{ω 2}처럼 나왔어요.",
                        "A small fraction such as ½ right after a letter with a subscript reads as a fraction. Its numerator used to go up as a superscript and its denominator down as a subscript — ∇^{1}_{ω 2}."
                    )
                ),
                Entry(
                    Text2("그림으로 그린 분수 막대", "Fraction Bars Drawn as Pictures"),
                    Text2(
                        "HTML에서 변환한 PDF가 분수 막대를 곡선이나 1픽셀 그림으로 그려도 분수로 읽어요. 전에는 ∂²ℓ/∂θ²의 분자와 분모가 한 줄로 이어졌어요.",
                        "A fraction bar drawn as a curve or as a one-pixel image — the way a PDF converted from HTML draws one — reads as a fraction. ∂²ℓ/∂θ² used to come back as one line."
                    )
                ),
                Entry(
                    Text2("표의 줄", "Rows of a Table"),
                    Text2(
                        "표의 줄은 수식이 아니라 글로, 한 줄에 한 줄씩 복사해요. 한 칸에만 글자 간격을 준 표에서 «Retraining»이 글자마다 한 칸씩 떨어져 나오던 것도 고쳤어요.",
                        "A table's rows copy as text, one row to a line, not as a formula. In a table that letter-spaced one cell, “Retraining” used to come out a letter per column."
                    )
                ),
                Entry(
                    Text2("밑괄호와 윗괄호", "Underbraces and Overbraces"),
                    Text2(
                        "\\underbrace와 \\overbrace를 이름표째 읽어요. 전에는 이름표가 분모가 되거나 글자 하나씩 첨자로 흩어졌어요 — 이제 ∂²ℓ/∂θ² 밑의 «=: G_t»도, 분자 위의 «likelihood»·«prior»도 제자리예요. 두 줄로 짠 이름표는 두 줄 그대로예요.",
                        "An \\underbrace or \\overbrace reads with its label. The label used to become a denominator or scatter into subscripts letter by letter; “=: G_t” under a Hessian and “likelihood” and “prior” over a numerator now stand where they were set. A label set in two lines keeps its two lines."
                    )
                ),
                Entry(
                    Text2("캡션과 각주", "Captions and Footnotes"),
                    Text2(
                        "작은 글자로 조판한 캡션과 각주의 둘째 줄이 첫 줄의 첨자로 들어가지 않아요. 전에는 «Figure 2.»의 글자 사이사이에 다음 줄의 글자가 끼어 나왔어요.",
                        "The second line of a caption or footnote set in small type no longer becomes the first line's subscripts; the words of the next line used to come out between the letters of “Figure 2.”."
                    )
                ),
            ]
        ),
        Release(
            version: "0.9.18",
            date: Text2("2026년 10월", "October 2026"),
            note: Text2(
                "노트가 Notion처럼 움직여요. 글머리표가 글을 쓰는 줄에서도 그대로 있고, ⌘B·⌘I로 굵게·기울임을 넣고, 고른 글 위에 괄호를 치면 감싸요. 노트를 PDF로 내보내요. Ultracopy는 벤치의 수식 6,060개를 모두 맞혀요.",
                "Notes edit the way Notion's do: a bullet stays put on the line you are typing, ⌘B and ⌘I set bold and italic, and a bracket typed over a selection wraps it. A note exports as a PDF. Ultracopy reads all 6,060 formulas on its bench."
            ),
            added: [
                Entry(
                    Text2("PDF로 내보내기", "Export as PDF"),
                    Text2(
                        "노트의 ⋯ 메뉴에서 PDF로 내보내요. 제목, 글머리표, 인용, 수식, 표가 편집기에서 보이는 대로 A4 쪽에 실리고, 쪽마다 번호가 붙어요.",
                        "The note's ⋯ menu exports it as a PDF: headings, bullets, quotations, formulas and tables as the editor shows them, on A4 pages with page numbers."
                    )
                ),
                Entry(
                    Text2("Notion처럼 쓰는 노트", "Notes That Edit Like Notion"),
                    Text2(
                        "글머리표가 글을 쓰는 줄에서도 그대로 보여요. 전에는 캐럿이 오면 «- »로 돌아갔어요. 안쪽 목록은 •, ◦, ▪와 1., a., i.로 깊이를 보여요. 빈 항목에서 Enter를 치면 한 단계 바깥으로 나오고, 항목 첫머리에서 Backspace를 치면 글로 돌아가요. «[] »를 치면 할 일이 돼요.",
                        "A bullet stays a bullet on the line you are typing; it used to turn back into “- ” when the caret arrived. Nested lists show their depth with •, ◦, ▪ and 1., a., i. Return on an empty item steps out a level, Backspace at the start of an item turns it back into text, and “[] ” makes a to-do."
                    )
                ),
                Entry(
                    Text2("⌘B, ⌘I, ⌘E", "⌘B, ⌘I, ⌘E"),
                    Text2(
                        "고른 글을 굵게, 기울임, 코드로 바꿔요. 한 번 더 누르면 돌아와요. 고른 글 위에 (, [, \", *, $ 같은 글자를 치면 그 글자로 감싸요.",
                        "Set the selection bold, italic or as code, and press again to take it off. Type (, [, \", * or $ over a selection to wrap it."
                    )
                ),
            ],
            fixed: [
                Entry(
                    Text2("모든 글꼴의 지수 속 ∑", "Sums in Exponents, in Every Font"),
                    Text2(
                        "STIX, Fourier, Palatino, Libertine, 9pt Times로 조판한 논문에서도 e의 지수 속 ∑와 \\big|를 지수 안에 남겨요. 전에는 지수가 \\big| 앞에서 끝났어요. 수식 162개를 글꼴 스무 가지로 조판한 벤치 6,060개를 모두 맞혀요.",
                        "In papers set in STIX, Fourier, Palatino, Libertine and 9-point Times too, a ∑ or \\big| inside an exponent stays in the exponent. The exponent used to end before the \\big|. Ultracopy now reads all 6,060 readings on its bench of 162 formulas in twenty typesettings."
                    )
                ),
                Entry(
                    Text2("분수의 분모", "Denominators"),
                    Text2(
                        "분수 바로 뒤 ∑의 넓은 첨자가 분모로 들어가지 않아요. 전에는 1/N_t가 1/N_{tτ}로 나왔어요. 밑줄 괄호(\\underbrace)의 가로줄을 분수 막대로 읽지 않아요.",
                        "A wide limit under the ∑ after a fraction no longer gets into the denominator; 1/N_t used to come back as 1/N_{tτ}. The rule of an \\underbrace is no longer read as a fraction bar."
                    )
                ),
                Entry(
                    Text2("그림과 캡션", "Figures and Captions"),
                    Text2(
                        "그림 속 글자가 캡션 줄에 섞여 들어오지 않아요. 전에는 «tion»과 «I(Z;X)»가 한 글자씩 번갈아 나왔어요. 넓은 \\widehat은 그 아래 글자를 모두 덮어요. 읽지 못한 글자가 빈 첨자 ^{}로 나오지 않아요.",
                        "Words from a figure no longer get mixed into a caption's line; “tion” and “I(Z;X)” used to come out letter by letter. A wide \\widehat covers all the letters under it, and a glyph Paper Time cannot read no longer comes back as an empty ^{}."
                    )
                ),
            ]
        ),
        Release(
            version: "0.9.17",
            date: Text2("2026년 9월", "September 2026"),
            note: Text2(
                "Ultracopy가 수식을 논문에 적힌 모양 그대로 옮겨요. 기호 위의 글자, 괄호 크기, 여러 줄 수식의 정렬까지요. 복사한 글도 페이지처럼 줄을 바꿔요.",
                "Ultracopy writes formulas the way the paper sets them: labels over signs, bracket sizes, and the alignment of multi-line formulas. The copied text breaks lines where the page does."
            ),
            added: [],
            fixed: [
                Entry(
                    Text2("기호 위아래의 글자", "Labels Over and Under Signs"),
                    Text2(
                        "∼ 위의 iid처럼 기호 위나 아래에 쓴 글자를 \\overset과 \\underset으로 옮겨요. 전에는 앞 글자의 첨자로 읽어서 ℓ ∼를 \\ell^i\\sim^{nd}로 옮겼어요. 글자를 단 화살표는 \\xrightarrow로, 조각으로 그린 ⟶, ⟺, ↦는 기호 하나로 읽어요.",
                        "A label over or under a sign, like iid over ∼, comes back as \\overset or \\underset. It used to be read as scripts, so ℓ ∼ became \\ell^i\\sim^{nd}. An arrow with a label is \\xrightarrow, and long arrows drawn in pieces, like ⟶ and ⟺, are one symbol."
                    )
                ),
                Entry(
                    Text2("여러 줄 수식", "Multi-Line Formulas"),
                    Text2(
                        "왼쪽 끝을 맞춘 줄들은 aligned 하나로, 가운데를 맞춘 줄들은 gathered 하나로 옮겨요. 줄마다 첨자 달린 ∑이 있어 줄 사이가 넓은 유도식도 aligned 하나로 옮겨요. 줄 사이 오른쪽에 선 식 번호는 그 수식 전체의 \\tag로 달아요.",
                        "Lines that start together become one aligned formula, and centered lines one gathered formula. So do derivations whose lines stand apart to make room for the limits of their sums. An equation number set between the lines tags the whole formula."
                    )
                ),
                Entry(
                    Text2("합과 곱의 첨자", "Limits of Sums and Products"),
                    Text2(
                        "∏ 아래 두 줄로 쓴 첨자를 \\substack으로 옮겨요. 나란히 선 ∑∏는 첨자를 제 기호 밑에서만 가져가요. 줄 사이가 촘촘한 유도식에서도 ∑의 첨자는 제 줄에 붙어요. 전에는 두 줄이 섞여 ii=∉sS처럼 나오거나, 첨자만 따로 한 줄이 됐어요. arg min 아래의 w∈W처럼 옆 기호의 첨자는 ∑가 가져가지 않아요. 문장 속 \\max 첨자의 ≠도 이제 =로 바뀌지 않아요.",
                        "Two rows of limits under a ∏ come back as \\substack. Signs side by side each take only the limits under them, and in a derivation set tight, the limits of each ∑ stay on its line. The two rows used to mix into ii=∉sS, or the limits came back as a line of their own. A ∑ no longer takes the limit of the name beside it, like the w∈W under arg min. A ≠ in the subscript of \\max in a sentence no longer turns into =."
                    )
                ),
                Entry(
                    Text2("지수 속의 ∑", "Sums in Exponents"),
                    Text2(
                        "e의 지수 안에 든 ∑와 √, \\big|도 지수의 일부로 옮겨요. 전에는 지수가 ∑ 앞에서 끝나서 e^-\\sum^{…}처럼 나왔어요.",
                        "A ∑, √ or \\big| inside an exponent stays in the exponent. The exponent used to end at the ∑ and came out as e^-\\sum^{…}."
                    )
                ),
                Entry(
                    Text2("칠판 굵은 글씨", "Blackboard Bold"),
                    Text2(
                        "윤곽선 없이 그림으로 들어간 글꼴의 ℙ, 𝕀, 𝟙도 \\mathbb로 읽어요. 글자 모양을 보고 알아내요. 전에는 \\mathrm{P}로 읽었고, 그 뒤의 수식이 문장으로 흩어지기도 했어요.",
                        "ℙ, 𝕀 and 𝟙 from a font stored as pictures come back as \\mathbb. Paper Time tells from the shapes of the letters. They used to come back as \\mathrm{P}, and sometimes broke up the formula after them."
                    )
                ),
                Entry(
                    Text2("괄호의 크기", "Bracket Sizes"),
                    Text2(
                        "\\biggl( 같은 큰 괄호와 조각을 쌓은 긴 막대를 페이지에 그려진 크기 그대로 옮겨요. STIX와 OpenType 글꼴의 긴 막대도 막대 하나로 읽어요. 두 단 논문에서 조각으로 그린 큰 괄호도 이제 괄호 하나로 읽어요. 전에는 윗조각이 옆 단의 줄로 떨어져 나가 «() ()»만 한 줄로 따로 나왔어요.",
                        "Big brackets like \\biggl( and tall bars built from pieces keep the size the page draws them at. Tall bars in STIX and OpenType fonts are one bar too. In a two-column paper, a tall bracket drawn in pieces is one bracket. Its top used to go to the line across the gutter and come back on its own, as “() ()”."
                    )
                ),
                Entry(
                    Text2("식 속의 이름", "Names in Formulas"),
                    Text2(
                        "Laplace(…), Exp(1)처럼 괄호 바로 앞의 이름은 수식에 그대로 남아요. Yᵢ’s의 ’s는 문장으로 돌려보내요.",
                        "A name right before its bracket, like Laplace(…) or Exp(1), stays in the formula. The ’s of Yᵢ’s goes back to the sentence."
                    )
                ),
                Entry(
                    Text2("Ultracopy의 줄 바꿈", "Line Breaks in Ultracopy"),
                    Text2(
                        "따로 선 수식은 제 줄에 오고, 여러 줄 수식은 한 줄에 한 행씩 와요. 새 문단은 빈 줄 뒤에서 시작해요. 전에는 전부 한 줄에 붙었어요.",
                        "A displayed formula gets a line of its own, and a multi-line one gets a line per row. A new paragraph starts after a blank line. Everything used to arrive on one line."
                    )
                ),
            ]
        ),
        Release(
            version: "0.9.16",
            date: Text2("2026년 9월", "September 2026"),
            note: Text2(
                "업데이트가 어디까지 왔는지 막대와 숫자로 보여줘요. 이번 업데이트만은, 맥에서 «설치하는 중»이 끝나지 않으면 «나중에»를 누르고 Paper Time을 꺼 주세요. 끄면 설치가 끝나요.",
                "Updates show their progress as they download and install. This time only: if a Mac stays at Installing, choose Later and quit Paper Time to finish."
            ),
            added: [],
            fixed: [
                Entry(
                    Text2("업데이트의 진행 상황", "Update Progress"),
                    Text2(
                        "새 버전을 내려받는 동안 몇 MB 중 몇 MB를 받았는지 막대와 퍼센트로 보여줘요. 설치를 준비할 때도 막대가 움직여요. 윈도우는 설치 창을 띄워 진행 상황을 보여주고, 끝나면 Paper Time을 다시 열어요.",
                        "While a new version downloads, a bar shows how much has come, in megabytes and percent. It keeps moving while the update gets ready to install. On Windows the installer shows its own progress, then opens Paper Time again."
                    )
                ),
                Entry(
                    Text2("맥의 «지금 설치»", "Install Now on the Mac"),
                    Text2(
                        "업데이트 창의 «지금 설치»를 누르면 «설치하는 중»에서 더 나아가지 않았어요. 그 창이 떠 있는 동안에는 Paper Time이 꺼지지 않아서, 설치 도우미가 앱이 꺼지기만 기다렸어요. 이제는 창을 먼저 닫고 앱을 꺼요. 다른 창 때문에 꺼지지 않으면 «다시 시도»를 보여줘요.",
                        "Install Now in the update window stayed at Installing. Paper Time can't quit while that window is open, so the installer waited for a quit that never came. Now the window closes first, and if something else keeps Paper Time open, Try Again appears."
                    )
                ),
            ]
        ),
        Release(
            version: "0.9.15",
            date: Text2("2026년 9월", "September 2026"),
            note: Text2(
                "노트가 수식을 Overleaf처럼 조판해요 — align, cases, 행렬, 식 번호와 \\eqref까지요. Ultracopy는 첨자와 행렬, 여러 줄 수식을 제대로 읽어요.",
                "Notes set LaTeX the way Overleaf does — align, cases, matrices, equation numbers and \\eqref. Ultracopy reads scripts, matrices and multi-line formulas correctly."
            ),
            added: [
                Entry(
                    Text2("노트의 LaTeX 환경", "LaTeX Environments in Notes"),
                    Text2(
                        "노트에 \\begin{align}…\\end{align}을 논문의 원고처럼 적으면 노트가 그대로 조판해요. cases, pmatrix 같은 행렬, gather, multline, \\[…\\]와 \\(…\\)도 돼요. 번호는 노트 맨 위부터 세서 오른쪽 끝에 서고, \\label을 붙인 식은 글 속의 \\eqref{…}가 그 번호로 가리켜요. \\$는 수식이 아니라 달러예요. 윈도우·리눅스도 똑같이 보여요.",
                        "Write \\begin{align}…\\end{align} in a note the way a paper's source does, and the note sets it. cases, the matrices, gather, multline, \\[…\\] and \\(…\\) work too. Numbers count from the top of the note and stand at the right edge, and \\eqref{…} in a sentence points to the formula you labeled. \\$ is a dollar sign, not math. Windows and Linux show the same."
                    ),
                    demo: .noteEnvironments
                ),
            ],
            fixed: [
                Entry(
                    Text2("Ultracopy의 첨자와 구조", "Scripts and Structure in Ultracopy"),
                    Text2(
                        "Ultracopy가 아래첨자와 위첨자를 자주 놓쳤어요. 이제 첨자는 물론 분수, 근호, 합과 적분의 위아래, 악센트, 여러 줄에 걸쳐 정렬된 수식까지 읽어요. 줄마다 분수가 든 cases와 ⋮·⋱가 든 행렬도 제 모양대로 옮겨요. 번호가 붙은 식은 Overleaf에서 그대로 컴파일되는 equation이나 align으로 복사해요. 조판 방식 열아홉 가지로 만든 수식 5,035개 중 5,033개를 맞게 읽어요.",
                        "Ultracopy often missed subscripts and superscripts. It now reads them, and fractions, radicals, limits on sums and integrals, accents, and formulas aligned over several lines. Cases with a fraction on every line and matrices with ⋮ and ⋱ keep their shape. A numbered formula is copied as an equation or align that compiles in Overleaf. Of 5,035 test formulas set nineteen ways, it reads 5,033 right."
                    ),
                    action: .ultracopy
                ),
            ]
        ),
        Release(
            version: "0.9.14",
            date: Text2("2026년 9월", "September 2026"),
            note: Text2(
                "한마디를 보낼 때 닉네임을 적으면, 배포 페이지의 «함께 만드는 중»에 그 이름이 남아요.",
                "Leave a name when you send feedback, and it goes on the download page with everyone else building Paper Time."
            ),
            added: [
                Entry(
                    Text2("함께 만든 사람들의 이름", "Names on the Download Page"),
                    Text2(
                        "한마디를 보낼 때 닉네임을 적으면, 배포 페이지의 «함께 만드는 중»에 논문의 감사의 글처럼 그 이름이 남아요. 이름마다 형광펜이 그어지고, 먼저 알려 준 사람이 앞에 서요. 보낸 뒤 «보러 가기»를 누르면 방금 남은 이름을 바로 볼 수 있어요.",
                        "Leave a name when you send feedback, and it joins the Acknowledgments on the download page — every name highlighted, the first to write in first. After you send, See It opens the page at your name."
                    ),
                    action: .feedback,
                    demo: .together
                ),
            ],
            fixed: []
        ),
        Release(
            version: "0.9.13",
            date: Text2("2026년 9월", "September 2026"),
            note: Text2(
                "노트가 치는 동안 흔들리지 않아요. Word로 만든 논문의 수식과 구절도 제대로 읽고, 붙여 넣은 표는 표로 남아요.",
                "Notes stay still while you type. Formulas and passages from papers made in Word read correctly, and a pasted table stays a table."
            ),
            added: [
                Entry(
                    Text2("노트의 표", "Tables in Notes"),
                    Text2(
                        "ChatGPT나 Obsidian에서 복사한 표를 노트에 붙여 넣으면 Markdown 표가 돼요. 커서가 밖에 있으면 격자로 보이고, 표를 누르면 적은 그대로 고칠 수 있어요. 스프레드시트에서 복사한 칸도 표가 돼요.",
                        "A table copied from ChatGPT or Obsidian becomes a Markdown table when you paste it into a note. It shows as a grid while the cursor is elsewhere; click it to edit what's written. Cells copied from a spreadsheet become a table too."
                    )
                ),
            ],
            fixed: [
                Entry(
                    Text2("치는 동안 흔들리던 노트", "Notes Jumping as You Type"),
                    Text2(
                        "엔터를 치거나 줄을 지우면 노트가 위아래로 튀어서, 치던 줄이 화면 밖으로 나갔어요. 이제 노트가 길어도 제자리에 있어요.",
                        "Pressing Return or deleting a line made the note jump, pushing the line you were typing out of view. It now stays put, however long the note."
                    )
                ),
                Entry(
                    Text2("Word로 만든 논문의 수식", "Formulas in Papers Made in Word"),
                    Text2(
                        "MDPI처럼 Word로 만든 논문에서 Ultracopy가 수식 대신 알아볼 수 없는 글자를 복사했어요. 이제 CO₂(Vᵢ)처럼 아래첨자까지 읽어요. 파일에 기호가 적혀 있지 않은 수식은 빼고, 뺐다고 알려줘요.",
                        "In papers made in Word, such as MDPI's, Ultracopy copied unreadable characters instead of formulas. It now reads them, subscripts and all, like CO₂(Vᵢ). A formula whose symbols the file doesn't record is left out, and you're told."
                    )
                ),
                Entry(
                    Text2("다른 줄을 가져오던 ⌘L", "⌘L Quoting the Wrong Line"),
                    Text2(
                        "Word로 만든 논문에서 ⌘L이 고른 글 대신 윗줄의 글을 노트에 넣었어요. 이제 고른 글을 넣어요.",
                        "In papers made in Word, ⌘L put text from the line above into the note instead of what you selected. It now quotes your selection."
                    )
                ),
            ]
        ),
        Release(
            version: "0.9.12",
            date: Text2("2026년 9월", "September 2026"),
            note: Text2(
                "새 버전이 나오면 앱이 알려줘요. 맥과 윈도우는 누르면 설치까지 해요.",
                "Paper Time now tells you when a new version is out. On the Mac and on Windows, one click installs it."
            ),
            added: [
                Entry(
                    Text2("새 버전 알림", "Update Notices"),
                    Text2(
                        "앱을 켤 때, 그리고 하루에 한 번 배포 페이지에 새 버전이 있는지 물어봐요. 켤 때 찾으면 무엇이 바뀌었는지 보여주고, 쓰는 중에 찾으면 창 아래에 한 줄로 알려요. 그 줄의 «무엇이 바뀌었나요»를 누르면 같은 내용을 볼 수 있어요. 버전 하나를 건너뛸 수도 있고, 설정의 «정보»에서 끌 수도 있어요.",
                        "Paper Time asks the download page for a new version when it opens and once a day. Found at launch, it shows what changed. Found while you work, it says so in one line at the bottom of the window, and What's New shows the rest. You can skip a version, or turn checking off in Settings › About."
                    )
                ),
                Entry(
                    Text2("누르면 설치", "One-Click Updates"),
                    Text2(
                        "맥과 윈도우는 새 버전을 뒤에서 미리 받아 둬요. «지금 설치»를 누르면 설치하고 다시 켜요. «나중에»를 누르면 다음에 앱을 끌 때 설치해요. 받은 파일은 서명을 확인한 뒤에만 설치해요. 리눅스에서는 버튼이 배포 페이지를 열어요.",
                        "On the Mac and on Windows, the new version downloads in the background. Install Now installs it and opens the app again. Later installs it the next time you quit. The download is checked against its signature before anything is installed. On Linux, the button opens the download page."
                    )
                ),
            ],
            fixed: []
        ),
        Release(
            version: "0.9.11",
            date: Text2("2026년 9월", "September 2026"),
            note: Text2(
                "윈도우·리눅스가 맥과 같은 방식으로 일해요. 서지를 찾고, 노트를 쓰는 동안 조판하고, 맥에서 쓴 노트가 보여요.",
                "Windows and Linux now work the way the Mac does. They look up metadata, set notes as you type, and show the notes you wrote on the Mac."
            ),
            added: [
                Entry(
                    Text2("윈도우·리눅스의 슬립박스", "The Slip-Box on Windows and Linux"),
                    Text2(
                        "윈도우·리눅스가 이제 맥과 같은 노트 파일을 읽고 써요. 논문에 쓴 노트는 그 논문의 폴더에, 논문 없는 노트는 따로 둔 폴더에 있어요. Notes 탭에 그 논문의 노트가 줄로 서고, 옆 목록의 «노트»가 슬립박스 전체를 열어요 — 찾기, 태그, 지도와 초안, 노트 사이의 [[링크]]까지요. 맥에서 고른 노트 파일이 바이트까지 같아서 클라우드 폴더에서 서로 겹쳐 쓰지 않아요. 전에 Notes 탭에 적은 글은 정보 탭의 «메모»에 그대로 있어요.",
                        "Windows and Linux now read and write the same note files as the Mac. A note about a paper lives in that paper's folder; a note about no paper in a folder of its own. The Notes tab lists the notes on the paper you are reading, and Notes in the sidebar opens the whole slip-box: search, tags, maps and drafts, and the [[links]] between notes. The files are the Mac's byte for byte, so a cloud folder never sees the two builds write over each other. What you typed in the old Notes tab is in the Info tab's Note field, as it was."
                    )
                ),
                Entry(
                    Text2("윈도우·리눅스의 서지 찾기", "Metadata Lookup on Windows and Linux"),
                    Text2(
                        "윈도우·리눅스도 들여온 논문의 서지를 doi.org, Crossref, OpenAlex, arXiv에서 찾아요. 맥과 똑같이 찾고 똑같이 판단해서, 같은 논문이면 두 컴퓨터가 같은 기록을 써요. 책이나 일반 문서는 밖에 묻지 않아요. 찾는 동안 목록 줄에 진행 표시가 돌고, «빠진 서지 채우기»로 확인 안 된 논문을 한 번에 다시 찾을 수 있어요. 설정의 «서지»에서 끌 수 있어요.",
                        "Windows and Linux now look up imported papers at doi.org, Crossref, OpenAlex and arXiv. They search and decide the way the Mac does, so the same paper gets the same record on both computers. Books and documents are never sent out. A row shows a spinner while its paper is looked up, and Resolve Missing Metadata looks up every paper not yet confirmed. Settings › Metadata turns it off."
                    )
                ),
                Entry(
                    Text2("윈도우·리눅스의 노트 조판", "Notes Set as You Type on Windows and Linux"),
                    Text2(
                        "윈도우·리눅스도 노트를 쓰는 동안 조판해요. 제목은 크게, 목록은 들여서, 인용은 세로줄과 함께, 수식은 조판된 채로 보여요. 논문의 구절은 칩이 되고, 누르면 그 자리로 가요. 커서가 있는 줄만 적은 그대로 보여요. 파일은 여전히 Markdown이에요.",
                        "Notes on Windows and Linux are now set as you type: headings large, lists indented, quotations with their bar, formulas typeset. A passage from a paper becomes a chip that takes you back to it. Only the line with the cursor shows what you typed. The file is still Markdown."
                    )
                ),
                Entry(
                    Text2("윈도우·리눅스의 Ultracopy", "Ultracopy on Windows and Linux"),
                    Text2(
                        "윈도우·리눅스에서도 고른 글을 수식째 LaTeX로 복사해요(Ctrl+Shift+C). 노트에 구절을 넣으면 제목은 제목으로, 번호 붙은 수식은 제 줄에 들어가요. 맥과 같은 방식으로 쪽의 글자를 읽어요.",
                        "Windows and Linux now copy a selection with its formulas as LaTeX (Ctrl+Shift+C). A passage linked into a note keeps its shape: a heading stays a heading, and a numbered equation sits on its own line. The page is read the same way the Mac reads it."
                    )
                ),
                Entry(
                    Text2("윈도우·리눅스의 설정과 단축키", "Settings and Shortcuts on Windows and Linux"),
                    Text2(
                        "윈도우·리눅스의 설정이 맥처럼 쪽으로 나뉘어요. 단축키는 원하는 키로 바꿀 수 있고, 누른 키로 찾을 수도 있어요. 새 버전을 처음 열면 새로운 기능을 한 번 보여줘요. 펜과 형광펜도 제 색과 굵기를 기억하고, 형광펜을 글자 위에 그으면 표시가 돼요.",
                        "Settings on Windows and Linux are now pages, as on the Mac. You can change any shortcut, and find one by pressing its keys. A new version shows what's new the first time it opens. The pen and highlighter keep their own colors and widths, and a highlighter stroke over words becomes a mark."
                    )
                ),
            ],
            fixed: [
                Entry(
                    Text2("다른 논문의 수식", "Formulas from Another Paper"),
                    Text2(
                        "논문을 여러 편 연 뒤 구절을 노트에 넣으면 가끔 다른 논문의 수식이 들어갔어요. 이제 늘 고른 쪽의 글자를 읽어요.",
                        "After several papers had been open, linking a passage into a note could bring in a formula from a different paper. It now always reads the page you selected on."
                    )
                ),
                Entry(
                    Text2("⌘L이 이어 쓰는 노트", "The Note ⌘L Continues"),
                    Text2(
                        "노트가 열려 있지 않을 때 ⌘L이 그 논문의 가장 오래된 노트에 구절을 넣었어요. 이제 가장 최근에 고친 노트에 넣어요.",
                        "With no note open, ⌘L added the passage to the paper's oldest note. It now adds it to the note you edited last."
                    )
                ),
                Entry(
                    Text2("옮긴 뒤 남던 빈 묶음", "Empty Groups Left Behind"),
                    Text2(
                        "그린 것을 다른 쪽으로 옮기면 비어 버린 묶음이 원래 쪽에 남았어요. 이제 함께 사라져요.",
                        "Moving drawings to another page left their emptied group behind. It now goes with them."
                    )
                ),
            ]
        ),
        Release(
            version: "0.9.10",
            date: Text2("2026년 9월", "September 2026"),
            note: Text2(
                "뜻으로 찾기가 노트도 읽어요. 윈도우·리눅스에서도 저장이 논문 파일을 다시 쓰지 않아요.",
                "Search by meaning reads your notes too. On Windows and Linux, saving no longer rewrites the paper's file."
            ),
            added: [
                Entry(
                    Text2("윈도우·리눅스도 덧붙여 저장", "Appended saves on Windows and Linux"),
                    Text2(
                        "윈도우·리눅스에서도 표시를 저장할 때 논문 파일을 처음부터 다시 쓰지 않고 뒤에 덧붙여요. 원래 바이트는 그대로고, 맥과 서로 붙인 파일을 그대로 읽어요. 덧붙일 수 없는 파일이면 표시를 Paper Time 안에 두고 왜 그런지 말해요.",
                        "Saving marks on Windows and Linux appends them to the PDF instead of rewriting it. The original bytes stay, and files appended on the Mac and here read each other. A file that cannot take an appended revision keeps its marks in Paper Time and says why."
                    )
                ),
                Entry(
                    Text2("밤에 읽는 쪽", "Pages at Night"),
                    Text2(
                        "쪽 색조의 «어둡게»가 이제 쪽을 그냥 뒤집지 않아요. 글자는 밝아지고 색은 제 색을 지켜요. 사진과 그림은 인쇄된 그대로예요. 쪽의 흰 바탕은 창 바탕 속으로 사라져서 쪽의 테두리가 없어요. «유리»는 다크 모드에서도 창의 유리를 비춰요. «직접 고른 색»으로 바탕을 고를 수도 있어요 — 밝은 색은 세피아처럼, 어두운 색은 밤처럼 그려요. 윈도우·리눅스도 똑같아요.",
                        "Dimmed no longer turns the page into a negative. The words turn light and colors keep their hue, while photographs stay as printed. The paper's white fades into the window, so the page has no edge. In Dark Mode, Glass shows the window's glass through the page too. Custom Color lets you pick the ground: a pale color reads like sepia paper, a dark one like night. Windows and Linux work the same way."
                    ),
                    demo: .nightPage
                ),
                Entry(
                    Text2("노트도 뜻으로 찾기", "Notes, by Meaning"),
                    Text2(
                        "찾기(⌘K)의 «뜻이 비슷한 구절»에 노트의 구절도 서요. 논문에 적은 노트든 논문 없는 노트든, 그 낱말이 없어도 뜻이 가까우면 나와요. 줄에는 노트 이름과 «노트»가 붙고, 누르면 그 노트가 열리고 그 구절로 가요. 노트를 고치면 5초쯤 뒤에 조용히 다시 읽어요.",
                        "Similar in Meaning in Search Everything (⌘K) now includes your notes — the ones on a paper and the ones on their own — even when none of the words you typed is in them. A row names the note and says Note; press it and the note opens at that passage. An edited note is read again a few seconds after you stop typing."
                    )
                ),
            ],
            fixed: [
                Entry(
                    Text2("윈도우에서 덮어 설치가 멈추던 것", "Installing over an old version stopped on Windows"),
                    Text2(
                        "다른 드라이브에 깔린 이전 버전 위에 설치하면 «다음 파일을 열 수 없습니다»가 두 번 떴어요. 이전 버전이 막 지운 파일을 다른 프로그램이 아직 붙잡고 있었거든요. 이제 그 이름이 풀릴 때까지 기다렸다가 써요. 관리자만 쓸 수 있는 폴더를 고르면 설치하기 전에 그렇다고 알려요. 설치 프로그램이 C:에 남기던 250MB짜리 사본도 이제 지워요.",
                        "Installing over an earlier version on another drive stopped twice on “Error opening file for writing”: the old version had just deleted those files, and another program still held them. The installer now waits for the names to come free. The folder page says when a folder needs an administrator, before anything is installed, and the 250 MB copy of the installer left on C: is gone."
                    )
                ),
                Entry(
                    Text2("윈도우·리눅스에서 눌러도 안 되던 것들", "Commands that did nothing on Windows and Linux"),
                    Text2(
                        "Ctrl+N과 Ctrl+L은 «아직 이 빌드에 없어요»라고만 했고, «새 컬렉션…»은 아무 일도 안 했고, 설정의 «고르기…»는 폴더를 골라도 바뀌지 않았어요. 이제 새 노트가 열리고, 고른 구절이 맥과 같은 인용으로 노트에 들어가고, 컬렉션 이름을 묻고, 폴더가 바뀌어요. 창에 메뉴 막대가 없는 두 데스크톱을 위해 단축키는 설정과 단추의 설명에, 도움말은 ⋯ 메뉴에 있어요.",
                        "Ctrl+N and Ctrl+L said only that they were not in this build, New Collection… did nothing, and Choose… in Settings changed no folder. Now a new note opens, a selected passage lands in the note as the Mac's quotation, New Collection… asks for a name, and the folder changes. The window on those two desktops has no menu bar, so Settings lists every key, each button's tooltip names its own, and Help is in the ⋯ menu."
                    )
                ),
                Entry(
                    Text2("윈도우·리눅스에서 형광펜을 지울 수 있어요", "Take back a highlight on Windows and Linux"),
                    Text2(
                        "칠한 형광펜과 밑줄은 되돌릴 길이 없었어요. 이제 표시를 누르면 색을 바꾸거나, 노트를 달거나, 지울 수 있고, Ctrl+Z가 되돌려요. Marks 탭은 모든 표시를 맥처럼 종류별로 보여주고, 누르면 그 자리로 가요.",
                        "A highlight or an underline, once made, was there for good. Click a mark to change its color, write a note on it, or remove it; Ctrl+Z takes any of it back. The Marks tab lists every mark by kind, as on the Mac, and goes to one when you press it."
                    )
                ),
                Entry(
                    Text2("윈도우·리눅스의 두 번째 라이브러리", "A second library on Windows and Linux"),
                    Text2(
                        "두 번째로 연 폴더의 논문에 그린 펜 선이 첫 폴더에 들어가서 다시 열면 사라졌고, BibTeX 내보내기는 첫 폴더의 논문만 담았어요. 이제 무엇이든 그 논문이 있는 폴더에 쓰고, 내보내기는 모든 폴더를 봐요.",
                        "Pen strokes on a paper from a second library folder were saved into the first one and gone when the paper reopened, and Export BibTeX took only the first folder's papers. Everything is written beside its own paper now, and the export reads every folder."
                    )
                ),
                Entry(
                    Text2("윈도우·리눅스에서 논문 속 링크를 따라가요", "Links in a paper work on Windows and Linux"),
                    Text2(
                        "인용 번호도 그림 번호도 URL도 눌리지 않았어요. 이제 누르면 그리로 가고, 뒤로가 읽던 문장으로 돌아와요. ⇧⌘L의 차례, ⌘3의 두 쪽 보기, 맥에서 만든 스마트 컬렉션도 이제 맥과 같아요.",
                        "Citation numbers, figure references and URLs could not be clicked. They go where they point now, and Back returns to the sentence you left. The contents on ⇧⌘L, the two-page spread on ⌘3 and smart collections made on the Mac work as they do there."
                    )
                ),
            ]
        ),
        Release(
            version: "0.9.9",
            date: Text2("2026년 9월", "September 2026"),
            note: Text2(
                "찾기가 이제 뜻으로도 찾아요. 그리고 노트에 수식을 짧게 쳐도 돼요 — //는 분수가 되고, Tab을 누르면 다음 칸으로 가요.",
                "Search finds passages by what they mean now. And math goes into a note in shorthand: // becomes a fraction, and Tab moves on to the next field."
            ),
            added: [
                Entry(
                    Text2("뜻으로 찾기", "Search by Meaning"),
                    Text2(
                        "찾기(⌘K)에 «모델이 왜 잊는지»라고 치면, 그 낱말이 없는 구절도 찾아요. 논문마다 본문을 백 낱말쯤의 구절로 나눠 작은 언어 모델(all-MiniLM-L6-v2)로 벡터를 만들어 두고, 친 말과 가장 가까운 여덟 구절을 정확히 맞는 결과 아래 «뜻이 비슷한 구절»로 보여줘요. 누르면 그 구절로 가요. 준비는 라이브러리를 연 뒤 조용히 돼요 — 논문 하나가 1초쯤이고, 한 번 하면 파일이 바뀌지 않는 한 다시 안 해요. 모델은 이 맥에서만 돌아요. 설정 → 읽기에서 끌 수 있어요.",
                        "Type “why do models forget” into Search Everything (⌘K) and the passages that answer it come up even without those words in them. Each paper's text is cut into passages of about a hundred words and given a vector by a small language model (all-MiniLM-L6-v2); the eight closest to what you typed stand under the exact matches, as Similar in Meaning, and pressing one goes to that passage. The library is prepared quietly after it opens — about a second a paper, once, and not again while the file stays the same. The model runs on this Mac only. Turn it off in Settings, under Reading."
                    ),
                    demo: .meaning
                ),
                Entry(
                    Text2("저장해도 논문은 그대로", "Your paper's bytes stay as they were"),
                    Text2(
                        "표시를 저장할 때 논문 파일을 처음부터 다시 쓰지 않고, 표시만 뒤에 덧붙여요. 파일의 원래 바이트는 한 자도 바뀌지 않아요. 표시를 지우거나 같은 표시를 다시 저장해도 파일은 자라지 않고, 덧붙일 수 없는 파일이면 표시를 Paper Time 안에 두고 그렇다고 알려요.",
                        "Saving marks appends them to the PDF instead of rewriting it. Not one byte of the original changes. Removing a mark, or saving the same marks again, does not grow the file, and a file that cannot take an appended revision keeps its marks in Paper Time and says so."
                    )
                ),
                Entry(
                    Text2("빠른 검색", "Faster search"),
                    Text2(
                        "모두 찾기가 논문의 글을 한 번 읽어 두고 키를 칠 때마다 바로 답해요. 630편에 노트 1,000개가 있어도 한 글자에 20 ms 안이에요. 파일에 표시를 덧붙여도 다시 읽지 않아요.",
                        "Search Everything reads each paper's text once and answers on every keystroke. With 630 papers and 1,000 notes, a keystroke takes under 20 ms, and a paper you add marks to is not read again."
                    )
                ),
                Entry(
                    Text2("정렬선과 끌어서 복제", "Snapping and drag to duplicate"),
                    Text2(
                        "도형을 옮기면 다른 도형과 쪽의 변·가운데에 붙고, 붙은 동안 빨간 정렬선이 보여요. ⇧를 누르면 한 축으로만 움직이고, ⌥이나 ⌘를 누른 채 끌면 사본이 원래 자리에 남아요. 되돌리기 한 번이면 사본도 원래 자리도 돌아와요.",
                        "Moving a shape snaps it to the edges and centers of other shapes and of the page, with a red guide while it holds. Shift keeps the move on one axis; drag with Option or Command and a copy stays where the original was. One Undo takes back both."
                    )
                ),
                Entry(
                    Text2("논문 없는 노트의 폴더", "A folder for notes without a paper"),
                    Text2(
                        "그냥 떠오른 생각을 적은 노트는 어느 논문 폴더에도 속하지 않아서 앱 안에 살았어요. 이제 설정에서 폴더를 고르면 그 노트들이 거기로 옮겨 가요. 클라우드 폴더를 고르면 다른 기기에서도 보여요. 폴더가 잠시 안 보여도 고른 것을 잊지 않아요.",
                        "Notes that belong to no paper lived inside the app. Choose a folder in Settings and they move there; pick a cloud folder and they follow you to other devices. If the folder is away for a while, the choice is kept."
                    )
                ),
                Entry(
                    Text2("LaTeX 단축 입력", "LaTeX Shortcuts"),
                    Text2(
                        "수식 안에서 x1을 치면 x_{1}, sr은 ^{2}, //는 분수가 되고, Tab을 누르면 다음 칸으로 가요. /는 앞에 친 것을 분자로 삼고, mk는 인라인 수식을, dm은 디스플레이 수식을 열어요. Obsidian의 Latex Suite를 기본값까지 그대로 따라서, 거기서 익힌 손이 여기서도 통해요. 노트에서도, 쪽 위의 글 카드에서도 돼요. 바뀐 게 마음에 안 들면 ⌘Z 한 번에 친 그대로 돌아오고, 한글을 조합하는 동안에는 아무것도 바꾸지 않아요. 설정의 «읽기»에서 끌 수 있어요.",
                        "Inside math, x1 becomes x_{1}, sr becomes ^{2}, // becomes a fraction, and Tab moves on to the next field. A / takes what came before it as the numerator; mk opens inline math, and dm opens display math. It follows Obsidian's Latex Suite down to its defaults, so hands trained there work here, in notes and in text cards on the page. One ⌘Z gives back exactly what you typed, and nothing changes while an input method is composing. Turn it off in Settings, under Reading."
                    ),
                    demo: .latexShortcuts
                ),
                Entry(
                    Text2("수식을 치는 동안 미리 보기", "See the formula as you type it"),
                    Text2(
                        "노트에서 $…$ 안에 캐럿이 있으면 그 줄 아래에 작은 카드가 떠서 수식이 조판된 모습을 보여줘요. 한 글자 칠 때마다 따라오고, 아직 다 못 친 수식이면 마지막으로 완성됐던 모습을 흐리게 둬요. 캐럿이 수식을 벗어나면 사라지고, 키보드는 그대로 노트가 받아요 — Tab으로 다음 칸에 가는 것도 그대로예요. 여러 줄에 걸친 $$ 블록도 이제 수식으로 보여요.",
                        "With the caret inside $…$ in a note, a small card under the line shows the formula set. It follows every keystroke, and while the formula is half typed it keeps the last one that set, dimmed. It goes when the caret leaves the formula, and the keyboard stays with the note — Tab still moves to the next field. A $$ block that spans lines now sets as a formula too."
                    ),
                    demo: .mathPreview
                ),
            ],
            fixed: [
                Entry(
                    Text2("저장이 논문의 글자를 바꾸던 것", "Saving changed the text of TeX papers"),
                    Text2(
                        "PDF를 다시 쓸 때 글꼴이 다시 만들어져서, TeX로 만든 논문의 ff·fi 같은 합자가 «!»로 바뀌고 검색과 복사가 어긋났어요. 이제 파일을 다시 쓰지 않으니 생기지 않아요. 이미 바뀐 파일은 원본 파일이 있으면 되돌릴 수 있어요.",
                        "Rewriting a PDF re-subset its fonts, so ligatures such as ff and fi in TeX papers turned into «!» and search and copy went wrong. The file is no longer rewritten, so this cannot happen again. A file that already changed can be restored from its original."
                    )
                ),
                Entry(
                    Text2("글 카드의 수식이 선명해요", "Math in a text card is sharp"),
                    Text2(
                        "펜 도구의 글 카드에서 조판된 수식이 흐릿하게 그려졌어요. 화면 배율에 맞춰 그려요.",
                        "Typeset math in a text card drew blurry. It now renders at the screen's scale."
                    )
                ),
                Entry(
                    Text2("노트를 쓰는 동안 노트 칸이 바뀌지 않아요", "The Notes pane stays on the note you are writing"),
                    Text2(
                        "쪽을 넘기거나 표시를 누르면 쓰던 노트가 다른 노트로 바뀌었어요. 쓰는 동안은 그 노트에 머물러요. 펜을 내려놓으면 인스펙터가 펜을 들기 전 탭으로 돌아가고, 새 노트의 커서가 안내 문구와 같은 줄에 서요.",
                        "Turning a page or clicking a mark switched the note you were writing. The pane now stays on it. Putting the pen down returns the inspector to the tab you had before, and the cursor in a new note lines up with the placeholder."
                    )
                ),
                Entry(
                    Text2("윈도우·리눅스에서 표시가 사라지던 것", "Marks vanished on Windows and Linux"),
                    Text2(
                        "맥이 저장한 파일을 윈도우·리눅스에서 열면 표시가 안 보이고, 거기서 표시를 하나 더하면 논문의 링크와 다른 앱의 표시가 지워졌어요. 암호가 걸린 파일에 쓴 표시는 읽을 수 없는 글자가 됐어요. 셋 다 고쳤어요.",
                        "A file saved on the Mac showed no marks on Windows and Linux, and adding one there removed the paper's links and other apps' marks. Marks written into a password-protected file came back as garbage. All three are fixed."
                    )
                ),
                Entry(
                    Text2("글 카드에서 ⌘Z가 친 글을 되돌려요", "⌘Z in a text card undoes the typing"),
                    Text2(
                        "쪽 위의 글 카드에 글을 치다가 ⌘Z를 누르면, 친 글이 아니라 그 전에 그린 도형이 되돌아갔어요. ⌘Z가 카드가 아니라 창의 기록으로 갔거든요. 이제 카드에 치는 동안의 ⌘Z는 카드 안에서만 되돌려요.",
                        "Pressing ⌘Z while typing in a text card took back the shape drawn before it, not the typing: the key went to the window's history instead of the card's. While a card is being typed into, ⌘Z now undoes inside the card."
                    )
                ),
            ]
        ),
        Release(
            version: "0.9.8",
            date: Text2("2026년 9월", "September 2026"),
            note: Text2(
                "논문이 많아져도 목록이 느려지지 않아요. 논문을 들여오는 동안 앱이 멈추던 것도 고쳤고요. 그리고 보충 자료를 붙일 논문을 이제 찾아서 골라요.",
                "A long list scrolls like a short one, importing no longer stops the app, and the paper you attach something to is one you can search for."
            ),
            added: [
                Entry(
                    Text2("붙일 논문을 찾아서 골라요", "Search for the paper to attach to"),
                    Text2(
                        "«다른 논문에 붙이기»가 제목 순으로 서른 편만 보여주는 메뉴였어요. 그런데 찾는 건 보충 자료의 부모 논문이고, 그건 A에 있을 확률과 Z에 있을 확률이 같아요 — 이백 편짜리 라이브러리에서는 대개 그 서른 안에 없었고, 메뉴는 없다는 말조차 못 했어요. 이제 찾기 칸이 있는 창이 열리고, **제목과 파일 이름** 양쪽으로 찾아요. 받은 파일이 «Karmanov_Efficient_Test-Time_Adaptation_CVPR_2024.pdf»면 어느 제목에도 없는 «karmanov»를 치게 되니까요. 낱말 앞머리만 쳐도 되고(«adapt»가 «adaptation»을, «강화학습»이 «강화학습의»를 찾아요) 오타도 건져요. 치는 동안 맨 위 것이 골라져 있어서 Return만 누르면 붙어요.",
                        "Attach To was a menu of the first thirty papers in title order. What it is for is a supplement's parent, and that is as likely to be at Z as at A — on a shelf of two hundred the paper was usually not among the thirty, and a menu that stops at thirty cannot say that it stopped. It is a picker now, with a field, and it searches titles and file names both: nothing in «Efficient Test-Time Adaptation of Vision-Language Models» says Karmanov, and Karmanov is what you downloaded and what you will type. Word beginnings are enough — adapt finds adaptation — and a typo still finds the paper. The top match is selected as you type, so Return attaches it."
                    )
                ),
            ],
            fixed: [
                Entry(
                    Text2("논문이 많아도 목록이 느려지지 않아요", "A long list scrolls like a short one"),
                    Text2(
                        "라이브러리가 커질수록 목록이 무거워졌어요. 세 군데였는데, 마지막 하나가 컸어요 — 목록이 **보이지도 않는 줄의 높이까지 매번 다시 재고 있었거든요.** 줄 하나를 재는 데 그 줄을 통째로 한 번 그려보는 셈이라, 600편이면 한 걸음에 86ms였어요(프레임 다섯 개). 스크롤을 오래 해도 안 나아졌고요. 이제 목록은 **보이는 줄만** 만들고 높이는 한 번 재서 기억해요. 같은 자로 600편 23ms, 270편 14ms예요. 나머지 둘은 «아래로 당겨서 찾기»가 손가락이 움직일 때마다 라이브러리 전체를 다시 짓던 것과, 목록이 논문 기록을 통째로 훑던 것이에요.",
                        "The list got heavier as the library grew. Three reasons, and the last was the big one: it was measuring the height of every row, including the ones you cannot see, on every layout pass — and measuring a row means drawing it once. At six hundred papers that was 86ms a scroll step, five frames, and scrolling for a while never made it better. The list now builds only the rows on screen and measures a height once. By the same ruler: 23ms at six hundred papers, 14ms at two hundred and seventy. The other two were the pull-to-search hint rebuilding the whole library on every tick of every scroll, and the list carrying each paper's whole record where an identifier would do."
                    )
                ),
                Entry(
                    Text2("논문을 들여오는 동안 앱이 멈추지 않아요", "Importing no longer stops the app"),
                    Text2(
                        "폴더의 PDF를 들여올 때 한 편마다 라이브러리의 모든 색인을 다시 지었고, 서지를 찾아올 때마다 또 한 번 지었어요. 육백 편짜리 폴더면 그걸 수백 번 한 거예요 — 실측으로 들여오는 중에 목록을 굴리면 한 걸음이 **60초**까지 멈췄어요. 이제 스물다섯 편씩 묶어서 들이고 서지 결과도 모아서 한 번에 반영해요. 같은 측정에서 최악의 한 걸음이 0.146초예요.",
                        "Taking a folder's PDFs in rebuilt every index in the library once per file, and again for every record a registrar answered — several hundred times for a folder of six hundred. Measured, a scroll step during an import stalled for as long as sixty seconds. Papers now go in by the handful and looked-up records are settled in batches. On the same measurement the worst step is 0.146 seconds."
                    )
                ),
                Entry(
                    Text2("«남은 PDF 더하기»가 끝나요", "Add the remaining PDFs now finishes"),
                    Text2(
                        "줄에 적힌 수가 눌러도 눌러도 그대로였어요. 이유가 둘이었는데, 하나는 못 들여온 파일까지 목록에서 지우고 있던 거예요 — 사라졌다가 폴더를 다시 읽으면 돌아왔죠. 다른 하나는 이미 있는 논문과 바이트가 같은 파일에 기록을 안 만들던 거예요. 그건 밖에서 끌어다 놓은 파일에 대한 답인데, 폴더 안에 이미 있는 파일에는 맞지 않아요. 그 파일은 누군가 거기 둔 거고, 기록을 안 주면 목록에 영영 안 나오니까요. 이제 폴더에 사본이 둘이면 목록에도 둘이고, 못 읽은 파일은 «PDF n개는 더하지 못했어요»라고 말해요 — 클라우드 파일이 아직 안 내려온 것이 가장 흔한 이유라서요.",
                        "The number on that row stayed where it was however often it was pressed. Two reasons. Files that could not be taken in were struck off the list anyway, so they vanished and came back on the next read of the folder. And a PDF whose bytes matched a paper already here was refused a record — a true answer about a file dragged in from outside, and the wrong one about a file already sitting in the folder, which somebody put there and which the list will never show without one. Two copies in the folder are two papers in the list now, and a file that could not be read says so: on a cloud drive it is usually still on its way down."
                    )
                ),
                Entry(
                    Text2("보충 자료가 제 논문을 찾아요", "A supplement finds its paper"),
                    Text2(
                        "파일 이름에서 «supplementary» 같은 말을 떼어낼 때 «supplement»만 떼고 «ary»를 남기고 있었어요. 그 부스러기를 라이브러리의 모든 제목과 비교하니 점수가 떨어져서, 영어로 대놓고 supplementary라고 적힌 파일이 부모 논문을 못 찾았어요.",
                        "Stripping supplementary wording from a file name took «supplement» out of «supplementary» and left «ary» behind. That fragment was then compared against every title in the library, which pushed the score below the threshold — so a supplement that says so in plain English was offered no parent at all."
                    )
                ),
            ]
        ),
        Release(
            version: "0.9.7",
            date: Text2("2026년 9월", "September 2026"),
            note: Text2(
                "못 여는 파일이 왜 못 열리는지, 그 파일에 적힌 글자를 그대로 보여줘요. 그 화면에서 바로 폴더로 갈 수도 있고요.",
                "When a file will not open, the reader now shows the file's own first line — and offers to take you to the file."
            ),
            added: [],
            fixed: [
                Entry(
                    Text2("못 여는 파일이 제 이름을 말해요", "A file that will not open says what it is"),
                    Text2(
                        "논문이 안 열릴 때 파일의 첫 여덟 바이트를 16진수로 보여주고 있었어요. 스크린샷을 못 찍는 회사 컴퓨터에서 «3C 23 23 20 4E 41 53 32»를 전화로 불러 주셨는데, 그게 «<## NAS2»라는 건 손으로 풀어 본 뒤에야 알았어요. 이제 파일이 읽을 수 있는 글자로 시작하면 **그 첫 줄을 그대로** 보여줘요 — 한국어 안내문도요. 크기도 1 KB 미만이면 바이트로 적어요. 249바이트짜리 쪽지를 «0 KB»라고 하면 반올림처럼 읽히는데, 사실 그게 문제의 핵심이거든요. 그리고 그 화면에 «폴더에서 보기»가 생겼어요. 이 앱이 못 여는 파일은 회사가 등록해 둔 앱으로 열어보는 게 다음 수순이고, 거기는 폴더에서 가니까요.",
                        "When a paper would not open, the reader showed the file's first eight bytes as hex. Somebody on a company machine, where screenshots are not allowed, read them down a phone — 3C 23 23 20 4E 41 53 32 — and nobody could see that they spell «<## NAS2» until they were decoded by hand. If the file begins with readable characters, the reader now shows that first line as it stands, in whatever language it is written. The size is given in bytes below a kilobyte, too: a 249-byte note reported as 0 KB reads as a rounding error rather than as the thing that is wrong with it. And the screen now offers Show in Folder — when this app cannot open a file, the next thing to try is the reader your company registered, and that is reached from the folder."
                    )
                ),
            ]
        ),
        Release(
            version: "0.9.6",
            date: Text2("2026년 9월", "September 2026"),
            note: Text2(
                "윈도우·리눅스에서 하이라이트가 글자를 따라가지 않던 것을 고쳤어요. 여러 줄을 칠하면 하나의 커다란 덩어리가 됐고, 칠한 자리의 글자가 아예 안 보였고, 칠하고 나면 논문이 1쪽으로 돌아갔어요. 세 가지 다 고쳤어요.",
                "On Windows and Linux, a highlight now follows the lines of the text. Marking several lines drew one long lozenge instead, the words underneath disappeared, and the paper jumped back to page one afterwards. All three are fixed."
            ),
            added: [],
            fixed: [
                Entry(
                    Text2("하이라이트가 줄을 따라가요", "A highlight follows the lines"),
                    Text2(
                        "여러 줄을 칠하면 줄마다 한 칸이 아니라 단 하나의 기다란 덩어리가 그려졌어요. 줄을 묶는 규칙이 이미 삼킨 것만큼 넓어져서, 글자보다 조금 큰 것 하나만 지나가면 — 수식이든, 제목이든, 스캔한 쪽의 글자든 — 거기서부터 끝까지 한 줄로 이어졌거든요. 실제로 재 봤더니 34줄이 5줄로, 참고문헌 8줄이 1줄로 묶였어요. 이제 줄은 처음 그 줄을 연 조각만 보고 묶여요.",
                        "Marking several lines drew one long lozenge rather than a band per line. The rule that grouped runs into lines widened as it swallowed them, so a single run a little taller than the text — a formula, a heading, a word off a scanned page — joined everything below it into one. Measured: thirty-four lines came back as five, and eight lines of a reference list as one. A line is now matched against the run that opened it and nothing else."
                    )
                ),
                Entry(
                    Text2("칠한 자리의 글자가 보여요", "The words show through"),
                    Text2(
                        "형광펜이 글자를 덮어서 칠한 줄을 읽을 수 없었어요. 곱하기로 그리고 있었는데 아래에 아무것도 없는 면 위에서 곱하면 그냥 불투명한 노란색이거든요 — 맥이 같은 자리에서 겪고 고쳐 둔 것과 같은 일이에요. 이제 표시는 제 면에 그려지고, 그 면이 쪽 위에 곱해져요.",
                        "The highlighter covered the words it marked. The colour was drawn with multiply onto a surface with nothing beneath it, which is simply opaque paint — the same thing the Mac ran into and fixed years ago. Marks now have a surface of their own that is multiplied onto the page."
                    )
                ),
                Entry(
                    Text2("글자를 고르는 자리가 글자와 맞아요", "Selecting text now matches the text"),
                    Text2(
                        "고르는 층의 글자 크기가 쪽의 배율을 못 받고 있었어요. 그래서 크기를 얼마로 요청하든 전부 같은 크기가 됐고 — 7pt도 14pt도 13px로요 — 글자는 제자리에 보이니까 아무도 몰랐지만, 고른 자리의 사각형은 전부 틀려 있었어요. 표시가 줄 간격보다 1.6배 높았던 것도, 쪽 밖으로 삐져나갔던 것도 여기서 나온 일이에요. 이제 줄마다 정확히 한 칸씩 칠해져요.",
                        "The text you select was laid out without the page's scale, so every run came out the same size — a 7pt footnote and a 14pt heading both at 13px. The words still sat in the right places, so nothing looked wrong, but every rectangle the selection produced was wrong. That is why a mark stood half again as tall as its line and why one could run off the edge of the page. Marking a paragraph now gives exactly one band per line of it."
                    )
                ),
                Entry(
                    Text2("칠하고 나서 1쪽으로 돌아가지 않아요", "Marking no longer sends you back to page one"),
                    Text2(
                        "표시를 저장하면 라이브러리 폴더의 파일이 바뀌고, 폴더가 바뀌면 창이 목록을 다시 읽어요. 그 다시 읽기가 논문이 놓인 자리를 통째로 새로 지었고, 스크롤 되는 칸은 문서에서 떼였다 붙으면 맨 위로 돌아가요. 그래서 9쪽에 표시를 하면 0.5초 뒤에 1쪽이었어요. 이제 배치가 실제로 바뀔 때만 다시 짓고, 다시 지을 때도 읽던 자리를 기억해요.",
                        "Saving a mark writes to the library folder, and a folder that changes makes the window re-read it. That re-read rebuilt the whole page area, and a scroll view taken out of the document comes back at the top — so a mark made on page nine left you on page one half a second later. The page area is now rebuilt only when the arrangement actually changes, and it puts each paper back where it was."
                    )
                ),
            ]
        ),
        Release(
            version: "0.9.5",
            date: Text2("2026년 9월", "September 2026"),
            note: Text2(
                "윈도우·리눅스에 설정 화면이 생겼어요. 메뉴에 «설정…»은 처음부터 있었는데 그 뒤에 아무것도 없었고, 그래서 말을 바꿀 길이 아예 없었어요. 그리고 기록 하나가 늦게 도착하면 라이브러리 전체가 비어 보이던 것을 고쳤어요.",
                "The Windows and Linux build has settings. The menu has carried Settings… from the beginning with nothing behind it, which meant the language could not be changed at all. And one record arriving late no longer empties the whole library."
            ),
            added: [
                Entry(
                    Text2("설정 화면 (윈도우·리눅스)", "Settings, on Windows and Linux"),
                    Text2(
                        "메뉴의 «설정…»과 Ctrl+,는 처음부터 있었지만 눌러도 아무 일이 없었어요 — 창에 그 명령을 받는 자리가 없었고, 보여줄 화면도 없었거든요. 맥은 다른 앱이라 티가 안 났고요. 이제 도구 막대의 ⚙, 메뉴, Ctrl+, 세 갈래로 열려요. 라이브러리 폴더·쪽 배치·쪽 색조·화면 모드, 그리고 **말**이 있어요 — 말은 설정에 값은 있는데 바꿀 길이 없어서, 데스크톱이 영어면 한국어로 볼 방법이 없었어요.",
                        "Settings… and Ctrl+, have been in the menu from the beginning and did nothing: the window had no case for the command and no surface to show. On the Mac that went unnoticed, since the Mac is a different app. It opens three ways now — the ⚙ in the bar, the menu, and Ctrl+, — with the library folder, page layout, page tint, theme, and **the language**, which had a setting but no way to reach it: an English desktop meant no Korean, ever."
                    )
                ),
            ],
            fixed: [
                Entry(
                    Text2("늦게 온 기록 하나가 라이브러리를 비우지 않아요", "A record that is late costs one row, not the library"),
                    Text2(
                        "한 사람의 윈도우 라이브러리가 비어 보였어요. 폴더가 안 열린 것도, 권한 문제도 아니고 — 기록 파일 하나가 아직 내려오는 중이었는데 그게 나머지 논문을 전부 데려갔어요. 기록을 한꺼번에 읽다가 하나가 실패하면 전부 실패하는 모양이었고, 창은 아무 말도 없이 «폴더를 고르세요» 화면으로 떨어졌고요. 이제 못 읽은 기록은 그 줄 하나만 잃고, 창이 몇 개가 아직 안 왔는지 말하고 «다시 읽기»를 줘요.",
                        "Somebody's Windows library read as empty. Not a folder that would not open — one record file was still coming down, and it took every other paper with it. The records were read together, so one failure was all of them, and the window fell through to a first-run screen without a word. A record that will not read now costs its own row, and the window says how many have not arrived and offers to try again."
                    )
                ),
            ]
        ),
        Release(
            version: "0.9.3",
            date: Text2("2026년 9월", "September 2026"),
            note: Text2(
                "폴더가 많아지면 사이드바가 먼저 무너져요. 이제 라이브러리를 누르면 그 안이 열리고, 한 번에 한 갈래만 보여요. 강의자료도 제 종류가 됐고요. 그리고 윈도우·리눅스에서 하위 폴더의 논문이 아예 안 보이던 것을 고쳤어요.",
                "A sidebar gives out before a library does. Press a library now and it opens, showing one path at a time. Course material is its own kind. And on Windows and Linux, a paper filed in a subfolder simply did not exist — that is fixed."
            ),
            added: [
                Entry(
                    Text2("라이브러리가 열려요", "The libraries open"),
                    Text2(
                        "폴더를 여럿 열 수 있게 되자 사이드바가 길어지기만 했어요. 한 학기를 폴더로 나눠 두면 논문보다 폴더가 먼저 스무 개가 되니까요. 이제 라이브러리를 누르면 나머지는 물러나고 그 안의 폴더들이 들여쓰여 서요. 폴더를 누르면 또 그 안이 열리고, 목록에는 그 아래의 논문이 전부 나와요. 나가는 길은 지금 눌린 그 줄이에요 — 한 번 더 누르면 한 단계 위로, 맨 위에서 누르면 «모두»로요.",
                        "Opening several folders only made the sidebar longer, and somebody filing a term has twenty folders before they have twenty papers. Press a library now and the others step aside while its own folders appear, indented. Press one of those and it opens in turn, with every paper beneath it in the list. The way back out is the row you are on: press it again to go up a level, and once more at the top to reach All."
                    ),
                    demo: .folderTree
                ),
                Entry(
                    Text2("강의자료", "Course material"),
                    Text2(
                        "한 학기는 슬라이드와 노트와 강의계획서 서른 개예요. 일반 문서에 넣어 두면 계약서와 매뉴얼 사이에 섞여요. 이제 네 번째 종류이고, 앱이 먼저 짐작해요 — 쪽이 가로로 넓으면(종이로 읽으라고 만든 건 가로가 아니에요) 또는 이름이 강의를 가리키면요. 인용은 하지 않아요.",
                        "A term is thirty decks, notes and a syllabus. Left as documents they sit among the contracts. It is the fourth kind now, and the app guesses it: pages wider than they are tall — nothing meant to be read on paper is — or a name that names a course. It is read, not cited."
                    ),
                    demo: .kindQuestion
                ),
                Entry(
                    Text2("어느 폴더에서 왔는지", "Which folder each came from"),
                    Text2(
                        "논문이나 강의자료를 누르면 모든 폴더의 것이 한 줄로 이어져 나왔어요. 예순 줄이 어느 학기 것인지 알 수가 없었고요. 이제 폴더마다 제 이름이 그 위에 서요.",
                        "Pressing Papers or Course gathers from every folder at once, and the rows arrived in one undivided run. Each folder's name now sits over its own papers."
                    )
                ),
            ],
            fixed: [
                Entry(
                    Text2("하위 폴더의 논문이 보여요", "A paper in a subfolder is a paper"),
                    Text2(
                        "윈도우와 리눅스는 라이브러리 폴더를 한 층만 읽고 있었어요. 하위 폴더에 넣어 둔 논문은 맥에서는 논문이고 거기서는 존재하지 않았어요 — 게다가 아무 말도 없이요. 실제 폴더로 재보니 옛 코드가 0편, 지금이 390편이에요. 클라우드 파일이 아직 안 내려왔을 때 «파일 아님»으로 건너뛰던 것도 같이 고쳤어요.",
                        "Windows and Linux read the library folder one level deep, so a paper filed in a subfolder was a paper on the Mac and did not exist there — silently. Measured on a real folder: 0 papers before, 390 now. A cloud file that has not been fetched is no longer skipped as though it were not a file."
                    )
                ),
                Entry(
                    Text2("안 열리는 PDF가 왜인지 말해요", "A PDF that will not open says why"),
                    Text2(
                        "«파일이 깨졌을 수 있어요» 한 마디로 네 가지를 덮고 있었어요. 아직 안 내려온 파일, 빈 자리표시자, PDF 이름을 단 웹 페이지, 회사가 감싼 파일이 전부 같은 말을 들었어요. 이제 갈라 말하고, 첫 여덟 바이트를 같이 보여줘요 — 스크린샷 한 장이 진단이 되게요.",
                        "One sentence covered four different things: a file still arriving, an empty placeholder, a web page wearing a .pdf name, and a file a company wrapped. They are told apart now, and the first eight bytes are shown with the sentence — so a screenshot is a diagnosis."
                    )
                ),
                Entry(
                    Text2("열린 문서", "Open Documents"),
                    Text2(
                        "선반 이름이 «열린 논문»이었는데, 0.9.0부터 논문만 있는 게 아니었어요.",
                        "The shelf was called Open Papers, and it has held more than papers since 0.9.0."
                    )
                ),
                Entry(
                    Text2("저자는 접혀서 시작해요", "The names start folded"),
                    Text2(
                        "이름 쉰 개가 사이드바에서 제일 긴 줄이었고 그래프를 아래로 밀어내고 있었어요. 펴 두면 그대로 기억해요.",
                        "Fifty names was the longest run in the sidebar and it pushed the graph off the bottom. Opened, it stays open."
                    )
                ),
            ]
        ),
        Release(
            version: "0.9.2",
            date: Text2("2026년 9월", "September 2026"),
            note: Text2(
                "여는 데 걸리던 시간이 대부분 없어졌어요. 앱의 움직임도 한 벌로 맞췄고요 — 같은 크기의 변화는 어디서나 같은 속도예요. 그리고 책이 논문도 일반 문서도 아닌 제 종류가 됐어요. 이제 베타예요.",
                "Most of the wait at launch is gone, and the app moves as one thing now: the same size of change takes the same time everywhere. A book is also its own kind at last, neither a paper nor a document. This is the first beta."
            ),
            added: [
                Entry(
                    Text2("빨리 열려요", "It opens"),
                    Text2(
                        "라이브러리를 여는 데 2초가 걸리고 있었어요. 폴더가 클라우드에 있으면 앱이 그 안을 통째로 걸어 다니면서 파일마다 «다 왔나요»를 물었는데, 정작 기다리던 파일은 이미 와 있었어요. 폴더를 여러 개 열어 뒀으면 시작할 때 라이브러리를 폴더 수만큼 읽기도 했고요 — 셋이면 세 번, 그중 둘은 버리면서요. 노트를 읽을 때마다 옛날 노트 이사 작업이 처음부터 다시 돌기도 했어요. 전부 한 번씩만 하도록 고쳤어요.",
                        "Opening a library took two seconds. With the folder in a cloud drive the app walked all of it, asking every file whether it had arrived — to hurry along one file that was already there. With several folders open it then read the whole library once per folder, throwing away all but the last. And every read of the notes started the old note migration again from nothing. Each of those now happens once."
                    ),
                    devices: [.mac, .ipad, .iphone]
                ),
                Entry(
                    Text2("목록이 손에 붙어요", "The lists answer the hand"),
                    Text2(
                        "논문을 하나 고르면 창의 목록들을 통째로 다시 그리고 있었어요 — 선반 이백 줄과 논문 예순 줄을, 아이콘까지 새로 그려서요. 이제 바뀐 줄만 고쳐요. 선반의 숫자도 줄마다 라이브러리를 한 바퀴 도는 대신 한 번에 다 세고요. 칸 사이 구분선을 끌 때 창 전체를 다시 배치하던 것도 고쳤어요.",
                        "Choosing a paper redrew every list in the window — two hundred shelf rows and sixty paper rows, icons and all. Now only the rows that changed are touched, the shelves count themselves in one pass instead of one walk of the library per row, and dragging a divider moves the one column rather than laying out the whole window sixty times a second."
                    ),
                    devices: [.mac]
                ),
                Entry(
                    Text2("움직임이 한 벌이에요", "One set of speeds"),
                    Text2(
                        "여기저기 손으로 적은 속도가 열일곱 가지 있었어요. 그래서 포인터 밑에서 칩이 켜지는 것과 칸 하나가 통째로 들어오는 것이 같은 속도로 움직였어요. 이제 사다리가 하나예요 — 창의 얼마가 움직이는지로 고르고, 곡선은 하나예요. 시스템 설정에서 «동작 줄이기»를 켜두면 따라요: 변화는 그대로 일어나되 아무것도 미끄러지거나 튕기지 않아요.",
                        "There were seventeen hand-written durations, so a chip lighting under the pointer moved at the same speed as a whole column arriving. Now there is one ladder — chosen by how much of the window moves — and one curve. If you have asked the system for less motion, it listens: things still change, but nothing travels or overshoots."
                    ),
                    devices: [.mac, .ipad, .iphone]
                ),
                Entry(
                    Text2("환영 화면은 한 번에 하나씩", "One feature at a time"),
                    Text2(
                        "이 화면이 스무 가지를 한 줄로 세워 놓은 목록이었어요. 목록은 아무도 안 읽어요. 이제 한 번에 하나씩 보여줘요 — 큰 카드 안에 실물이 있고, 그 아래 이름과 한 문장이 있고, 좌우 화살표나 ← → 키로 넘겨요.",
                        "This screen was twenty things in a column, which is a list, and nobody reads a list of twenty. It shows one at a time now: the thing itself in a card, its name and a sentence under it, and an arrow on each side — or the arrow keys."
                    )
                ),
                Entry(
                    Text2("책은 이제 책이에요", "A book is a book now"),
                    Text2(
                        "PDF가 무엇인지 묻는 자리에 «책»이 생겼어요. 교과서를 논문이라고 하면 같은 제목의 학술지 논문에 잘못 붙어서 «권 9, 호 5, 1054–1054쪽» 같은 게 돼요. 그렇다고 일반 문서라고 하면 인용을 아예 못 하고요. 책이라고 하면 출판사·펴낸 곳·판·ISBN을 물어보고, 학술지 칸은 아예 없애요. BibTeX에는 @book으로 나가고, 인용 키도 그대로 있어요. 쪽이 아주 많고 뒤에 참고문헌이 있으면 앱이 먼저 책이라고 짐작해 둬요. 라이브러리에 책이 있으면 사이드바에 «책» 선반이 생기고요.",
                        "The question about what a PDF is has a third answer. Call a textbook a paper and it gets matched to a journal article of the same name — volume 9, issue 5, pages 1054–1054 — and call it a document and you cannot cite it at all. Called a book it is asked for a publisher, a place, an edition and an ISBN, and the journal's fields go away entirely. It exports as @book and keeps its citation key. A file hundreds of pages long with a reference list at the back is guessed to be one. A library that holds books grows a Books shelf."
                    ),
                    devices: [.mac, .ipad, .iphone]
                ),
                Entry(
                    Text2("설명서가 생겼어요", "There is a manual"),
                    Text2(
                        "배포 페이지에 설명서를 뒀어요. 폴더를 고르는 것부터 표시, 그리기, 노트, 서지, 단축키까지 — 설명마다 눌러볼 수 있는 실물이 붙어 있어요. 글로만 읽는 설명서가 아니에요.",
                        "The download page now has one: choosing the folder, marking, drawing, notes, records, the keys. Every explanation that can be shown is shown — the same working pieces, in the paragraph that is talking about them."
                    ),
                    devices: [.mac, .ipad, .iphone]
                ),
            ],
            fixed: [
                Entry(
                    Text2("쓰던 글자가 사라지지 않아요", "What you were typing stays"),
                    Text2(
                        "인스펙터에서 제목을 고치는 중에 라이브러리에 아무 변화나 생기면 — 다른 줄의 별을 눌러도 — 칸이 통째로 다시 그려지면서 쓰던 글자가 사라졌어요. 윈도우·리눅스 빌드의 일이에요.",
                        "Typing in a field of the inspector, anything at all happening in the library — a star pressed on another row was enough — rebuilt the field and took the half-written title with it. This was the Windows and Linux build."
                    )
                ),
            ]
        ),
        Release(
            version: "0.9.1",
            date: Text2("2026년 9월", "September 2026"),
            note: Text2(
                "라이브러리를 여러 개 열어 둘 수 있어요. 사이드바 맨 위의 «라이브러리»에서 하나씩 들어가 보고, 더 이상 안 볼 폴더는 연결을 해제하면 돼요. 폴더마다 제 노트·태그·컬렉션을 제 안에 갖고 있어요.",
                "The library can read several folders at once. The Libraries section at the top of the sidebar goes into one at a time, and a folder you are done with is disconnected. Each folder keeps its own notes, tags and collections inside it."
            ),
            added: [
                Entry(
                    Text2("라이브러리를 여러 개", "Several libraries at once"),
                    Text2(
                        "사이드바 맨 위 «라이브러리»에서 «라이브러리 더하기…»로 폴더를 하나 더 열어요. 그 폴더의 PDF가 같은 목록에 함께 보이고, 이름을 누르면 그 폴더만 봐요. 파일은 아무것도 옮기지 않아요 — 폴더마다 제 .papertime을 그대로 갖고 있어서, 연결을 해제하면 그 폴더는 있던 그대로 남아요. 논문을 더하면 지금 보고 있는 폴더로 들어가요.",
                        "Add one under Libraries at the top of the sidebar. Its PDFs join the same list, and clicking its name shows only that folder. Nothing is moved: each folder keeps its own .papertime beside its own files, so disconnecting one leaves it exactly as it was. A paper added while a folder is showing goes into that folder."
                    )
                ),
                Entry(
                    Text2("노트·태그·컬렉션도 그 폴더 안에", "Notes, tags and collections live in their folder"),
                    Text2(
                        "논문에 대해 쓴 노트는 그 논문이 있는 폴더에 써요. 태그와 컬렉션도 그 이름을 입은 논문이 있는 폴더마다 적어 두고요. 그래서 폴더 하나를 다른 컴퓨터로 가져가면 표시도 필기도 노트도 태그도 그대로 딸려 가고, 여기서 연결을 해제하면 그 폴더의 것만 목록에서 빠져요. 같은 이름을 두 폴더가 쓰면 목록에는 한 줄로 보여요. 논문 없이 쓴 노트 — 그냥 떠오른 생각, 지도, 초안 — 는 갈 폴더가 없으니 앱이 제 폴더에 따로 둬요. 예전에 첫 폴더에 모여 있던 노트는 열 때 제자리로 옮겨 가요.",
                        "A note about a paper is written in the folder that paper is in. A tag or a collection is written in every folder whose papers wear it. So a folder carried to another machine arrives whole — marks, handwriting, notes, tags — and disconnecting one here takes only its own. A name two folders use shows once. A note about no paper — a loose thought, a map, a draft — has no folder to belong to, so the app keeps it in a folder of its own. Notes that used to sit in the first folder move where they belong the next time the library opens."
                    )
                ),
                Entry(
                    Text2("파일 이름을 여기서 고쳐요", "Rename the file from here"),
                    Text2(
                        "인스펙터의 «파일» 칸에 이름을 적고 Return을 누르면 디스크의 PDF 이름이 바뀌어요. 라이브러리는 사람이 이름 붙인 PDF들의 폴더니까, 앱에서 보는 이름과 Finder에서 보는 이름은 같은 이름이어야 하니까요. «.pdf»는 안 적어도 붙여 줘요. 표시·필기·노트는 논문의 번호를 따라다녀서 하나도 안 움직여요.",
                        "Type a name in the File field of the inspector and press Return: the PDF is renamed on disk. The library is a folder of PDFs under the names you gave them, so the name in the app and the name in Finder should be the same name. Leave the .pdf off and it is kept for you. Marks, handwriting and notes follow the paper's identifier, so none of them move."
                    )
                ),
                Entry(
                    Text2("선반은 세 묶음으로", "The shelves in three groups"),
                    Text2(
                        "사이드바의 선반이 세 가지를 물어요 — 무엇인지(모두·논문·문서), 얼마나 읽었는지(안 읽음·읽는 중·읽음), 내가 뭘 했는지(즐겨찾기·살펴볼 것·열린 논문). 이제 그 셋 사이에 여백이 있어요. 아홉 줄이 한 줄로 이어져 있으면 찾는 하나를 고르려고 아홉 줄을 다 읽게 되니까요.",
                        "The shelves answer three questions — what a thing is, how far through it you are, and what you did about it — and there is now air between the three. Nine rows in one run meant reading all nine to find the one you wanted."
                    )
                ),
                Entry(
                    Text2("연결 해제", "Disconnect a folder"),
                    Text2(
                        "폴더 이름을 오른쪽 클릭해서 «연결 해제»예요. 목록에서 그 폴더의 논문이 빠질 뿐, 파일도 기록도 그대로예요. 다시 열고 싶으면 «라이브러리 더하기…»로 같은 폴더를 다시 고르면 표시와 필기와 노트까지 그대로 돌아와요.",
                        "Right-click a folder's name and choose Disconnect. Its papers leave the list; the files and their records stay where they are. Add the same folder again and everything — marks, handwriting, notes about it — is back."
                    )
                ),
            ],
            fixed: []
        ),
        Release(
            version: "0.9.0",
            date: Text2("2026년 9월", "September 2026"),
            note: Text2(
                "논문만이 아니라 모든 PDF를 위한 앱이 됐어요. 새 PDF에는 먼저 논문인지 일반 문서인지 물어보고, 답에 따라 정보 칸이 바뀌어요. 차례가 없는 문서는 쪽 그림으로 넘겨요.",
                "Not only papers now. A new PDF is asked what it is — a paper or a document — and the fields follow the answer. A document with no headings is turned by the look of its pages."
            ),
            added: [
                Entry(
                    Text2("논문인지 먼저 물어봐요", "It asks what the PDF is"),
                    Text2(
                        "새 PDF를 더하면 인스펙터가 먼저 물어요 — 논문인가요, 일반 문서인가요. 앱이 먼저 짐작해서 하나를 골라 두고요(안에 DOI나 참고문헌이 보이면 논문). 논문이라고 하면 서지를 찾아 채우고 비슷한 후보를 보여줘요. 일반 문서라고 하면 학술지·권·호·DOI·인용 키 같은 칸이 사라지고, 펴낸 곳·해·종류·파일처럼 문서에 있는 것만 남아요. 논문이 아닌 PDF는 등록기관에 묻지도 않아요 — 계약서 제목을 밖으로 보낼 일이 없어요. 한 번 답하면 그 질문은 사라져요. 잘못 눌렀으면 도구 막대의 ⋯ 메뉴나 목록의 오른쪽 클릭 메뉴에서 바꾸면 돼요.",
                        "Add a PDF and the inspector asks first: a paper, or a document? The app has already guessed one of them — a DOI or a reference list inside means a paper. Say paper and it looks the record up and offers the near matches, as before. Say document and the journal, volume, issue, DOI and citation key go away, leaving what a document actually has: where it came from, its year, its kind, its file. A PDF that is not a paper is never looked up online, so a contract's title never leaves the machine. Answered once, the question goes away. Pressed the wrong one? Change it from the ⋯ menu in the toolbar, or from the row's own menu."
                    ),
                    demo: .kindQuestion, featured: true
                ),
                Entry(
                    Text2("쪽 그림으로 넘겨요", "Turn by the look of the pages"),
                    Text2(
                        "차례(⇧⌘L)에 '쪽' 칸이 생겼어요. 모든 쪽을 작게 늘어놓고, 누르면 그 쪽으로 가요. 지금 보는 쪽에는 테두리가 있어요. 제목을 찾지 못한 PDF — 스캔한 계약서나 '1장'만 반복되는 안내서 — 는 이 칸으로 바로 열려요. 윈도우·리눅스에서도 같은 키예요.",
                        "The contents (⇧⌘L) has a Pages tab: every page, small, and a click goes there. The page you are on is ringed. A PDF whose headings could not be read — a scanned contract, a handbook whose every heading is \"Chapter 7\" — opens straight to it. Same key on Windows and Linux."
                    )
                ),
                Entry(
                    Text2("문서와 논문을 나눠서 봐요", "Papers and documents, side by side in the shelf"),
                    Text2(
                        "라이브러리에 둘 다 있으면 사이드바에 '논문'과 '문서' 줄이 생겨요. 논문만 있는 라이브러리는 예전 그대로예요. '살펴볼 것'에는 논문만 올라와요 — 등록기관이 문서에 대해 할 말은 없으니까요.",
                        "Once a library holds both, the sidebar gets a Papers row and a Documents row. A library of nothing but papers looks exactly as it did. Needs Review holds only papers now: no registrar has an opinion about a manual."
                    )
                ),
            ],
            fixed: []
        ),
        Release(
            version: "0.8.3",
            date: Text2("2026년 9월", "September 2026"),
            note: Text2(
                "PC에서 더한 논문이 맥에서 안 보이던 것을 고쳤어요. 그리고 폴더를 앱에 끌어다 놓으면 그 폴더가 라이브러리가 돼요 — Google Drive 폴더도요.",
                "A paper added on a PC was invisible on the Mac; that is fixed. And a folder dropped on the app becomes the library — a Google Drive folder too."
            ),
            added: [
                Entry(
                    Text2("폴더를 끌어다 놓으면 열려요", "Drop a folder and it opens"),
                    Text2(
                        "Finder에서 폴더를 Paper Time 아이콘이나 창에 끌어다 놓으면 그 폴더가 라이브러리가 돼요. PDF를 끌어다 놓으면 지금 라이브러리에 들어가고요. Google Drive나 Dropbox 폴더처럼 앱이 혼자서는 못 들어가는 자리도 이렇게 건네주면 열려요 — 다음부터는 앱이 알아서 기억해요.",
                        "Drag a folder from the Finder onto Paper Time's icon or window and it becomes the library. Drag a PDF and it joins the library that is open. A folder the app cannot reach on its own — one in Google Drive or Dropbox — opens this way too, and is remembered from then on."
                    )
                ),
            ],
            fixed: [
                Entry(
                    Text2("PC에서 더한 논문이 맥에서 안 보였어요", "A paper added on a PC was invisible on the Mac"),
                    Text2(
                        "윈도우·리눅스가 쓴 기록에 날짜 한 칸이 비어 있었고, 맥은 그 기록을 읽다 실패했어요. 읽히지 않는 기록은 논문이 아니라서, PDF가 든 폴더 옆에 빈 서가가 보였어요 — 오류 하나 없이요. 이제 양쪽이 같은 칸을 쓰고, 맥은 칸이 비어 있어도 논문을 잃지 않아요. 이미 만들어진 라이브러리도 그대로 열려요.",
                        "The Windows and Linux build left one date out of a record, and the Mac failed to read it. A record that will not read is not a paper, so the Mac showed an empty shelf beside a folder full of PDFs — with no error at all. Both builds now write the field, and the Mac no longer loses a paper over a missing one. Libraries already made open as they are."
                    )
                ),
            ]
        ),
        Release(
            version: "0.8.2",
            date: Text2("2026년 9월", "September 2026"),
            note: Text2(
                "잠긴 PDF가 빈 화면으로 남지 않아요. 암호가 걸렸으면 물어보고, 회사가 보호한 파일이면 그렇다고 말해요.",
                "A locked PDF no longer sits on a blank page. If it wants a password, Paper Time asks; if a company locked it, Paper Time says so."
            ),
            added: [
                Entry(
                    Text2("암호가 걸린 PDF를 열어요", "Open a PDF that wants a password"),
                    Text2(
                        "암호를 묻는 칸이 쪽 자리에 떠요. 넣으면 열리고, 틀리면 다시 물어요. 암호는 어디에도 저장하지 않아요 — 파일을 여는 데 한 번 쓰고 잊어요.",
                        "A field appears where the page would be. Type the password and it opens; get it wrong and it asks again. The password is stored nowhere — it opens the file once and is forgotten."
                    )
                ),
            ],
            fixed: [
                Entry(
                    Text2("잠긴 PDF가 아무 말 없이 빈 화면이었어요", "A locked PDF was a blank page with no message"),
                    Text2(
                        "암호가 걸린 파일을 누르면 쪽이 영원히 비어 있었어요. 오류도, 안내도 없이요 — 안에서는 암호를 기다리고 있었는데 물어보는 창이 없었거든요. 회사 권한 서비스(Microsoft Purview 같은)가 잠근 파일은 더 나빴어요: 윈도우·리눅스에서는 요청이 조용히 실패했고, 맥은 열린 척하며 암호문을 그렸어요. 이제 셋 다 무엇이 막고 있는지 이름을 대고 말해요.",
                        "Clicking a password-protected file left the page empty for good — no error, no notice. Inside, it was waiting for a password nobody was asking for. A file locked by a rights service such as Microsoft Purview was worse: on Windows and Linux the request failed silently, and on the Mac it pretended to open and drew the cipher. All three now name what is in the way and say it."
                    )
                ),
                Entry(
                    Text2("잠긴 PDF의 제목이 깨진 글자였어요", "A locked PDF was listed under broken letters"),
                    Text2(
                        "잠긴 파일에서 제목을 읽으면 암호문이 나와요. 목록에 \"OìáCµC˘-Ü˘°\" 같은 줄이 생겼어요. 이제 잠긴 파일은 파일 이름 그대로 목록에 들어가요.",
                        "Reading a title out of a locked file gives cipher, and the library got a row called \"OìáCµC˘-Ü˘°\". A locked file now keeps the name of the file it came from."
                    )
                ),
            ]
        ),
        Release(
            version: "0.8.1",
            date: Text2("2026년 9월", "September 2026"),
            note: Text2(
                "다크 모드에서 패널이 창 바닥보다 밝아서 흰 글자가 잘 안 보였어요. 이제 읽는 자리가 창에서 가장 어두워요.",
                "In dark mode the panels came out paler than the ground behind them, and white text sat on light grey. The surface you read on is now the darkest thing in the window."
            ),
            added: [],
            fixed: [
                Entry(
                    Text2("다크 모드에서 패널이 너무 밝았어요", "Panels were too light in dark mode"),
                    Text2(
                        "유리의 몸통이 밝든 어둡든 흰색이라, 어두울 때 목록·논문·인스펙터가 뒤의 바닥보다 밝게 나왔어요. 다크 모드는 라이트 모드를 낮춘 것이 아니에요. 이제 패널이 창에서 가장 어둡고, 바닥이 그보다 밝아요. 작은 컨트롤만 흰 몸통을 그대로 써요 — 패널 위에 얹힌 것이라 떠 보여야 하거든요. 윈도우·리눅스도 같아요.",
                        "The glass body was white however the window was dressed, so in the dark the list, the paper and the inspector came out paler than the ground behind them. Dark mode is not light mode turned down. The panels are now the darkest thing in the window and the ground is what is lighter. Only a small control keeps a white body, because it lies on a pane and has to read as raised from it. Windows and Linux match."
                    )
                ),
            ]
        ),
        Release(
            version: "0.8.0",
            date: Text2("2026년 9월", "September 2026"),
            note: Text2(
                "그리기가 Figma처럼 됐어요. 프레임·묶음·오토 레이아웃, 사이드바의 Tools 탭, 종이 위에 바로 쓰는 글, 카드 안의 수식. 논문을 나란히 넷까지 열고, 다크 모드에서도 논문이 잘 보여요.",
                "Drawing works the way Figma does: frames, groups and auto layout, a Tool tab in the inspector, text typed straight onto the page, formulas in a card. Up to four papers open side by side, and a paper reads well in dark mode."
            ),
            added: [
                Entry(
                    Text2("프레임·묶음·오토 레이아웃", "Frames, groups, auto layout"),
                    Text2(
                        "F로 프레임을 그리면 그 안에 있던 것들이 자식으로 들어가요. ⌘G로 묶고, ⇧⌘G로 풀어요. 프레임을 골라 ⇧A를 누르면 자식들이 줄이나 열로 정렬되고, 간격과 여백은 숫자로 정해요. 한 카드에 글을 더 쓰면 옆 카드가 비켜 앉아요. 묶음은 한 번에 잡히고, 두 번 누르면 안으로 들어가요. 프레임에는 이름이 붙고, 넘친 내용은 숨길 수 있어요. 아래에서 흐름을 바꿔 보세요.",
                        "Draw a frame with F and whatever was inside becomes its child. Group with ⌘G, ungroup with ⇧⌘G. Select a frame and press ⇧A: its children line up in a row or a column, with a gap and a padding you set as numbers. Type more into one card and its neighbours make room. A group is picked up whole; double-click to go inside it. A frame has a name, and can hide what spills past its edge. Change the flow below."
                    ),
                    action: .draw, demo: .frames, featured: true
                ),
                Entry(
                    Text2("Tools 탭", "The Tools tab"),
                    Text2(
                        "그린 것의 인스펙터가 오른쪽 사이드바의 네 번째 탭이 됐어요. Info, Marks, Notes, Tools. 펜을 들면 Tools 탭이 앞으로 와요. 위치(정렬 여섯 가지, X와 Y), 레이아웃(W와 H, 흐름, 간격, 여백), 외형(투명도, 모서리 반경), 채우기와 외곽선(색상 패널, hex, %), 글(글꼴, 크기, 정렬, 자동 너비와 자동 높이). 여러 개를 고르면 서로 맞추고, 하나면 프레임이나 쪽에 맞춰요. 탭 이름 넷은 어느 언어에서도 영어예요.",
                        "The inspector for what you draw is the fourth tab of the window's inspector: Info, Marks, Notes, Tools. Taking the pencil out brings Tools forward. Position, with six alignments and X and Y. Layout, with W and H, flow, gap and padding. Appearance, with opacity and corner radius. Fill and Stroke, with the colour panel, a hex and a percentage. Text, with font, size, alignment, auto width and auto height. Several things align to each other; one thing aligns to its frame, or to the page."
                    ),
                    action: .draw
                ),
                Entry(
                    Text2("그린 것을 누르면 펜이 나와요", "Click a drawing and the pencil comes out"),
                    Text2(
                        "읽는 중에 도형이나 카드나 손글씨를 누르면 그 자리에서 펜이 켜지고 그것이 골라져요. 끝 단추는 없어요. esc나 제목 줄의 펜으로 내려놓아요.",
                        "Reading, click a shape, a card or a stroke and the pencil is out with that thing selected. There is no Done button; Escape or the pencil on the title row puts it away."
                    ),
                    action: .draw
                ),
                Entry(
                    Text2("카드 안의 수식과 글꼴", "Formulas and fonts in a card"),
                    Text2(
                        "카드에 $E = mc^2$처럼 쓰면 노트와 같은 조판으로 수식이 그려져요. 글꼴은 Tools 탭에서 이 맥에 있는 것 중에 골라요. 수식은 맥에서 그려지고, 윈도우와 리눅스에서는 쓴 대로 보여요.",
                        "Write $E = mc^2$ in a card and it is set as mathematics, the same setting a note gets. The font is chosen in the Tool tab from what this Mac has. Formulas are drawn on the Mac; Windows and Linux show them as typed."
                    ),
                    action: .draw
                ),
                Entry(
                    Text2("글은 종이 위에 바로", "Text, typed on the page"),
                    Text2(
                        "T로 누르면 그 자리에 커서가 서고, 쓰는 대로 종이 위에 글자가 보여요. 입력 상자 같은 배경은 없어요. 글이 길어지면 카드가 옆으로 자라요. T로 끌어서 너비를 정하면 그 안에서 줄이 바뀌어요.",
                        "Press T and a caret appears where you clicked. The words show on the page as you type, in their own face and colour, with no field around them. The card grows with its words. Drag with T to set a width, and the lines wrap inside it."
                    ),
                    action: .draw
                ),
                Entry(
                    Text2("다른 쪽으로 끌어 옮기기", "Drag to another page"),
                    Text2(
                        "고른 것을 다음 쪽까지 끌고 가면 거기에 놓여요. 손글씨도 같이 가요. ⌘Z 한 번이면 두 쪽이 함께 돌아와요.",
                        "Drag a selection onto the next page and it lands there, handwriting included. One ⌘Z brings both pages back."
                    ),
                    action: .draw
                ),
                Entry(
                    Text2("도구 줄", "The tool rack"),
                    Text2(
                        "Figma의 도구 줄처럼 다섯 단추예요. 선택, 프레임, 도형, 펜, 글. 아이콘도 Figma의 선 굵기로 그렸고, 고른 도구는 파란 칸에 흰 아이콘이에요. 도형과 펜은 옆 화살표에서 종류를 골라요. 한 글자 키는 그대로예요. 프레임에 무엇을 끌어 넣으면 그 프레임의 테두리가 켜지고, 프레임 안의 것을 고르면 그 프레임 이름이 파랗게 보여요.",
                        "Five buttons, as in Figma: Select, Frame, a shape, the pen, Text. The icons are drawn in Figma's line weight, and the chosen tool is a blue square with a white icon. The shapes and the pen tools open from the chevron beside them. Every one-letter key still works. Drag something over a frame and the frame's edge lights up; select something inside a frame and the frame's name turns blue."
                    ),
                    action: .draw
                ),
                Entry(
                    Text2("논문을 나란히", "Papers side by side"),
                    Text2(
                        "사이드바에 '열린 논문'이 생겼어요. 이 세션에서 연 논문들이 순서대로 있어요. 논문을 목록에서 끌어 쪽의 왼쪽이나 오른쪽에 놓으면 반씩, 네 귀에 놓으면 넷까지 나란히 열려요. 맥이 창을 화면 가장자리에 붙이는 것과 같아요. 우클릭 메뉴의 '나란히 열기'로도 돼요. 누른 칸이 지금 읽는 논문이고, Info·Marks·Notes는 그 논문 것이에요. 칸이 여럿이면 ⌘W가 그 칸만 닫아요. 목록 줄 앞의 핀을 누르면 열어 둔 논문이 되고, 읽기 상태는 별 옆으로 옮겼어요.",
                        "The sidebar has Open Papers: the papers opened this session, in order. Drag one onto the left or right of the page for halves, or into a corner for up to four at once — the way a Mac tiles a window dragged to the edge of the screen. Open Side by Side in the context menu does the same. The pane you click is the paper you are reading; Info, Marks and Notes are about it. ⌘W closes that pane while there are several. In the list, the pin at the head of a row keeps the paper open; the reading status moved beside the star."
                    )
                ),
                Entry(
                    Text2("열린 논문 팝업과 새 창", "The Open Papers popup, and a window of its own"),
                    Text2(
                        "⇧⌘O로 열린 논문 목록이 차례처럼 쪽 위에 떠요. 누르면 그 논문, ⌘클릭이면 새 창. 줄을 창 밖으로 끌어 놓으면 거기에 새 창이 생기고, 쪽의 가장자리에 놓으면 옆에 붙어요. 선반에 남는 것은 쓴 논문이에요. 목록을 훑어보기만 한 것은 '미리보기'로 잠깐 있다가 빠져요.",
                        "⇧⌘O brings the open papers up over the page, as the contents come. Click for that paper, ⌘-click for a new window. Drag a row off the window and a window opens where you let go; drag it to the page's edge and it docks beside. What stays on the shelf is what you used; a paper only glanced at from the list sits there as a preview and leaves with the next."
                    ),
                    action: .openPapers
                ),
            ],
            fixed: [
                Entry(
                    Text2("다크 모드에서 논문이 잘 안 보였어요", "Papers were hard to read in dark mode"),
                    Text2(
                        "Glass 색은 종이의 흰색을 뒤의 패널에 곱해서 지우는데, 어두운 패널 위에서는 글자까지 함께 사라져요. 다크 모드에서는 Glass가 흰 종이로 보여요. 유리는 창의 나머지에 남아요.",
                        "The Glass tint multiplies the paper's white into the panel behind it, and over a dark panel that took the letters with it. In dark mode Glass shows a white page; the glass stays on the rest of the window."
                    )
                ),
                Entry(
                    Text2("펜을 든 채로 핀치 줌이 안 됐어요", "Pinch to zoom did nothing with the pen out"),
                    Text2(
                        "PDFKit은 스크롤 뷰의 확대로 줌하는데, 그리기 층이 핀치를 PDF 뷰에 넘기고 있었어요. 이제 스크롤 뷰로 보내요.",
                        "PDFKit zooms with its scroll view's magnification, and the drawing layer was handing the pinch to the PDF view instead. It now goes to the scroll view."
                    )
                ),
            ]
        ),
        Release(
            version: "0.7.2",
            date: Text2("2026년 9월", "September 2026"),
            note: Text2("0.7.1에서 창이 비어 보이던 것을 고쳤어요.", "The empty window in 0.7.1 is fixed."),
            added: [],
            fixed: [
                Entry(
                    Text2("창이 텅 비어서 열렸어요", "The window opened empty"),
                    Text2(
                        "0.7.1에서 창 뒤에 깔아 둔 바탕이 앱을 통째로 덮어버렸어요. 그 바탕을 AppKit 쪽에서 창의 내용 뷰에 끼워 넣었는데, 그 안의 순서는 SwiftUI가 정하는 것이라 자리가 밀렸어요 — 디버그 빌드에서는 우연히 뒤에 남아 있었고, 배포 빌드에서만 앞으로 나왔고요. 이제 바탕이 SwiftUI 안에 들어가 있어서 순서가 더는 운에 달려 있지 않아요. 배포 빌드로 직접 확인했어요.",
                        "In 0.7.1 the backdrop meant to sit behind the window covered the whole app. It was inserted into the window's content view from AppKit, but the order inside that view is SwiftUI's to decide — in a debug build it happened to stay at the back, and only the release build moved it to the front. The backdrop now lives inside the SwiftUI tree, where the order is not a matter of luck, and this was checked in a release build."
                    ),
                    devices: [.mac]
                ),
            ]
        ),
        Release(
            version: "0.7.1",
            date: Text2("2026년 9월", "September 2026"),
            note: Text2("보내주신 네 가지를 고쳤어요.", "Four things you told us about."),
            added: [
                Entry(
                    Text2("그린 것을 다른 쪽으로 옮겨요", "Move a drawing to another page"),
                    Text2(
                        "고른 도형이나 손글씨를 ⌘C로 복사하고, 다른 쪽으로 가서 ⌘V로 붙이면 돼요. 같은 자리에 그대로 내려앉고, 같은 쪽에 붙이면 원래 것을 가리지 않게 조금 비켜서 놓여요. ⌘X로 잘라내기도 되고, 다른 논문에 붙여도 돼요.",
                        "Copy a selected shape or stroke with ⌘C, go to another page, and paste it with ⌘V. It lands at the same place; pasted back onto the page it came from it steps aside so it doesn't hide the original. ⌘X cuts, and it pastes into another paper too."
                    ),
                    devices: [.mac]
                ),
            ],
            fixed: [
                Entry(
                    Text2("글을 쓰기 시작하면 창이 까매졌어요", "The window went black when you started typing"),
                    Text2(
                        "창을 일부러 투명하게 두고 칸들만 그 위에 띄워 왔는데, 뒤에 아무것도 없는 창이었어요. 글상자가 뜨는 순간 그 주변이 전부 레이어로 바뀌면서, 아무것도 없던 자리가 까맣게 칠해졌어요. 이제 창에 진짜 바탕이 깔려 있어요 — 보이는 건 전과 같은데, 칠할 것이 생겼어요.",
                        "The window was deliberately left transparent, with the panels floating on it and nothing behind them. The moment a text box appears everything around it becomes layer-backed, and a layer-backed view with nothing behind it paints black. The window has a real backdrop now — it looks the same, and there is something there to draw."
                    ),
                    devices: [.mac]
                ),
                Entry(
                    Text2("첫 화면이 거의 보이지 않았어요", "The first screen was barely there"),
                    Text2(
                        "폴더를 고르는 첫 화면에는 칸이 하나도 없어서, 투명한 창 위에 글자만 떠 있었어요. 바탕화면이 그대로 비쳐서 읽기 어려웠고요. 읽는 창이 아닌 화면들은 이제 여느 맥 창처럼 제 바탕을 가져요.",
                        "The first screen has no panels of its own, so it was words on a transparent window with the desktop showing through. Every screen that is not the reader now has the background an ordinary Mac window has."
                    ),
                    devices: [.mac]
                ),
                Entry(
                    Text2("폴더 고르기를 눌러도 창이 안 떴어요", "Choose Folder opened nothing"),
                    Text2(
                        "첫 화면에서 폴더 고르기를 눌러도 아무 일도 없었어요. SwiftUI의 파일 고르기를 그 화면에서 띄운 탓인데, 0.4.x에서 도구 막대의 ＋가 한 번만 열리던 것과 같은 자리예요. 이제 맥의 열기 창을 직접 띄워요 — 설정에서도, 메뉴에서도, 옆 목록에서도 같은 문이에요.",
                        "Nothing happened when you pressed Choose Folder on the first screen — a SwiftUI file importer presented from a view that is itself being replaced never appears, the same failure the toolbar's ＋ had in 0.4.x. It opens AppKit's own panel now, from Settings and the menu and the sidebar alike."
                    ),
                    action: .addPapers,
                    devices: [.mac]
                ),
            ]
        ),
        Release(
            version: "0.7.0",
            date: Text2("2026년 9월", "September 2026"),
            note: Text2("이제 같이 만들어요.", "Now we build it together."),
            added: [
                Entry(
                    Text2("한마디 보내기 — 화면은 이미 찍혀 있어요", "Send feedback — the screenshot is already taken"),
                    Text2(
                        "⌥⌘/ 를 누르면 방금 그 화면이 이미 찍힌 채로 창이 열려요. 어디서 그랬는지 설명하지 않아도 되고, 논문에 쓰던 그 화살표와 네모로 바로 위에 표시하면 돼요. 남에게 보이면 안 되는 곳은 가리개로 덮으면 되고요. 함께 보내는 것은 전부 목록으로 보여줘요 — 버전이나 창 크기 같은 앱 이야기뿐이고, 논문 제목도 파일 경로도 쓰신 글도 가지 않아요. 보내기 전에 이 제보가 공개 목록의 어떤 줄이 될지도 미리 보여줘요.",
                        "Press ⌥⌘/ and the sheet opens with the screenshot already taken. You never have to explain where you were, and you mark it up with the same arrow and box you use on papers. Cover anything private with Hide. Everything that travels with the report is listed for you — the app's own version and window size, never a paper title, a path, or a word you wrote. Before you send, the sheet shows you the row it becomes on the public list."
                    ),
                    action: .feedback,
                    demo: .feedback
                ),
                Entry(
                    Text2("함께 만드는 중 — 고치면 체크가 돼요", "Built together — fixed things get a check"),
                    Text2(
                        "보내주신 것은 배포 페이지의 목록에 올라가고, 고쳐지면 체크 표시가 붙어요. 누르면 GitHub의 그 자리로 가니까 지어낸 표가 아니라는 걸 바로 확인할 수 있어요. 이름을 적으면 그 이름으로 올라가고, About에도 남아요.",
                        "What you send lands on a list on the download page, and gets a check when it is fixed. Click through and you land on it in GitHub, so none of it is decoration. Leave a name and it appears there — and in About, inside the app."
                    ),
                    demo: .together
                ),
                Entry(
                    Text2("쓰는 말에 따라 한국어로, 영어로", "Korean or English, whichever you read"),
                    Text2(
                        "시스템 언어가 한국어면 앱도 배포 페이지도 한국어로, 그 밖이면 영어로 나와요. 설정에서 직접 고를 수도 있어요. 맥과 윈도우와 리눅스 모두 같아요.",
                        "A Korean system gets Korean, everything else gets English — the app and the download page both. You can also pick one in Settings. The same on macOS, Windows and Linux."
                    ),
                    demo: .twoLanguages
                ),
            ],
            fixed: []
        ),
        Release(
            version: "0.5.0",
            date: Text2("2026년 9월", "September 2026"),
            note: Text2("라이브러리가 맥 밖으로 나갔다.", "The library leaves the Mac."),
            added: [
                Entry(
                    Text2("윈도우와 리눅스에서도 연다", "It opens on Windows and Linux too"),
                    Text2(
                        "같은 라이브러리 폴더를 윈도우와 리눅스에서도 연다. 하이라이트도, 밑줄도, 손글씨도, 도형과 화살표도 그대로 — 표시가 PDF 파일 안에 쓰이고 라이브러리는 그냥 폴더이기 때문이다. 계정도 서버도 내보내기도 없고, 클라우드 폴더든 USB든 파일이 닿는 곳이면 된다. 맥에서 그린 굽은 화살표가 PC에서 같은 곡선으로 열린다.",
                        "The same library folder opens on Windows and on Linux. The highlights, the underlines, the handwriting, the shapes and arrows — all of it, because the marks are written into the PDF and the library is only a folder. No account, no server, nothing exported: a cloud folder or a memory stick will do. A bent arrow drawn on the Mac opens on a PC with the same curve."
                    ),
                    demo: .crossPlatform
                ),
                Entry(
                    Text2("칸 단추가 둘씩 양쪽으로", "The pane buttons, two and two"),
                    Text2("넷이 한 덩어리로 붙어 있던 칸 단추를 양쪽으로 갈랐다 — 왼쪽에 사이드바와 논문 목록, 오른쪽에 논문과 인스펙터. 단추가 제가 여는 칸 쪽에 선다. 켜진 칸은 네모 바탕 대신 색으로만 말한다(네모 넷이 나란히 서면 한 덩어리로 읽혔다). 목록과 논문 아이콘도 칸의 모양이 보이는 것으로 바꿨다.", "The four pane buttons were one block; now they are two and two — sidebar and paper list at the left, paper and inspector at the right, each beside the pane it opens. A pane that is on says so with colour rather than a filled square: four squares in a row read as one block. The list and paper icons now look like the panes they open."),
                    action: .sidebar,
                    devices: [.mac]
                ),
            ],
            fixed: [
                Entry(
                    Text2("＋를 눌러도 아무것도 안 떴다", "The + button did nothing"),
                    Text2("도구 막대의 ＋가 처음 한 번만 열리고 그 뒤로는 눌러도 조용했다. SwiftUI의 파일 가져오기 시트를 도구 막대에서 띄운 탓이라, 여는 창을 직접 띄우도록 바꿨다. 이제 누를 때마다 뜬다.", "The toolbar's + opened once and was silent after that — a SwiftUI file importer presented from a toolbar fires once. It opens an open panel directly now, every time."),
                    action: .addPapers,
                    devices: [.mac]
                ),
                Entry(
                    Text2("뒤로·앞으로가 아무 데도 안 갔다", "Back and forward went nowhere"),
                    Text2("화살표가 PDF 안의 링크 기록에만 묶여 있어서, 논문 속 링크를 누른 적이 없으면 갈 곳이 없었다. 이제 브라우저처럼 연 논문들의 발자취를 따라간다 — 뒤로 간 뒤 새 논문을 열면 그 앞의 발자취는 잊고, 논문 안에서 참고문헌 링크를 눌러 이동했다면 먼저 그 자리로 돌아간다. 갈 곳이 없으면 흐리게 꺼진다.", "The arrows drove PDFKit's in-document link history, which is empty until a link has been followed. They now walk the trail of papers opened, browser-style: opening a paper after going back forgets what lay ahead, and a link followed inside a paper is stepped back through first. They grey out when there is nowhere to go."),
                    action: .back,
                    devices: [.mac]
                ),
            ]
        ),
        Release(
            version: "0.4.4",
            date: Text2("2026년 9월", "September 2026"),
            note: Text2("도구 막대가 조용해졌다.", "A quieter toolbar."),
            added: [
                Entry(
                    Text2("도구 막대 둘로", "The toolbar in two groups"),
                    Text2("열한 개가 한 줄로 서 있던 도구 막대를 둘로 나눴다. 왼쪽에는 사이드바와 뒤로·앞으로, 오른쪽에는 검색·추가, 세 칸 단추(목록·논문·인스펙터), 그리고 드물게 쓰는 것(동기화·정렬·쪽 배치·색조·공유)을 담은 메뉴 하나. 아이콘은 가늘게, 켜진 칸은 연한 바탕으로.", "Eleven icons in one row became two groups: at the left the sidebar and back/forward; at the right search, add, the three pane buttons (list, paper, inspector) and one menu for what is done rarely — sync, sort, page layout, tint, share. Thinner icons; a pane that is on gets a soft square behind it."),
                    devices: [.mac]
                ),
                Entry(
                    Text2("칸 단추 넷", "Four pane buttons"),
                    Text2("도구 막대의 '칸' 메뉴 하나가 단추 넷이 되었다 — 사이드바·논문 목록·논문·인스펙터. 각각 제 칸을 켜고 끄고, 켜진 것은 채워진 아이콘. 단추는 도구 막대에 남으니 닫은 칸을 다시 열 수 있다.", "The toolbar's one panes menu became four buttons — sidebar, paper list, paper, inspector. Each shows and hides its own pane, filled when on. They stay on the toolbar, so a closed pane can be opened again."),
                    action: .inspector,
                    devices: [.mac]
                ),
            ],
            fixed: [
                Entry(
                    Text2("스타일 패널 잘림", "The style panel was cut off"),
                    Text2("그리기의 스타일 패널이 폭이 고정되어 일곱째 채움 색이 반만 보였고, 글 도구의 긴 패널은 창 아래로 빠져나갔다. 이제 내용만큼 넓고, 창이 짧으면 안에서 스크롤된다.", "The drawing mode's style panel had a fixed width that cut the seventh fill colour in half, and the text tool's tall panel ran off the bottom of the window. It is now as wide as its rows and scrolls inside a short window."),
                    devices: [.mac]
                ),
            ]
        ),
        Release(
            version: "0.4.0",
            date: Text2("2026년 9월", "September 2026"),
            note: Text2("맥이 아이패드처럼 그린다 — 그리고 아이패드가 못 하던 것까지.", "The Mac draws like the iPad — and then some."),
            added: [
                Entry(
                    Text2("맥에서 그리기", "Drawing on the Mac"),
                    Text2("맥에는 그릴 길이 없었다 — 아이패드의 잉크를 보여 주기만 했다. 이제 ⇧⌘D(또는 제목 줄의 연필)로 펜을 들면 쪽 위에 도구 줄이 뜨고, 마우스·트랙패드·태블릿 펜으로 그린다(태블릿의 압력은 굵기에). 펜 선은 아이패드와 같은 잉크 사이드카로 들어가 세 기기가 같은 선을 본다. 형광펜은 글자에 맞춰 하이라이트·밑줄이 되고, 지우개는 선·도형·하이라이트를 함께 지운다. Esc는 선택을 놓고, 도구를 내리고, 펜을 내려놓는다 — 그 순서로.",
                          "The Mac had no way to draw — it only showed the iPad's ink. Now ⇧⌘D (or the pencil on the title row) takes the pencil out, a tool rack floats over the page, and the mouse, the trackpad or a tablet pen draws (a tablet's pressure sets the width). Pen strokes go into the same ink sidecar as the iPad's, so all three devices see one line. The highlighter fits the words into a highlight or an underline; the eraser takes strokes, shapes and highlights together. Escape lets go of the selection, then the tool, then the pencil — in that order."),
                    action: .draw,
                    demo: .sketch,
                    featured: true,
                    devices: [.mac]
                ),
                Entry(
                    Text2("도형·화살표·글 카드", "Shapes, arrows, text cards"),
                    Text2("Excalidraw와 XMind에서 좋은 것만: 네모(R)·동그라미(O)·화살표(A)·선(L)·글(T), 한 글자 키. 그린 뒤에는 선택(V)으로 돌아와 옮기고, 손잡이로 크기를 바꾸고, 화살표는 가운데 손잡이로 구부린다. 상자를 두 번 누르면 안에 글을 쓰고, 빈 곳을 두 번 누르면 글 카드가 생긴다 — 배경색과 테두리를 줄 수 있어 마인드맵의 토픽 상자가 된다. 손글씨도 골라서 옮길 수 있고, 무엇이든 골라 B를 누르면 둘레에 테두리(둥근 네모)가 둘러진다. ⇧-클릭으로 여럿, 빈 곳을 끌어 사각 선택, ⌘D 복제, ⇧⌘] / ⇧⌘[ 앞뒤, 화살표 키로 한 점씩(⇧면 열 점). 왼콽 패널: 선 색 7, 채움 6+없음, 굵기 3, 점선, 모서리, 화살표 끝 5종(양 끝 따로), 글자 크기 3, 투명도. 고른 것이 있으면 그것을 바꾸고 다음 것의 기본도 된다.",
                          "The good parts of Excalidraw and XMind: rectangle (R), ellipse (O), arrow (A), line (L), text (T), one letter each. Drawn, the pointer goes back to Select (V): move, resize by the handles, bend an arrow by its middle handle. Double-click a box to write in it; double-click empty paper for a text card — give it a background and a border and it is a mind map's topic box. Handwriting is selectable and movable too, and B frames whatever is selected in a rounded box. Shift-click for several, drag empty paper for a marquee, ⌘D duplicates, ⇧⌘] / ⇧⌘[ reorder, the arrow keys nudge a point (ten with Shift). The panel on the left: 7 stroke colours, 6 fills and none, 3 widths, dash, corners, 5 arrowheads set per end, 3 text sizes, opacity. With something selected a change applies to it and becomes the default for the next."),
                    devices: [.mac]
                ),
                Entry(
                    Text2("도형은 PDF에도, 사이드카에도", "Shapes in the PDF, and beside it"),
                    Text2("도형은 쪽마다 사이드카(`sketch/pNNNN.json`)가 진실이고 iCloud Drive로 다른 기기에 간다; PDF에는 저장 때 표준 주석 사본을 쓴다 — 네모는 Square, 동그라미는 Circle, 곧은 화살표는 Line, 굽은 화살표는 Ink, 글은 FreeText — 그래서 Preview나 다른 앱에서도 같은 자리에 보인다. 사본마다 원소 자체를 실어 두어 사이드카 없는 기기가 파일에서 그대로 되살린다. 아이패드·아이폰은 같은 렌더러로 그려서 보여 준다(고치는 것은 맥에서).",
                          "Shapes live in a sidecar per page (`sketch/pNNNN.json`) that iCloud Drive carries; the PDF gets a copy on save as standard annotations — Square, Circle, Line for a straight arrow, Ink for a bent one, FreeText for words — so Preview and any other app show them in the same place. Each copy carries the element itself, so a device without the sidecar rebuilds it from the file. The iPad and the iPhone draw them with the same renderer (editing is the Mac's)."),
                    devices: [.mac, .ipad, .iphone]
                ),
            ],
            fixed: []
        ),
        Release(
            version: "0.3.0",
            date: Text2("2026년 9월", "September 2026"),
            note: Text2("Sonoma를 위해 지었다 — 아직 Sonoma에서 켜 본 것은 아니다.", "Built for Sonoma — not yet run on one."),
            added: [
                Entry(
                    Text2("macOS 14부터", "From macOS 14"),
                    Text2("최소 macOS가 26에서 14(Sonoma)로 내려갔다. 26에만 있는 것은 셋이고 없어도 앱은 그대로다: 온디바이스 모델이 제목·저자를 읽는 것(그 아래에서는 조판 규칙으로 읽는다), 도구 막대의 유리(그 아래에서는 평범한 도구 막대), 목록을 끌어내려 검색을 여는 것(⌘K와 단추는 그대로). 26이 깔린 맥에서 14를 위해 짓고 확인했고, 실제 Sonoma 맥이 이 앱을 켜 본 것은 아직 없다 — 켜 봤다면 어땠는지 알려주면 고맙다.",
                          "The minimum macOS goes from 26 to 14, Sonoma. Three things exist only on 26 and the app stands without them: the on-device model reading titles and authors (below it, layout heuristics do), the glass on the toolbar (below it, an ordinary toolbar), and pulling the list down to open the search (Command-K and the button remain). Built and checked for 14 on a Mac running 26; a Sonoma Mac has not yet opened it — if yours does, say how it went."),
                    devices: [.mac]
                ),
            ],
            fixed: []
        ),
        Release(
            version: "0.2.4",
            date: Text2("2026년 9월", "September 2026"),
            note: Text2("표 위에서도 마음대로 드래그한다.", "Drag freely over a table."),
            added: [],
            fixed: [
                Entry(
                    Text2("표 모드 끔", "Table mode, off"),
                    Text2("macOS 26의 PDFKit은 화면에 든 쪽을 Vision에 넘겨 표를 찾고, 찾으면 손잡이 달린 테두리를 치고 그 안에서는 셀만 잡게 한다 — 표 안에서 시작한 드래그가 옆 문장까지 못 간다. 그 스위치를 내렸다. 이제 표 위에서도 글처럼 선택되고 형광펜이 든다. 덤으로 배경에서 쪽을 다시 쓰던 분석이 사라져 쪽 넘김이 가볍다.",
                          "PDFKit on macOS 26 hands every visible page to Vision to look for tables, and where it finds one it draws a frame with handles and lets the mouse take cells and nothing else — a drag begun inside the table cannot reach the sentence beside it. That switch is now off. A table selects like text and takes the highlighter; and the background analysis that rewrote pages under the reader is gone with it."),
                    devices: [.mac]
                ),
            ]
        ),
        Release(
            version: "0.2.3",
            date: Text2("2026년 9월", "September 2026"),
            note: Text2("표의 셀이 노랗게 칠해진다.", "A table cell takes the highlighter."),
            added: [],
            fixed: [
                Entry(
                    Text2("표 셀 하이라이트", "Highlighting a table cell"),
                    Text2("표에서 셀을 잡은 선택은 전체로는 제 자리를 아는데, 줄로 쪼개면 PDFKit이 위치를 잃는다(빈 사각형). 형광펜은 줄 단위로 사각형을 만들어서 사각형이 0개인 표시가 됐다 — 막대 뜨고 색 눌러도 아무것도 안 나타났다. 자리를 모르는 줄은 글자 범위로 다시 묻고, 그래도 모르면 선택 전체의 상자를 쓴다.",
                          "A cell selected in a table knows where it is as a whole, but split into lines PDFKit loses the place (a null rectangle). Highlights are made a line at a time, so the mark had no rectangles: the bar came up, the colour was pressed, nothing appeared. A line without a place is asked again by its text range, and failing that the whole selection's box stands in."),
                    devices: [.mac, .ipad, .iphone]
                ),
            ]
        ),
        Release(
            version: "0.2.2",
            date: Text2("2026년 9월", "September 2026"),
            note: Text2("표에서 죽던 진짜 이유를 찾았다.", "The real reason it died in tables, found."),
            added: [],
            fixed: [
                Entry(
                    Text2("표에서 형광펜을 들면 꺼지던 것", "Quitting when the highlighter was raised over a table"),
                    Text2("표를 가로지른 선택에 대해 PDFKit이 위치를 '숫자 아님(nan)'으로 돌려줄 때가 있다. 그 자리에 표시 막대를 세우려다 AppKit이 예외를 던졌고, 그 예외가 Swift 태스크를 뚫고 지나가면서 런타임을 망가뜨려 그 다음 아무 곳에서나 죽었다. 이제 위치를 모르는 줄은 세지 않고, 아는 줄이 하나도 없으면 막대는 손 아래에 선다. 막대 자체도 숫자 아닌 자리는 거절한다.",
                          "For a selection across a table, PDFKit sometimes reports its position as not-a-number. Standing the markup bar there made AppKit throw, and that exception, unwinding through a Swift task, left the runtime broken — the app then died at the next thing it did, anywhere. Lines without a place are no longer counted; when none has one, the bar stands under the hand. The bar itself now refuses a position that is not a number."),
                    devices: [.mac]
                ),
            ]
        ),
        Release(
            version: "0.2.1",
            date: Text2("2026년 9월", "September 2026"),
            note: Text2("표 안에서도 형광펜이 통한다.", "The highlighter works inside a table too."),
            added: [],
            fixed: [
                Entry(
                    Text2("표 안의 표시", "Marking inside a table"),
                    Text2("표를 가로질러 그은 선택은 줄이 백 개가 넘는다. 형광펜이 글자에 맞게 앉으려고 줄마다 쪽을 한 번씩 그렸으니 백 번이었고, 그동안 PDFKit은 같은 쪽을 제 스레드에서 훑고 있었다 — 맥OS 26은 새로 보이는 쪽을 Vision에 넘겨 표를 찾는다. 이제 한 번만 그린다. 표 한 덩어리를 칠하는 데 78밀리초가 4밀리초가 됐고, 앱이 그 쪽을 붙들고 있는 시간도 그만큼 짧아졌다.",
                          "A selection drawn across a table is more than a hundred lines. To sit the highlight on the letters, the app drew the page once for every one of them — a hundred renderings, while PDFKit was reading the same page on a thread of its own, because macOS 26 hands a newly visible page to Vision to look for tables in it. It draws once now. Measuring a table's worth of lines went from 78 milliseconds to 4, and the app holds that page for as much less time."),
                    devices: [.mac, .ipad, .iphone]
                ),
                Entry(
                    Text2("저장할 때의 소란", "The noise of saving"),
                    Text2("저장은 파일을 디스크에서 다시 짓는다 — 다른 기기가 쓴 표시까지 같이 남기려고 아는 표시를 모두 다시 넣었다. 이미 그대로 들어 있는 표시는 이제 건드리지 않는다. 표를 칠한 논문에서 저장 한 번이 던지던 알림 2만 3천 개가 0이 됐다.",
                          "A save rebuilds the file from disk, putting back every mark the app knows about so that another device's marks survive too. Marks already in the file, exactly as they are, are now left alone: on a paper marked across a table, one round of saving went from twenty-three thousand notifications to none."),
                    devices: [.mac, .ipad, .iphone]
                ),
            ]
        ),
        Release(
            version: "0.2.0",
            date: Text2("2026년 9월", "September 2026"),
            note: Text2("두 번째 알파: 상자가 글이 되는 길, 그리고 아이패드와 아이폰.", "The second alpha: the way from the box to the manuscript, and the iPad and iPhone."),
            added: [
                Entry(
                    Text2("지도(Atlas)", "Maps (Atlas)"),
                    Text2("한 주제의 노트가 다섯 개 넘게 쌓이면 슬립박스가 지도를 제안한다. 지도는 링크가 소제목 아래 놓인 노트(kind: map)이고, 열면 카드 보드가 된다. 울리는데 안 올린 노트는 ＋ 한 번.",
                          "When more than five notes pile up on one subject, the slip-box suggests a map. A map is a note (kind: map) with links under headings; opened, it is a board of cards. Notes that resonate but are not on it are one ＋ away."),
                    demo: .atlas,
                    featured: true
,
                    devices: [.mac, .ipad, .iphone]
                ),
                Entry(
                    Text2("기기 사이 동기화", "Sync between devices"),
                    Text2("맥에서 그은 하이라이트가 몇 초 뒤 아이패드의 열린 쪽에 나타난다 — 앱을 다시 열지 않아도. 표시는 기기마다 자기 이름의 작은 저널 파일에 즉시 쓰고, 잉크는 쪽마다 사이드카에 쓴다; 둘 다 몇 KB라 iCloud Drive가 곧 옮긴다. 20 MB PDF는 그 뒤 1.5초에 저널대로 다시 쓰여 어느 앱에서 열어도 같다 — 아무도 PDF가 오가기를 기다리지 않는다. 표시마다 가장 최근 말이 이긴다. 열린 논문의 기록 폴더는 3초마다 한 번 더 살피고 아직 안 온 것은 iCloud에 청한다.",
                          "A highlight made on the Mac appears on the iPad's open page a few seconds later — no reopening. Marks go straight into a small journal file named for the device, ink into a sidecar per page; both a few KB, which iCloud Drive carries promptly. The 20 MB PDF is rewritten to the journals 1.5 s later so any app opening it sees the same — nobody waits for the PDF to travel. On each mark the newest word wins. The open paper's record is looked at every three seconds, and what has not come yet is asked of iCloud."),
                    demo: .sync,
                    featured: true,
                    devices: [.mac, .ipad, .iphone]
                ),
                Entry(
                    Text2("초안(Express)", "Drafts (Express)"),
                    Text2("초안은 노트(kind: draft)다. 논문의 구절은 ❝로, 노트는 [[링크]]로 넣고, ⇧⌘E면 구절이 \\cite{키}로, 노트가 제 문장으로, 인용한 논문만의 .bib과 함께 나온다. 기본 LaTeX, pandoc도.",
                          "A draft is a note (kind: draft). Passages go in with ❝, notes as [[links]]; ⇧⌘E renders passages as \\cite{key}, notes as their sentences, with a .bib of just the papers cited. LaTeX by default, pandoc too."),
                    demo: .express,
                    featured: true
,
                    devices: [.mac, .ipad, .iphone]
                ),
                Entry(
                    Text2("검색은 묻기 전에 내놓는다", "Search that offers before it is asked"),
                    Text2("⌘K 또는 목록을 끝까지 당기면. 노트·지도·초안도 찾고 최근 연 것이 먼저. 빈칸이면 이어 읽기·읽었으니·다시 보기·이번 주 새로 — 각각 이유와 함께.",
                          "⌘K, or pull the list down past its top. Finds notes, maps and drafts too, the recently opened first. Empty, it offers Continue, Because you read, Revisit and New this week — each with its reason."),
                    action: .searchEverything
,
                    devices: [.mac, .ipad, .iphone]
                ),
                Entry(
                    Text2("논문 안의 낱말까지 찾는다", "Search that reads the papers"),
                    Text2("제목에 없고 9쪽 한 줄에만 있는 낱말도 찾는다. ⌘K에 'unlearning'을 치면 그 낱말이 적힌 논문들이 «논문 안에서»에 문장째로 뜨고, 고르면 그 논문의 그 줄로 간다. 본문은 한 번만 읽어 캐시에 두므로 처음만 몇 초, 다음부터는 즉시. 줄 끝에서 잘려 un- 과 learning으로 나뉜 낱말도 한 낱말로 본다.",
                          "A word that is nowhere in a title and on one line of page nine is found too. Type \u{201C}unlearning\u{201D} into ⌘K and the papers that say it appear under In the Papers, each with the sentence it says it in; choose one and the reader goes to that line. The text of each paper is read once and kept, so only the first search waits; a word broken across a line end — un- then learning — still counts as one word."),
                    demo: .search,
                    featured: true,
                    devices: [.mac, .ipad, .iphone]
                ),
                Entry(
                    Text2("인용은 논문의 구조를 데리고 온다", "A quotation brings the page's shape with it"),
                    Text2("⌘L로 노트에 넣은 구절은 세로줄이 선 인용이 되고, 논문에서의 생김새를 그대로 가지고 온다: 절 제목은 제목으로, 문단은 문단으로, 굵은 머리말은 굵게, 그리고 따로 선 수식은 제 줄에 번호(\\tag)까지 달고. 쪽수를 누르면 그 줄로 돌아가고, 인용문은 그냥 글이라 골라서 복사할 수 있다. 수식은 UltraCopy와 같은 눈으로 읽어 $…$로 들어온다 — 기호가 흩어진 산문이 아니라. 파일에는 평범한 마크다운 인용(>)으로 남는다.",
                          "A passage put into a note with ⌘L is a quotation with a rule down its side, and it brings the page's own shape: the section title is a title, paragraphs are paragraphs, a bold lead-in stays bold, and a displayed equation keeps its own line and its number (as \\tag). The page reference goes back to the line; the quoted words are ordinary text, so they can be selected and copied. The mathematics is read the way UltraCopy reads it and arrives as $…$ — not as the scattered symbols a PDF makes of it. In the file it is a plain Markdown block quote."),
                    demo: .passageLink,
                    devices: [.mac, .ipad, .iphone]
                ),
                Entry(
                    Text2("아이패드 · 아이폰", "iPad and iPhone"),
                    Text2("아이패드는 맥과 같은 리더에 연필 — 필기는 PDF에 잉크 주석으로 남아 맥에서도 보인다. 아이폰은 읽고 찾는 데 맞춰 리더 바에 배치·검색·표시가 있다.",
                          "The iPad has the Mac's reader with a pencil — ink lands in the PDF as annotations and shows on the Mac. The phone is for reading and finding, with layout, search and marks on the reader's bar.")
,
                    devices: [.ipad, .iphone]
                ),
            ],
            fixed: [
                Entry(
                    Text2("책 모드 여백", "Book-mode margins"),
                    Text2("펼침면이 가운데에 서고, 논문마다 여백이 같으며, 여백의 도장은 지워진다.", "The spread stands centred, margins match across papers, and the stamps in the margin are painted out.")
,
                    devices: [.mac]
                ),
                Entry(
                    Text2("환영 화면 크기", "Welcome sheet size"),
                    Text2("아이폰에서 맥 창 크기로 뜨던 환영 화면이 화면에 맞는다.", "The welcome sheet, which opened at the Mac window's size on the phone, fits the screen."),
                    devices: [.iphone]
                ),
                Entry(
                    Text2("Google Drive 폴더 선택", "Choosing a Google Drive folder"),
                    Text2("iOS의 Google Drive 파일 제공자는 폴더 선택을 지원하지 않아 '로드 중'에서 멈춘다. 첫 화면이 이를 말해 주고 iCloud Drive를 권한다.", "Google Drive's Files provider on iOS does not allow a folder to be chosen and loads without end; the first screen now says so and points to iCloud Drive."),
                    devices: [.ipad, .iphone]
                ),
                Entry(
                    Text2("펜 도구 바", "The pen tool strip"),
                    Text2("펜을 들면 제목 아래에 도구 줄이 나온다 — 노트 앱이 두는 자리에, 애플의 떠다니는 팔레트 대신. 되돌리기·다시하기, 펜·형광펜·지우개, 그리고 고른 도구의 빠른 색 셋과 굵기 셋. 도구를 한 번 더 누르면 그 도구의 설정(형광펜: 글자에 맞추기, 지우개: 하이라이트도 지우기, 손가락 그리기), 쓰고 있는 색·굵기를 한 번 더 누르면 그 자리에 다른 색·굵기를 넣는다. 형광펜은 글자 위에서는 맞춘 하이라이트, 글자 밑에서는 밑줄이 되고 — 끄면 그은 그대로. 펜은 언제나 손글씨. 지우개는 선을 통째로, 하이라이트도 함께. 읽기 모드에서 표시를 탭하면 색·지우기. 아이폰도 같은 줄, 손가락이 펜이다.",
                          "Take the pencil out and a strip of tools appears under the title — where a notebook keeps them, instead of Apple's floating palette. Undo and redo; pen, highlighter, eraser; then the chosen tool's three quick colours and three widths. Tap a tool again for its options (highlighter: fit to text; eraser: erase highlights too; draw with finger); tap the colour or width in use to put another in its place. The highlighter over words becomes a fitted highlight, under them an underline — off, it stays as drawn. The pen is always handwriting. The eraser takes strokes whole, highlights along with them. In reading mode a tap on a mark offers its colours and Remove. The phone has the same strip, with a finger for a pen."),
                    demo: .penTools,
                    devices: [.ipad, .iphone]
                ),
                Entry(
                    Text2("잉크는 사이드카가 진실", "The sidecar is where ink lives"),
                    Text2("잉크는 쪽마다 사이드카 하나에 살고, PDF 속 잉크 주석은 거기서 써 낸 사본이다. 파일에는 있는데 사이드카가 없는 잉크는 열 때 사이드카로 만든다. 그래서 어느 기기에서 그렸든 세 기기 모두 같은 선을 그리고, 지우고, 다시 그린다 — 맥은 캔버스가 없어도 같은 PencilKit으로 사이드카를 그려, 아이패드의 선이 몇 KB와 함께 온다.",
                          "Ink lives in one sidecar per page; the ink annotations in the PDF are a copy written from it. Ink in the file with no sidecar gets one on opening. So whichever device drew it, all three draw, erase and redraw the same strokes — the Mac, canvas or not, renders the sidecar with the same PencilKit, and an iPad stroke arrives with its few kilobytes."),
                    devices: [.mac, .ipad, .iphone]
                ),
                Entry(
                    Text2("아이패드 펜 필기", "Writing with the pencil on the iPad"),
                    Text2("PDFKit의 쪽 뷰가 터치를 받지 않아 그 위의 캔버스에 펜이 닿지 못했고, 스크롤 뷰가 펜 선을 스크롤로 가져갔다. 이제 쓰는 동안 펜은 캔버스로, 손가락은 스크롤로 간다(손가락 쓰기를 켜면 두 손가락이 스크롤).",
                          "PDFKit's page view took no touches, so the pencil never reached the canvas above it, and the scroll view took a pencil stroke as a scroll. While drawing, the pencil now goes to the canvas and a finger scrolls (two fingers, with finger drawing on)."),
                    devices: [.ipad]
                ),
                Entry(
                    Text2("구절은 인용으로, 노트는 링크로", "A passage is a quotation; a note is a link"),
                    Text2("읽다가 고른 구절과 다른 노트로 가는 링크가 같은 몸짓으로 보였다 — 둘 다 문장 속의 물든 토막이었다. 다른 것이다. 링크는 \"이것의 더 많은 것이 저기 있다\"고 말하고, 인용은 \"이 말은 내 것이 아니다, 7쪽에서 왔다\"고 말한다. 그래서 구절은 이제 제 문단을 갖는 인용으로 들어온다: 왼쪽에 줄, 옅은 바탕, 기울인 글씨, 그리고 밑에 쪽수. 눌러서 그 줄로 돌아가는 것은 그대로다. 파일에는 평범한 마크다운 인용(>)으로 남아 다른 편집기에서도 인용으로 보인다. 문장 가운데 떨어뜨린 구절은 여전히 칩이다 — 그건 원래 토막이 맞다. 아이폰과 아이패드에서는 ⌘L이 아무 데로도 가지 않고 있었는데(노트가 그 신호를 듣는 쪽이 맥밖에 없었다) 이제 거기서도 인용이 들어온다.",
                          "A passage chosen while reading and a link to another note were the same gesture to look at — both a tinted morsel inside a sentence. They are not the same thing. A link says \"there is more of this over there\"; a quotation says \"these words are not mine, they came from page seven\". So a passage now arrives as a quotation with a paragraph of its own: a rule down its left, a pale ground, the words set in italic, the page underneath. Pressing it still goes back to that line. In the file it is an ordinary Markdown block quote, so it reads as a quotation in any other editor too. A passage dropped mid-sentence is still a chip — that one really is a morsel. On the phone and the iPad ⌘L had been going nowhere at all (only the Mac was listening for it); the quotation lands there now as well."),
                    devices: [.mac, .ipad, .iphone]
                ),
                Entry(
                    Text2("노트 링크가 줄의 나머지를 삼킴", "A note link swallowing the rest of its line"),
                    Text2("[[노트]] 뒤에 같은 줄에서 구절을 인용하면, 링크의 이름표가 [[까지 열고 들어가 노트 이름도 그 뒤의 글도 구절도 통째로 하나의 링크가 됐다. 같은 자리에서 시작하는 둘 중에는 먼저 끝나는 쪽이 뜻한 것이다.",
                          "Cite a passage on the same line as a [[note]] and the link's label opened at the note's own bracket and ran to the passage at the end — note name, words between, and passage, all one link. Where two matches begin at the same character, the one that ends sooner is the one that was meant."),
                    devices: [.mac]
                ),
                Entry(
                    Text2("설정이 아이폰·아이패드의 설정답게", "Settings that look like settings on the phone and the iPad"),
                    Text2("맥이 옆에 세워 둔 일곱 쪽을, 손으로 쓰는 화면에서는 한 두루마리에 다 이어 붙여 놓았었다. 이제 같은 일곱 쪽이 일곱 줄이 되어 하나씩 열린다 — 이름도 기호도 맥과 같고, 줄 끝에는 지금 값이 적힌다(라이브러리·폴더 이름, 읽기·현재 배치). 없던 것도 생겼다: 기록(Log)은 아이폰·아이패드에 아예 없었고, 소개(About)는 판 번호 한 줄이었는데 이제 맥과 같은 실물 크기 소개다. 단축키는 키보드를 붙일 수 있는 아이패드에만, 읽기 전용으로. 폴더 칸에 통째로 들어가 카드 높이만큼 구멍을 내던 긴 경로는 이름만 남기고 밑으로 내렸고, 이름이 안 보이던 연락처 칸에 이름을 붙였으며, 쪽 배치·색조는 이제 리더의 것을 그대로 읽어 온다 — 목록에 없던 Glass가 여기에도 생겼고 'None'이 'Paper White'가 되었다.",
                          "The Mac stands its seven pages beside the page it is showing; on a touch screen they had all been sewn into one scroll. The same seven are now seven rows opened one at a time — the same names and symbols as the Mac, each with its value at the end (Library · the folder's name, Reading · the layout in use). Two were missing outright: the Log was not on the phone or the iPad at all, and About was a version number, where now it is the Mac's full-size introduction. The keys are on the iPad, which may have a keyboard, to read rather than to change. The long path that went into the Folder row and left a hole the height of the card now sits under the section with the folder's name in the row; the contact field, which showed only its placeholder, has its name back; and the layout and tint pickers read the reader's own cases — so Glass is offered here too, and \"None\" is called Paper White, as the page calls it."),
                    devices: [.ipad, .iphone]
                ),
                Entry(
                    Text2("어디서나 동기화 단추", "A sync button, on every device"),
                    Text2("표시와 잉크는 작은 파일로 오가고 iCloud가 가져올 때 온다 — 대개 몇 초, 가끔 여덟 초. 기다리는 동안 누를 것이 없었다. 이제 목록 바에 새로고침이 있고(⌘R), 책을 펴 목록이 물러난 아이패드에서는 AA 메뉴에도 있다. 누르면 iCloud에 아직 안 가져온 것을 청하고, 폴더를 다시 읽고, 열어 둔 논문에게 제 파일을 다시 보라고 이른다. 맥 메뉴의 '폴더에서 새로고침'도 같은 일을 하게 되어 ⌘R은 이제 하나다.",
                          "Marks and ink travel as small files and arrive when iCloud brings them — usually seconds, sometimes eight. There was nothing to press while waiting. There is now: a refresh on the list's bar (⌘R), and in the AA menu on the iPad when a book has sent the list away. It asks iCloud for what it has not brought, reads the folder again, and tells the open paper to look at its own files. The Mac's \"Refresh from Folder\" does the same errand now, so ⌘R means one thing."),
                    devices: [.mac, .ipad, .iphone]
                ),
                Entry(
                    Text2("당겨 내리면 무엇이 나오는지 먼저 말한다", "The pull says what it will open"),
                    Text2("논문 목록을 끝까지 당기면 서재 전체 검색이 뜬다 — 뜨기 전까지는 아무 말이 없어서, 목록이 튕겨 돌아오고 갑자기 창이 있었다. 이제 당기는 만큼 'Search Everything'이 따라 올라오고, 그 문구를 지나야 열린다. 멈출 수 있는 몸짓이 되었다. 세 기기 모두.",
                          "Pulling the paper list past its top opens the library-wide search — and nothing had said it would, so the list sprang back and a palette was suddenly there. The words \"Search Everything\" now come in with the pull, and going past them is what opens it, so the gesture is something you can stop doing. On all three."),
                    devices: [.mac, .ipad, .iphone]
                ),
                Entry(
                    Text2("검색을 열면 키보드가 먼저 올라옴", "The keyboard arriving before the search did"),
                    Text2("아이폰과 아이패드에서 검색을 열면 키보드가 곧장 올라와, 무엇을 이어 읽을지 내놓는 절반을 덮었다. 맥은 ⌘K를 누른 순간부터 타자를 칠 준비가 되어 있는 게 맞지만, 손으로 쓰는 화면에서는 먼저 보고 필요하면 칸을 누른다.",
                          "Opening the search on the phone or the iPad raised the keyboard at once, covering the half of the palette that offers what to read next. On the Mac the caret belongs in the field — ⌘K is a key you press in order to type — but on a touch screen you look first and tap the field if you want to type."),
                    devices: [.ipad, .iphone]
                ),
                Entry(
                    Text2("빈 선반이 검색 실패라고 말함", "An empty shelf saying the search had failed"),
                    Text2("아직 아무것도 별을 안 단 즐겨찾기 앞에서 '맞춤법을 확인하거나 다시 검색하세요'가 떴다. 선반마다 제 이유를 말한다 — 읽는 중으로 표시한 논문이 여기 모인다, 별을 달면 여기 있다.",
                          "\"Check the spelling or try a new search\" stood in front of Favorites, which nothing had been starred into yet. Each shelf now says why it is empty — papers you set to Reading wait here; star one and it will be here."),
                    devices: [.mac, .ipad, .iphone]
                ),
                Entry(
                    Text2("돋보기가 둘, 생김새는 하나", "Two magnifiers, one shape"),
                    Text2("리더 바의 돋보기는 이 논문을 찾고, 목록 바의 돋보기는 서재 전체를 뒤지는데 둘이 똑같이 생겨서 어느 쪽을 누르는지 알 수 없었다. 서재 쪽은 이제 목록과 돋보기가 함께 있는 기호다.",
                          "The magnifier on the reader's bar finds a word in this paper; the one on the list's bar looks through the whole library. They were the same shape, so pressing one was a coin toss. The library's is now a list with a magnifier over it."),
                    devices: [.mac, .ipad, .iphone]
                ),
                Entry(
                    Text2("책장이 소리 없이 바뀜", "A spread that changed without turning"),
                    Text2("아이패드의 책 모드는 쓸면 넘어가되 한 칸이 그냥 다른 칸으로 바뀌었다 — 넘어간 것이 아니라 잘못된 것처럼 보인다. 한 쪽 모드가 쪽 넘김 컨트롤러에서 받는 그 움직임을, 책은 층(layer)의 밀어내기로 받는다. 처음에는 그림 두 장을 찍어 옮겼는데, 올 펼침면의 그림을 찍으려면 그걸 통째로 그려 놓고 시작해야 해서 움직임이 있어야 할 자리에 멈칫이 들어갔다 — 지금은 렌더 서버가 이미 그려 둔 것을 그대로 민다.",
                          "The iPad's book turned on a swipe but cut from one spread to the next with no motion, which reads as a glitch rather than a page turning. The movement the single page gets from the page-turn controller comes to the book as a push on its own layer. Two snapshots were the first attempt: taking the picture of the spread about to arrive means drawing the whole of it before the animation can begin, and the pause landed exactly where the movement should have been. The render server already has it drawn, and now it does the pushing."),
                    devices: [.ipad, .iphone]
                ),
                Entry(
                    Text2("맥의 목차도 쪽 아래로", "The Mac's contents along the foot as well"),
                    Text2("목차가 기둥으로 서는 곳은 펼침면의 가운데 홈뿐이다. 이어 읽기와 한 쪽 모드에서는 쪽이 열을 가득 채우니, 그 한가운데 선 기둥은 찾아 주려던 글을 가린다. 이제 거기서는 아이패드처럼 쪽 아래를 가로지른다. (처음 고쳤을 때 맥에서만 여전히 한가운데 떴다 — 아래로 붙이라는 말은 붙일 벽이 있어야 듣는데, 손가락을 받는 투명한 층이 없는 맥에서는 겹이 판 크기로 오그라들어 붙을 데가 없었다.)",
                          "The only place a column of headings can stand is the gutter of a spread. In continuous and single-page the page fills the column, and a column down the middle of it covers the words it is meant to help you find — so there it lies along the foot, as it does on the iPad. (It kept appearing in the middle on the Mac after the first attempt: an instruction to sit at the bottom needs a bottom to sit at, and without the invisible layer that catches a dismissing touch the stack shrank to the panel and had none.)"),
                    devices: [.mac]
                ),
                Entry(
                    Text2("슬립박스에서 나올 수 없음", "No way out of the slip-box"),
                    Text2("아이패드에서 노트로 들어가면 서가를 여는 단추가 논문 목록과 함께 사라져, 다른 선반으로 갈 길이 없었다. 그 바는 목록의 것이 아니라 열의 것이다.",
                          "Walking into the notes on the iPad took the button that opens the shelves with it, and there was no way back to another shelf. That bar belongs to the column, not to the papers."),
                    devices: [.ipad, .iphone]
                ),
                Entry(
                    Text2("다른 논문을 열면 표시가 안 보임", "Marks invisible after opening a second paper"),
                    Text2("쪽 위의 겹(잉크 캔버스와 둥근 표시를 그리는 층)을 쪽 번호로만 기억해, 다음 논문의 1쪽이 앞 논문 1쪽의 겹을 물려받았다. 그래서 앞 논문의 잉크가 다음 논문 위에 그려지고, 하이라이트는 PDFKit에게 숨긴 뒤 아무도 그리지 않아 사라졌다 — 표시 목록에는 남은 채로. 이제 논문 하나에 겹 한 벌이고, 그릴 것이 없는 쪽에서는 숨기지 않는다.",
                          "The layer over a page — the ink canvas and the one that draws the rounded marks — was remembered by page number alone, so page 1 of the next paper inherited page 1 of the last. The previous paper's ink was drawn over the new one, and a highlight was hidden from PDFKit with nothing left to draw it: gone from the page, still in the list of marks. One paper now has one set of layers, and a page with nothing to draw its marks keeps PDFKit's."),
                    devices: [.ipad, .iphone]
                ),
                Entry(
                    Text2("책이 넘어가지 않음", "A book that would not turn"),
                    Text2("아이패드의 책 모드에는 쪽을 넘길 것이 없었다. 쪽 넘김 컨트롤러는 한 쪽씩만 보여 쓸 수 없고, 펼침면은 화면에 꽉 맞춰 스크롤할 여지도 없어 — 쓸어도 두 쪽이 몇 점 밀렸다 말았다. 이제 책에서는 쓸면 넘어간다. 확대한 펼침면은 천천히 끌면 그대로 움직인다.",
                          "Book mode on the iPad had nothing that turned a page: the page-turn controller shows one page and a spread is two, and the spread is fitted to the screen, leaving no room to scroll — a swipe moved the pages a few points and let go. A swipe now turns the book, while a deliberate drag still moves a spread that has been zoomed into."),
                    devices: [.ipad, .iphone]
                ),
                Entry(
                    Text2("목차는 쪽 아래에 길게", "The contents along the foot of the page"),
                    Text2("맥에서 목차는 펼침면의 가운데 홈에 서는 좁은 기둥이다. 손으로 읽는 화면에는 내줄 홈이 없어, 쪽 아래를 가로지르는 낮고 넓은 판으로 뜬다 — 제목이 접히지 않고 한 줄에 들어간다. 목록이 담긴 만큼만 높고, 쪽 세는 줄을 덮지 않는다. 쪽 아무 데나 누르면 닫힌다.",
                          "On the Mac the contents stands in the gutter of a spread, a narrow column. A touch screen has no gutter to give, so it comes as a low, wide panel across the foot of the page — a heading fits on one line. It is as tall as its headings need and no taller, and it keeps clear of the bar that counts the pages. A touch anywhere on the paper puts it away."),
                    devices: [.ipad, .iphone]
                ),
                Entry(
                    Text2("논문 안에서 찾기", "Finding a word in the paper"),
                    Text2("아이패드의 리더 바에는 서재 전체를 뒤지는 돋보기만 있고, 읽고 있는 논문에서 한 낱말을 찾을 방법이 없었다. 이제 리더 바의 돋보기는 이 논문이고(⌘F), 서재 전체는 목록 쪽의 돋보기와 AA 메뉴의 한 줄이다.",
                          "The iPad's reader bar carried a magnifier that searched the whole library and no way to find a word in the paper being read. The magnifier on the reader's bar now means this paper (⌘F); the library is the magnifier on the list and a line in the AA menu."),
                    devices: [.ipad, .iphone]
                ),
                Entry(
                    Text2("서가의 불이 옮겨 앉는다", "The lit shelf moves"),
                    Text2("어느 서가에 있는지를 칠하는 바탕이 한 줄에서 꺼지고 다른 줄에서 켜졌다. 이제 그 유리 한 장이 고른 줄로 미끄러져 간다 — 음악의 아래 단추들처럼. 어디에서 왔는지가 보인다.",
                          "The wash that says which shelf you are on went out on one row and came on in another. That one piece of glass now slides to the row you chose, the way the buttons along the foot of Music do — so you can see where you came from."),
                    devices: [.mac, .ipad, .iphone]
                ),
                Entry(
                    Text2("도구 설정이 잘림", "Tool options cut off"),
                    Text2("형광펜과 지우개의 설정 팝오버가 짧아 마지막 줄(손가락 그리기)이 모서리에 잘렸다 — 닿을 수 없는 설정은 없는 설정이다.",
                          "The highlighter's and eraser's options popover was too short and its last row — draw with finger — was cut in half by the edge. A switch you cannot reach is a setting that does not exist."),
                    devices: [.ipad, .iphone]
                ),
                Entry(
                    Text2("아이패드의 서가는 패널로, 인스펙터는 떠서", "The iPad's shelves as a panel, its inspector afloat"),
                    Text2("아이패드 화면은 열 셋을 둘 만큼 넓지 않다. 서가(범위·컬렉션·태그·저자)는 목록 열의 격자 단추로 Spotlight처럼 창 가운데에 떠서 나오고, 고르면 사라진다. 인스펙터는 오른쪽에서 쪽 위로 떠 들어온다 — 시트가 읽던 쪽을 가리던 대신. 목록은 시스템 토글로 숨기고 보인다. 툴바가 겹치던 것도 이렇게 풀렸다.",
                          "The iPad's screen has no room for three columns. The shelves — scopes, collections, tags, authors — come as a panel in the middle of the window, Spotlight-fashion, from the grid button on the list; pick one and it goes. The inspector floats in over the page from the right instead of a sheet that hid what you were reading. The list hides and shows with the system's own toggle. The overlapping toolbar came apart the same way."),
                    devices: [.ipad, .iphone]
                ),
                Entry(
                    Text2("형광펜이 아랫줄까지 칠함", "The highlighter spilling onto the next line"),
                    Text2("형광펜은 굵어서 한 줄을 따라 그은 선의 상자가 줄보다 크고, 이웃 줄에 걸쳤다. 이제 선의 가운데 띠로 어느 줄인지 정한다 — 한 줄을 그으면 한 줄이다.",
                          "A highlighter is wide: one stroke along one line made a box taller than the line, touching its neighbours. The line is now judged by the band at the stroke's centre — one line drawn, one line marked."),
                    devices: [.ipad, .iphone]
                ),
                Entry(
                    Text2("아이패드의 창이 맥처럼", "The iPad's window, like the Mac's"),
                    Text2("도구 단추 뒤의 유리 알약을 없애 맥처럼 평평하게. 쪽 표시줄은 열 너비에 맞춘 평면. 책 모드가 목록을 물리고 두 쪽을 너비에 꽉 채운다(단일 쪽에만 쪽 넘김 컨트롤러를 쓴다). 목록 열의 단추로 목록을 숨기고, 목록이 없을 때는 리더 바에 목록·AA·검색·인스펙터가 온다. 목차는 리더 바의 단추. PDF 추가가 아이패드에서 열린다. 글자를 선택하면 맥과 같은 색 막대가 뜬다 — 이름 대신 색으로.",
                          "The glass pills behind toolbar buttons are gone, flat as the Mac. The page bar is a flat strip the width of the column. Book mode steps the list aside and fills the width with two pages (the page-turn controller is kept for the single page only). A button on the list column hides the list; with the list away, the reader's bar carries list, AA, search and inspector. The table of contents is a button on the reader's bar. Adding PDFs opens on the iPad. Selecting text brings the Mac's colour bar — colours, not their names."),
                    devices: [.ipad, .iphone]
                ),
                Entry(
                    Text2("아이폰에 지운 잉크가 남음", "Erased ink lingering on the phone"),
                    Text2("아이패드에서 한 쪽의 선을 모두 지우면 사이드카가 사라지고, 아이폰은 그 순간 PDF에 남은 옛 사본을 다시 그렸다 — 20 MB PDF가 다시 올 때까지 일부가 남아 보였다. 이제 오버레이 아래에서는 PDF의 잉크 사본을 언제나 숨긴다.",
                          "Erase every stroke on a page on the iPad and its sidecar goes; the phone then drew the old copy left in the PDF, so some strokes lingered until the 20 MB PDF came again. The PDF's copy of the ink is now always hidden under an overlay."),
                    devices: [.iphone, .mac]
                ),
                Entry(
                    Text2("아이패드 잉크가 맥에서 안 보임", "iPad ink invisible on the Mac"),
                    Text2("PDFKit은 잉크 경로를 주석 상자 기준으로 받는데 쪽 좌표를 넘겨, 파일의 선이 상자 밖 두 배 자리에 쓰였다. 아이폰은 사이드카를 캔버스로 그려 눈치채지 못했고 맥은 아무것도 보지 못했다. 좌표를 고쳤고, 예전 파일은 다음 저장 때 다시 쓴다.",
                          "PDFKit takes an ink path relative to the annotation's box; handed page coordinates, it wrote each stroke at twice its position, outside the box. The iPhone drew its ink from the sidecar and never noticed; the Mac saw nothing. The coordinates are fixed, and older files are rewritten on their next save."),
                    devices: [.mac, .ipad]
                ),
                Entry(
                    Text2("아이패드 하이라이트 모서리", "Highlight corners on the iPad"),
                    Text2("PDFView가 쪽을 한 번 그려 둔 뒤라 파일의 네모난 표시가 둥근 것 밑에 남았다. 이제 쪽을 그리기 전에 표시를 넘겨받고, 바뀔 때마다 다시 그리게 한다.",
                          "The PDF view had painted the page before the flat marks were hidden, so a square stayed under each rounded one. Marks are taken over before the page is painted, and the page repainted when they change."),
                    devices: [.ipad]
                ),
                Entry(
                    Text2("iCloud 라이브러리가 비어 보임", "An iCloud library that looked empty"),
                    Text2("맥에서 만든 라이브러리를 아이패드·아이폰이 논문 0편으로 열었다. iOS의 iCloud는 숨김 폴더 .papertime 아래를 통째로 숨김으로 표시해 기록 폴더가 하나도 잡히지 않았다. 이제 이름으로 가려 62편이 그대로 온다.", "A library made on the Mac opened on the iPad and iPhone with no papers. iCloud on iOS flags everything under the hidden .papertime folder as hidden, so no record folder was listed. Records are now filtered by name, and the papers come across."),
                    devices: [.ipad, .iphone]
                ),
                Entry(
                    Text2("슬립박스 순서", "Slip-box order"),
                    Text2("노트는 쓴 순서로 고정되고 논문별로 묶인다.", "Notes stay in the order written, grouped by paper.")
,
                    devices: [.mac, .ipad, .iphone]
                ),
            ]
        ),
        Release(
            version: "0.1.0",
            date: Text2("2026년 9월", "September 2026"),
            note: Text2("첫 알파.", "The first alpha."),
            added: [
                Entry(
                    Text2("Ultracopy", "Ultracopy"),
                    Text2("⌘C는 수식을 글자 부스러기로 깨뜨린다. ⇧⌘C는 같은 문단에서 글은 그대로, 수식은 바로 쓸 수 있는 LaTeX으로 돌려준다.",
                          "⌘C spills an equation into loose characters. ⇧⌘C gives the same passage back with the words as words and the mathematics as LaTeX."),
                    action: .ultracopy,
                    demo: .ultracopy,
                    featured: true
                ),
                Entry(
                    Text2("책 읽기", "Reading as a book"),
                    Text2("마주 보는 두 쪽, ←→·스페이스·트랙패드로 넘기기, 아래에 쪽 번호와 진행도, 그리고 ⇧⌘L로 두 쪽 사이 여백에 뜨는 목차 — 절을 누르면 그리로 가고 목차는 남는다.",
                          "Two facing pages, turned by ← →, space or a swipe; page numbers and progress underneath; and ⇧⌘L floating the table of contents into the gutter — a section is one click, and the list stays."),
                    action: .floatingList,
                    demo: .bookReading,
                    featured: true
                ),
                Entry(
                    Text2("공명", "Resonance"),
                    Text2("읽기만 하면 된다: 보이는 쪽과 드문 낱말을 나누는 노트가 — 다른 논문에서 쓴 것이라도 — Notes 탭 맨 위에 올라온다. 파란 낱말이 나누는 말. 문장을 선택하면 ❝로 그 노트에 떨어뜨리고, 노트 아래 'Resonates with'에서 🔗 한 번이면 링크가 써진다. 아래 네 단계를 직접 해 보라.",
                          "Just read: notes that share the page's rarer words — from other papers — come up at the top of the Notes tab, the shared words in blue. Select a sentence and ❝ drops it into a note; under a note, 'Resonates with' and one 🔗 writes the link. Do the four steps below."),
                    demo: .resonance,
                    featured: true
                ),
                Entry(
                    Text2("검색", "Search"),
                    Text2("⌘K는 논문·노트·저자를 한 칸에서 찾고, ⌘F는 열린 논문 안을 찾는다.",
                          "⌘K finds papers, notes and authors from one field; ⌘F searches inside the open paper."),
                    action: .searchEverything,
                    demo: .search
                ),
                Entry(
                    Text2("4-패널 창", "Four-pane window"),
                    Text2("사이드바·목록·논문·인스펙터가 각자 자기 키로 숨는다. 패널 사이의 틈을 끌면 크기가 바뀐다.",
                          "Sidebar, list, paper and inspector, each hiding on its own key. The gap between two of them resizes them."),
                    action: .sidebar,
                    demo: .panes
                ),
                Entry(
                    Text2("PDF 주석", "PDF annotations"),
                    Text2("형광펜과 밑줄이 파일 자체에 기록된다. 미리보기·아이패드·다른 어떤 PDF 앱에서 열어도 그대로 보인다.",
                          "Highlights and underlines are written into the file. They show up in Preview, on an iPad, in any PDF reader."),
                    action: .highlight,
                    demo: .annotations
                ),
                Entry(
                    Text2("둥근 표시", "Rounded marks"),
                    Text2("형광펜은 끝이 둥글고 글자가 살 만큼 연하다. 수식이 든 줄에서도 상자가 줄 높이만큼 자라지 않고 글자에 딱 맞는다 — 사람이 그은 것처럼. 밑줄·취소선은 짙다. 마우스를 올리면 밝아지고 얇은 테두리가 생긴다. 노트의 인용구 칩도 같은 모양 — 파일은 그대로 두고 이 앱이 그리는 법만 바꾼 것이라 다른 PDF 앱에는 없는 생김새다.",
                          "Highlights have rounded ends and stay pale enough to read through, and on a line with a formula the band fits the letters rather than growing to the line's height — like a stroke drawn by hand. Underlines and strikes are dark. Under the pointer a mark brightens and gains a thin edge. Quotation chips in notes wear the same shape. The file is untouched — only the drawing is ours, which is why no other PDF app looks like this."),
                    demo: .annotations
                ),
                Entry(
                    Text2("책 모드", "Book mode"),
                    Text2("⌘3이면 1·2쪽이 마주 보며 창을 채우고 ←→·스페이스·트랙패드로 넘긴다. 어떤 논문이든 — 스캔한 교과서까지 — 쪽은 글에 맞춰 잘려 좌우 여백이 같고 가운데 여백은 늘 같은 폭이며, 여백에 세로로 찍힌 arXiv 도장은 지워진다. 아래에 쪽 번호와 진행도. ⌘1 연속 스크롤, ⌘2 한 장씩. 배치를 바꿔도 보던 쪽은 그대로다.",
                          "⌘3 fills the window with pages 1 and 2 facing; ← →, space and a swipe turn them. Whatever the paper — a scanned textbook included — each page is cropped to its text, so the margins match on both sides and the gutter is always the same width, and the arXiv stamp running up the margin is painted out. Page numbers and progress underneath. ⌘1 continuous, ⌘2 single page. Changing layout keeps the page you were on."),
                    action: .layoutBook,
                    demo: .book
                ),
                Entry(
                    Text2("목차 팝업", "Table of contents"),
                    Text2("⇧⌘L이면 목차가 페이지 위에 좁고 길게 뜬다 — 책 모드에서는 두 쪽 사이 여백에, 글자를 가리지 않게. PDF에 목차가 없거나 망가져 있으면 쪽에서 제목을 읽어낸다: 크기와 굵기, 번호, 문단 머리의 굵은 글까지. 제목 속 수식은 논문에 찍힌 그대로 그림으로 들어간다. 절을 누르면 그리로 가고, Esc나 다른 곳을 누르기 전까지 남는다. 단추는 없다. 키 하나다.",
                          "⇧⌘L floats the table of contents over the page, narrow and tall — in a book, in the gutter between the pages, covering no words. When the PDF has no outline, or a broken one, the headings are read off the pages: by size and weight, by number, down to the bold words a paragraph opens with. Mathematics in a heading comes in as a picture of itself, as the paper set it. Click a section to go there; it stays until Escape or a click elsewhere. No button; one key."),
                    action: .floatingList
                ),
                Entry(
                    Text2("논문에 집중", "Focus on the paper"),
                    Text2("⇧⌘F 한 번에 나머지 패널이 비켜서고 논문만 남는다. 목록은 구석의 단추로 불러내고, 나올 때 열려 있던 것을 그대로 돌려준다.",
                          "One ⇧⌘F and the other panes step aside, leaving the paper. The list waits behind a button in the corner; what was open comes back on the way out."),
                    action: .focus,
                    demo: .focus
                ),
                Entry(
                    Text2("인용구 링크", "Passage links"),
                    Text2("선택한 글을 노트로 보내면 둥근 인용구로 앉고, 누르면 그 글이 있던 페이지의 정확한 자리로 돌아간다.",
                          "Send a selection to a note and it lands as a rounded quotation. Click it to jump back to the exact spot on the page."),
                    action: .linkToNote,
                    demo: .passageLink
                ),
                Entry(
                    Text2("슬립박스", "Slip-box"),
                    Text2("노트는 한 폴더에 모여 살고 [[링크]]로 서로 잇는다. 나를 가리키는 노트는 아래에 모인다. 전부 평범한 Markdown 파일이다.",
                          "Notes live in one folder, joined by [[links]], with backlinks collected underneath. Plain Markdown files throughout."),
                    action: .newNote,
                    demo: .slipBox
                ),
                Entry(
                    Text2("인라인 LaTeX", "Inline LaTeX"),
                    Text2("노트에 $x^2$처럼 쓰면 쓰는 대로 조판된다. 저장되는 것은 여전히 원문이라 다른 편집기에서도 열린다.",
                          "Write $x^2$ in a note and it is set as you type. What is saved is still the source.")
                ),
                Entry(
                    Text2("연결 그래프", "Connection graph"),
                    Text2("인용·공저자·컬렉션, 그리고 내 노트가 이은 것으로 라이브러리를 그린다. 범례에서 선을 끄면 그게 곧 질문이 된다.",
                          "Draws the library by citation, author, collection and your own notes. Switching a line off in the legend is how you ask a question."),
                    demo: .graph
                ),
                Entry(
                    Text2("서지 자동 인식", "Metadata extraction"),
                    Text2("제목·저자·연도를 논문에서 읽어낸다. 확신이 없으면 조용히 저장하지 않고 Needs Review로 남긴다.",
                          "Title, authors and year are read from the paper. What it is unsure of is left as Needs Review rather than saved quietly."),
                    action: .resolveMetadata
                ),
                Entry(
                    Text2("BibTeX 내보내기", "BibTeX export"),
                    Text2("선택한 논문만, 또는 라이브러리 전체를 .bib로. 인용 키는 따로 복사할 수 있다.",
                          "The selection or the whole library as .bib. Citation keys can be copied on their own."),
                    action: .exportBibTeX
                ),
                Entry(
                    Text2("단축키 편집·검색", "Editable, searchable shortcuts"),
                    Text2("모든 키를 바꿀 수 있고, 기능 이름으로도 키로도 찾을 수 있다. 뭘 눌렀는지 모를 때 \"cmd\"를 쳐보면 된다.",
                          "Every key can be changed, and found by name or by key — type \"cmd\" when you do not know what you pressed.")
                ),
                Entry(
                    Text2("폴더가 곧 라이브러리", "The folder is the library"),
                    Text2("논문은 내가 고른 폴더에 평범한 파일로 있다. iCloud Drive나 구글 드라이브 안에 두면 동기화는 이미 해결돼 있다.",
                          "Papers stay as ordinary files in a folder you chose. Put it in iCloud Drive or Google Drive and syncing is already solved.")
                ),
            ],
            fixed: []
        ),
    ]

    /// Everything, by where you are when you want it.
    static let groups: [Group] = [
        Group(Text2("읽기", "Reading"), symbol: "doc.text", features: [
            Feature(Text2("논문 안에서 찾기", "Find in the paper"),
                    Text2("열려 있는 PDF를 검색하고 결과를 하나씩 넘긴다.", "Search the open PDF and step through the matches."), action: .findInDocument),
            Feature(Text2("전체 검색", "Search everything"),
                    Text2("논문·노트·저자·컬렉션·명령을 한 칸에서. 제목에 없는 낱말은 «논문 안에서»가 본문에서 찾아 문장째로 보여 주고, 고르면 그 줄로 간다. 목록을 끝까지 당겨도 열린다.", "Papers, notes, authors, collections, commands, from one field. A word that is in none of the titles is looked for in the text — In the Papers shows the sentence it is in, and choosing it goes to that line. Pull the list down to open it."), action: .searchEverything),
            Feature(Text2("페이지 배치", "Page layout"),
                    Text2("연속 스크롤, 한 장씩, 또는 두 장 펼침. AA 메뉴에 있고, ⌘1·⌘2·⌘3으로도 바꾼다. 책에서는 ←→로 장을 넘긴다.", "Continuous scrolling, single page, or a two-page spread. In the AA menu, and on ⌘1, ⌘2 and ⌘3. In a book, ← and → turn the page."), action: .layoutBook),
            Feature(Text2("페이지 색", "Page tint"),
                    Text2("흰 종이, 세피아, 어둡게 — 그리고 Glass는 종이의 흰색을 걷어내 글자가 창 위에 앉게 한다. AA 메뉴에 있다.", "Paper white, sepia, dimmed — or Glass, which drops the page's white so it sits on the window. In the AA menu.")),
            Feature(Text2("논문에 집중", "Focus on the paper"),
                    Text2("나머지가 비켜선다. 절을 옮길 때는 ⇧⌘L로 목차를 불러낸다.", "Everything else steps aside; ⇧⌘L brings the table of contents when you want another section."), action: .focus),
            Feature(Text2("목차", "Table of contents"),
                    Text2("PDF가 가진 목차를 페이지 위에 띄운다. 절을 누르면 그리로.", "The PDF's own outline, floated over the page. Click a section to go there."), action: .floatingList),
            Feature(Text2("쪽 그림으로 넘기기", "Turn by the look of the pages"),
                    Text2("같은 창(⇧⌘L)의 «쪽» 칸. 모든 쪽을 작게 세로로 늘어놓고, 누르면 그 쪽으로 간다. 지금 보는 쪽에는 테두리가 있다. 제목을 하나도 찾지 못한 PDF — 스캔한 계약서나 모든 제목이 «1장»인 안내서 — 는 이 칸으로 바로 열린다.",
                            "The Pages tab of the same panel (⇧⌘L): every page, small, in a column; click one to go there, and the page you are on is ringed. A PDF whose headings could not be read — a scanned contract, a handbook whose every heading is \"Chapter 7\" — opens straight to it."), action: .floatingList),
            Feature(Text2("이동", "Move about"),
                    Text2("다음·이전 페이지, 다음·이전 논문, 그리고 지나온 자리로 뒤로·앞으로.", "Next and previous page, next and previous paper, and back and forward through where you have been."), action: .nextPage),
        ]),
        Group(Text2("표시하기", "Marking"), symbol: "highlighter", features: [
            Feature(Text2("선택한 곳에 형광펜", "Highlight the selection"),
                    Text2("마지막에 쓴 색으로, PDF 안에 기록된다.", "Written into the PDF, in the colour you last used."), action: .highlight),
            Feature(Text2("선택한 곳에 밑줄", "Underline the selection"),
                    Text2("같은 방식으로, 글자 아래 선으로.", "The same, as a line under the words."), action: .underline),
            Feature(Text2("Ultracopy", "Ultracopy"),
                    Text2("선택한 부분을 수식은 LaTeX으로 바꿔 복사한다.", "Copy the selection with its formulas as LaTeX."), action: .ultracopy),
            Feature(Text2("수식 올가미", "Formula lasso"),
                    Text2("사각형을 그리면 그 안의 수식에 딱 맞게 잡혀요. ⇧⌘C로 LaTeX, ⌘L로 노트에.", "Draw a rectangle and it snaps to the formula inside. ⇧⌘C for LaTeX, ⌘L for the note."), action: .lasso),
            Feature(Text2("표시 목록", "The marks list"),
                    Text2("논문 안의 모든 표시를 종류별로. 인스펙터의 Marks 탭에 있고, 누르면 그 자리로 간다.", "Every mark in the paper, filtered by kind, in the inspector's Marks tab. Click one to go to it.")),
            Feature(Text2("다른 앱이 남긴 필기", "Ink from other apps"),
                    Text2("다른 앱이 PDF에 남긴 손글씨를 그대로 보여주고, 그 위에 그리기 전까지 건드리지 않는다.", "Freehand drawing another app left in the PDF is shown and left alone until you draw over it.")),
            Feature(Text2("프레임·묶음·오토 레이아웃", "Frames, groups, auto layout"),
                    Text2("F로 프레임, ⌘G로 묶음, ⇧A로 오토 레이아웃. 위치·크기·간격은 오른쪽 인스펙터에서 숫자로.", "F for a frame, ⌘G to group, ⇧A for auto layout. Position, size and gap as numbers in the inspector on the right."), action: .draw),
            Feature(Text2("맥에서 그리기", "Drawing on the Mac"),
                    Text2("펜을 들면 쪽 위에 도구 줄: 펜·형광펜·지우개와 네모·동그라미·화살표·선·글, 한 글자 키. 펜 선은 아이패드와 같은 잉크로.", "Take the pencil out and a tool rack floats over the page: pen, highlighter, eraser, and rectangle, ellipse, arrow, line, text, one letter each. Pen strokes are the iPad's ink."), action: .draw),
            Feature(Text2("도형·화살표·글 카드", "Shapes, arrows, text cards"),
                    Text2("구부러지는 화살표, 글이 든 상자, 배경과 테두리가 있는 카드, 손글씨 둘레의 테두리(B). 옮기고, 크기를 바꾸고, 스타일을 바꾸고, ⌘Z. PDF에는 표준 주석으로 기록된다.", "Arrows that bend, boxes with words in them, cards with a background and a border, a frame round handwriting (B). Move, resize, restyle, ⌘Z. Written into the PDF as standard annotations.")),
        ]),
        Group(Text2("노트", "Notes"), symbol: "note.text", features: [
            Feature(Text2("새 노트", "A new note"),
                    Text2("노트 하나에 생각 하나. 어느 논문을 읽던 중이었는지 기억한다.", "One thought per note. It remembers which paper you were reading."), action: .newNote),
            Feature(Text2("선택한 구절을 노트로", "Link the selection to a note"),
                    Text2("인용구로 들어가고, 누르면 그 페이지로 돌아간다.", "The passage arrives as a quotation you can click to return to the page."), action: .linkToNote),
            Feature(Text2("쪽에서 노트로", "From the page to the note"),
                    Text2("인용한 구절을 쪽 위에 연하게 칠한다. 누르면 그 인용이 있는 노트가 열린다.", "A quoted passage is tinted on the page; click it to open the note at the quotation.")),
            Feature(Text2("노트끼리 잇기", "Link notes to each other"),
                    Text2("[[ 를 치면 다른 노트를 부른다. 나를 가리키는 노트는 읽고 있는 노트 아래에 모인다.", "Type [[ to reach for another note. What links back is listed under the one you are reading.")),
            Feature(Text2("태그", "Tags"),
                    Text2("#이렇게 쓴다. 슬립박스가 모아준다.", "Write #like-this. The slip-box collects them.")),
            Feature(Text2("Markdown과 LaTeX", "Markdown and LaTeX"),
                    Text2("쓰는 대로 조판된다. $x^2$는 수식이 되고, 저장되는 것은 여전히 원문이다.", "Both are set as you write them. $x^2$ becomes mathematics; the source is still what is saved.")),
            Feature(Text2("LaTeX 환경과 식 번호", "LaTeX environments and numbers"),
                    Text2("\\begin{align}, cases, 행렬, \\[…\\]를 논문 원고처럼 적어요. 번호는 노트 맨 위부터 세고, \\eqref{…}가 \\label을 붙인 식을 가리켜요.", "Write \\begin{align}, cases, the matrices and \\[…\\] as a paper's source does. Numbers count from the top of the note, and \\eqref{…} points to a labeled formula.")),
            Feature(Text2("LaTeX 단축 입력", "LaTeX Shortcuts"),
                    Text2("Obsidian의 Latex Suite와 같아요. 수식 안에서 //는 분수, x1은 x_{1}, sr은 제곱이 되고 Tab은 다음 칸으로 가요. 글 카드에서도 돼요.", "The same as Latex Suite in Obsidian: inside math, // is a fraction, x1 is x_{1}, sr a square, and Tab moves to the next field. Text cards too.")),
            Feature(Text2("코드 블록", "Code blocks"),
                    Text2("```와 언어 이름으로 열면 코드 편집기처럼 보여요. 언어 이름, 복사 단추, 줄 번호, Xcode의 색이 붙고, Return·Tab이 코드처럼 들여 써요.", "Open a block with ``` and a language and it looks like a code editor: the language, a Copy button, line numbers and Xcode’s colours. Return and Tab indent as code does.")),
            Feature(Text2("원문 보기", "Raw"),
                    Text2("</> 버튼이 노트를 Markdown 그대로 보여준다. 링크나 수식을 손으로 고칠 때 쓴다.", "The </> button shows the note as Markdown, for fixing a link or a formula by hand.")),
        ]),
        Group(Text2("라이브러리", "The library"), symbol: "books.vertical", features: [
            Feature(Text2("라이브러리를 여러 개 열어 두기", "Several libraries at once"),
                    Text2("""
                        사이드바 맨 위 «라이브러리»에서 «라이브러리 더하기…»로 폴더를 더 연다. 열어 둔 \
                        폴더의 PDF가 한 목록에 함께 보이고, 이름을 누르면 그 폴더만 본다. 파일은 \
                        옮기지 않는다 — 폴더마다 제 .papertime을 갖고 있어서 연결을 해제해도 그 폴더는 \
                        있던 그대로다. 논문을 더하면 지금 보고 있는 폴더로 들어간다. 이름 옆 아이콘이 \
                        그 폴더가 클라우드에 있는지 이 맥에 있는지 말해 준다.
                        """,
                        """
                        Add one under Libraries at the top of the sidebar. Every folder's PDFs appear \
                        in one list, and clicking a name shows only that folder. Nothing is moved: \
                        each folder keeps its own .papertime, so disconnecting leaves it exactly as \
                        it was. A paper added while a folder is showing goes into that folder. The \
                        icon beside a name says whether the folder is in a cloud or on this Mac.
                        """)),
            Feature(Text2("노트·태그·컬렉션은 그 폴더 안에", "Notes, tags and collections live in their folder"),
                    Text2("""
                        논문에 대해 쓴 노트는 그 논문이 있는 폴더에 쓴다. 태그와 컬렉션도 그 이름을 입은 \
                        논문이 있는 폴더마다 적어 둔다. 그래서 폴더 하나를 다른 컴퓨터로 가져가면 표시도 \
                        필기도 노트도 태그도 그대로 딸려 가고, 연결을 해제하면 그 폴더의 것만 목록에서 \
                        빠진다. 같은 이름을 두 폴더가 쓰면 목록에는 한 줄로 보인다. 논문 없이 쓴 노트와 \
                        지도·초안은 갈 폴더가 없으니 앱이 제 폴더(Application Support 안 Notes)에 둔다 — \
                        폴더를 뽑아도 안 사라지는 대신, 기기 사이를 따라다니지는 않는다.
                        """,
                        """
                        A note about a paper is written in the folder that paper is in, and a tag or \
                        a collection is written in every folder whose papers wear it. So a folder \
                        carried to another machine arrives whole — marks, handwriting, notes, tags — \
                        and disconnecting one here takes only its own. A name two folders use shows \
                        once. A note about no paper, and every map and draft, goes in a folder of the \
                        app's own (Notes, in Application Support): nothing you disconnect can take \
                        it, and in exchange it does not follow you between machines.
                        """)),
            Feature(Text2("폴더 연결 해제", "Disconnect a folder"),
                    Text2("폴더 이름을 오른쪽 클릭해 «연결 해제». 목록에서 빠질 뿐 파일도 기록도 그대로고, 같은 폴더를 다시 더하면 표시와 필기와 노트까지 그대로 돌아온다.",
                            "Right-click a folder and choose Disconnect. Its papers leave the list; the files and their records stay. Add it again and the marks, the handwriting and the notes come back with it.")),
            Feature(Text2("파일 이름 고치기", "Rename the file"),
                    Text2("인스펙터의 «파일» 칸에 이름을 적고 Return. 디스크의 PDF 이름이 바뀐다. «.pdf»는 안 적어도 붙는다. 표시·필기·노트는 논문의 번호를 따라다녀서 움직이지 않는다.",
                            "Type a name in the inspector's File field and press Return: the PDF is renamed on disk. Leave the .pdf off and it is kept for you. Marks, handwriting and notes follow the paper's identifier and do not move.")),
            Feature(Text2("논문 추가", "Add papers"),
                    Text2("PDF를 끌어다 놓거나, 이 키로.", "Drag PDFs in, or use this."), action: .addPapers),
            Feature(Text2("논문인지 일반 문서인지", "A paper, or a document"),
                    Text2("""
                        PDF를 더하면 인스펙터가 한 번 묻는다 — 논문인가요, 일반 문서인가요. \
                        앱이 먼저 짐작해서 하나를 골라 두니 대개 그대로 누르면 된다(안에 DOI나 \
                        arXiv 번호가 있으면 논문, 없으면 초록과 참고문헌이 둘 다 있을 때만 논문). \
                        논문이라고 하면 예전처럼 서지를 찾아 채우고 비슷한 후보를 보여준다. \
                        일반 문서라고 하면 학술지·권·호·DOI·인용 키 칸이 사라지고 펴낸 곳·해·종류·파일만 남으며, \
                        등록기관에 묻지도 않는다 — 계약서 제목이 밖으로 나갈 일이 없다.
                        """,
                        """
                        Adding a PDF asks once, in the inspector: a paper, or a document? \
                        The app has already guessed one of them, so it is usually one press — \
                        a DOI or an arXiv identifier inside means a paper, and without one it \
                        takes an abstract and a reference list together. Say paper and the record \
                        is looked up and the near matches offered, as before. Say document and the \
                        journal, volume, issue, DOI and citation key go away, leaving where it came \
                        from, its year, its kind and its file — and nothing is asked of a registrar, \
                        so a contract's title never leaves the machine.
                        """)),
            Feature(Text2("종류를 나중에 바꾸기", "Changing that answer"),
                    Text2("잘못 눌렀으면 도구 막대의 ⋯ 메뉴에서 «종류»를, 또는 목록에서 그 줄을 오른쪽 클릭해 바꾼다. 한 번 정하는 것이라 폼에는 두지 않았다.",
                            "Pressed the wrong one? Change it under Kind in the ⋯ menu in the toolbar, or by right-clicking the row in the list. It is decided once, so it does not stand in the form.")),
            Feature(Text2("논문 선반과 문서 선반", "Papers and documents in the shelf"),
                    Text2("라이브러리에 둘 다 있으면 사이드바에 «논문»과 «문서» 줄이 생긴다. 논문만 있으면 예전 그대로다. «살펴볼 것»에는 논문만 올라온다 — 등록기관이 안내서에 대해 할 말은 없다.",
                            "Once a library holds both, the sidebar gets a Papers row and a Documents row; a library of nothing but papers looks as it did. Needs Review holds only papers: no registrar has an opinion about a manual.")),
            Feature(Text2("서지 정보", "Metadata"),
                    Text2("제목·저자·연도를 논문에서 읽는다. 확신이 없는 것은 조용히 저장하지 않고 Needs Review로 남긴다.", "Title, authors and year are read from the paper. What it is unsure of is marked Needs Review rather than saved quietly.")),
            Feature(Text2("빠진 서지 정보 채우기", "Resolve missing metadata"),
                    Text2("아직 확신이 없는 것들을 다시 살펴본다.", "Looks again at everything still unsure."), action: .resolveMetadata),
            Feature(Text2("컬렉션과 태그", "Collections and tags"),
                    Text2("사이드바에서 손으로 정리한다.", "Filed by hand, in the sidebar.")),
            Feature(Text2("BibTeX 내보내기", "Export BibTeX"),
                    Text2("선택한 것만, 또는 라이브러리 전체.", "The selection or the whole library."), action: .exportBibTeX),
            Feature(Text2("인용 키 복사", "Copy the citation key"),
                    Text2("쓰고 있는 논문에 붙여 넣기 위한 것.", "For pasting into a paper you are writing."), action: .copyCitationKey),
            Feature(Text2("폴더에서 새로 읽기", "Refresh from the folder"),
                    Text2("밖에서 폴더에 넣은 것을 찾아온다.", "Picks up anything added to the folder from outside."), action: .refreshFolder),
        ]),
        Group(Text2("창", "The window"), symbol: "sidebar.left", features: [
            Feature(Text2("네 개의 패널", "Four panes"),
                    Text2("사이드바, 목록, 논문, 인스펙터. 각자 자기 키로 숨고, 패널 사이의 틈을 끌면 크기가 바뀐다.", "The sidebar, the list, the paper and the inspector. Each hides on its own key; the gap between two of them resizes them."), action: .sidebar),
            Feature(Text2("모든 키를 바꿀 수 있다", "Every key can be changed"),
                    Text2("이 앱의 모든 명령이 설정에 있고, ⌘, 자신만 빼면 고정된 것이 없다.", "Every command in this app is in Settings, and none of them is fixed except ⌘, itself.")),
            Feature(Text2("단축키를 이름으로도 키로도 찾기", "Search shortcuts by name or by key"),
                    Text2("설정 → Shortcuts. 기능 이름을 알면 키를 찾고, 키만 알면 그걸 가진 기능을 찾는다 — 뒤쪽이 보통 불가능한 쪽이다. ⌘F처럼 기호로 쳐도 되고 \"cmd\"처럼 말로 쳐도 된다.",
                            "Settings → Shortcuts. Knowing the name finds the key; knowing the key finds what owns it — and the second is the one that is usually impossible. Type it as it is drawn (⌘F) or as it is spoken (\"cmd\").")),
            Feature(Text2("설정은 왼쪽에서 고른다", "Settings has pages"),
                    Text2("라이브러리·서지·BibTeX·읽기·단축키·정보. 한 화면을 끝없이 내리는 대신 찾는 곳으로 바로 간다.", "Library, Metadata, BibTeX, Reading, Shortcuts and About — rather than one scroll with all of it in.")),
            Feature(Text2("열린 논문 선반", "The Open Papers shelf"),
                    Text2("쓴 논문이 남는 선반이다. 쪽을 클릭해 들어가거나 나란히 놓으면 남고, 그냥 훑어본 것은 다음 논문을 보면 빠진다 — 편집기의 미리보기 탭과 같다. ⇧⌘O로 쪽 위에 띄우고, 한 줄을 창 밖으로 끌면 그 논문만 담은 창이 된다.",
                            "The shelf of what you have used. Click into a paper, or put it beside another, and it stays; one merely looked at leaves when the next is shown — the rule an editor's preview tab follows. ⇧⌘O floats it over the page, and a row dragged out of the window becomes a window of its own."), action: .openPapers),
            Feature(Text2("핀은 직접 꽂는 것", "The pin is yours"),
                    Text2("목록 줄 앞의 핀은 사람이 누른 것만 켜진다. 앱이 «쓰는 중»으로 남겨 두는 것은 선반에만 보이고 핀을 켜지 않는다 — 읽었다고 핀이 꽂히면 그건 핀이 아니다. 핀을 한 번 더 누르면 그 논문을 닫는다.",
                            "The pin at the head of a row lights only for what you pinned. What the app keeps because you were using it shows on the shelf and nowhere else — a pin that appears by itself is not a pin. Press it again to close the paper.")),
        ]),
    ]

    struct Release: Identifiable {
        let version: String
        let date: Text2
        let note: Text2
        let added: [Entry]
        /// Taken out. Empty in the first release, which took nothing out.
        var removed: [Entry] = []
        let fixed: [Entry]
        var id: String { version }
    }

    /// One line of a changelog: a keyword to scan, and what it means when you
    /// stop to look.
    struct Entry: Identifiable {
        let title: Text2
        let detail: Text2
        var action: ShortcutAction?
        /// A small working model of the feature, shown under the sentence.
        ///
        /// Only on the entries where a sentence genuinely does not land —
        /// what "the passage comes back as a chip" means is one drag and one
        /// keystroke, and a paragraph about it is worse than three seconds of
        /// it happening.
        var demo: Demo?
        /// Marked out in the log the way it is in the introduction.
        var featured = false
        /// Where the change landed. Everything is the Mac's unless it says
        /// otherwise; a change made on several at once carries several.
        var devices: [Device] = [.mac]
        var id: String { title.en }

        init(
            _ title: Text2, _ detail: Text2,
            action: ShortcutAction? = nil, demo: Demo? = nil, featured: Bool = false,
            devices: [Device] = [.mac]
        ) {
            self.title = title
            self.detail = detail
            self.action = action
            self.demo = demo
            self.featured = featured
            self.devices = devices
        }
    }

    enum Device: String, CaseIterable, Identifiable {
        case mac, ipad, iphone
        var id: String { rawValue }
        var label: String {
            switch self {
            case .mac: "Mac"
            case .ipad: "iPad"
            case .iphone: "iPhone"
            }
        }
        var symbol: String {
            switch self {
            case .mac: "macbook"
            case .ipad: "ipad"
            case .iphone: "iphone"
            }
        }
    }

    /// The demonstrations the app knows how to draw.
    ///
    /// The same six are used in two sizes: small, under a line of the log,
    /// and full size in About, where there is room to make them the real
    /// thing rather than a diagram of it.
    enum Demo: String, Identifiable, CaseIterable {
        /// A page at night two ways — inverted, photographs and all, and as
        /// Paper Time draws it — with the tints under it to try.
        case nightPage
        /// The report sheet: a screenshot already taken, marked up with the
        /// app's own pen, and the public row it is about to become.
        case feedback
        /// The list on the download page, and a check mark that is the issue
        /// being closed rather than a picture of one.
        case together
        /// The same window, in the two languages it speaks.
        case twoLanguages
        /// A mark on the page and its row in the inspector, either one
        /// reaching the other.
        case annotations
        /// Four panes, each hiding on its own key.
        case panes
        /// A selection leaving the page and landing in a note as a quotation.
        case passageLink
        /// What a copied passage looks like on the clipboard.
        case ultracopy
        /// Notes linking to each other, and what links back.
        case slipBox
        /// The library drawn by four kinds of connection, with the legend
        /// switching them off.
        case graph
        /// One field over the window that finds papers, notes, authors,
        /// collections, tags and commands.
        case search
        /// Two pages across, turned with the arrows.
        case book
        /// The spread with its page numbers, its progress, and the contents
        /// floating in the gutter.
        case bookReading
        /// The window with everything but the paper gone.
        case focus
        /// A page being read, and beside it the notes from other papers that
        /// echo it, named with the words they share.
        case resonance
        /// Notes piling up on one subject, the squeeze noticed, and the map
        /// they become — a board of cards, with the door open.
        case atlas
        /// A draft filled from passages and notes, and what comes out: LaTeX
        /// with its citations, and the .bib to go with it.
        case express
        /// A Mac and an iPad side by side; a mark made on one lands on the
        /// other a moment later, by way of the folder.
        case sync
        /// A marker stroke over words, kept as drawn or fitted to the words.
        case penTools
        /// The Mac's drawing layer beside a plain reader's box and note
        /// icon: a card with words, a bent arrow that follows it when it is
        /// dragged, a frame round handwriting, and the row of one-key tools.
        case sketch
        /// A frame with three cards in it, and the auto layout that keeps
        /// them in a column or a row — press the flow and they move.
        case frames
        /// The question every PDF is asked, and the two forms it decides
        /// between.
        case kindQuestion
        /// The sidebar's folders: press one and it opens, press it again and
        /// you come back out.
        case folderTree
        /// One folder, three desktops: a mark made on any of them is in the
        /// PDF, so the other two have it the moment the folder catches up.
        case crossPlatform
        /// A formula typed the short way through the real Latex Suite, key by
        /// key: `//` a fraction, `x1` a subscript, `sr` a square, Tab the
        /// next field — and the line as the note sets it.
        case latexShortcuts
        /// A question typed into Search Everything, and under the exact
        /// matches the passages that answer it without using its words —
        /// press another question and both sections change.
        case meaning
        /// A note line with the caret inside `$…$`, and under it the card
        /// that shows the formula set as it is typed.
        case mathPreview
        /// An `align` with a label and a sentence that refers to it, as
        /// written and as the note sets them — numbers at the right-hand
        /// edge, the reference turned into its number.
        case noteEnvironments
        /// Two lines of handwriting in the lasso, and what ⇧⌘C copies of
        /// them — without the handwriting model and with it, the words
        /// arriving in the strip as they are read.
        case handwriting
        /// A block of code in a note, as written — the fence and its
        /// language — and as the note sets it: a small code editor with the
        /// language's name, a copy button, numbered lines in Xcode's colours.
        case noteCodeBlock
        /// A line of a note and the format panel's row for it: bold, an
        /// underline, the five colours for the words and the five for the
        /// highlighter, and where the line stands across the page.
        case noteFormat
        /// A paragraph on the page with the sentence ⌘L quoted from it
        /// tinted, and the note it goes back to: pressing the tint makes the
        /// quotation in the note glow.
        case quoteLink
        /// A project in miniature: the days left and the ring, three columns
        /// of steps, and the paper list beside it — press a step to move it
        /// on, press a paper to give it to the first step.
        case projectBoard

        var id: String { rawValue }
    }

    /// Where a highlight lives, which is how the showcase is grouped. Five
    /// places, the ones the reader is in when they want the thing: copying,
    /// marking, reading, notes, the library. Three tiers by importance were
    /// here before 1.0 (nowhere else · the place you read in · after the
    /// reading); nineteen pages in that order read as one long list, and the
    /// person reading it could not say which of them were about notes.
    enum Area: Int, CaseIterable, Identifiable {
        case copying = 1, marking, reading, notes, library
        var id: Int { rawValue }

        var name: Text2 {
            switch self {
            case .copying: Text2("복사", "Copy")
            case .marking: Text2("표시", "Mark")
            case .reading: Text2("읽기", "Read")
            case .notes: Text2("노트", "Notes")
            case .library: Text2("라이브러리", "Library")
            }
        }

        var symbol: String {
            switch self {
            case .copying: "function"
            case .marking: "highlighter"
            case .reading: "book.pages"
            case .notes: "note.text"
            case .library: "folder"
            }
        }
    }

    struct Highlight: Identifiable {
        let symbol: String
        let title: Text2
        let detail: Text2
        var action: ShortcutAction?
        /// Shown full size in About, where the point is to let somebody try
        /// the thing rather than read about it.
        var demo: Demo?
        /// Where it lives; the showcase groups by this.
        var area: Area = .reading
        var id: String { title.en }
    }

    struct Group: Identifiable {
        let name: Text2
        let symbol: String
        let features: [Feature]
        var id: String { name.en }

        init(_ name: Text2, symbol: String, features: [Feature]) {
            self.name = name
            self.symbol = symbol
            self.features = features
        }
    }

    struct Feature: Identifiable {
        let title: Text2
        let detail: Text2
        var action: ShortcutAction?
        var id: String { title.en }

        init(_ title: Text2, _ detail: Text2, action: ShortcutAction? = nil) {
            self.title = title
            self.detail = detail
            self.action = action
        }
    }
}
