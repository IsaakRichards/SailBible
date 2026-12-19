import QtQuick 2.0
import Sailfish.Silica 1.0
import "../state"

// Shows either one passage of the reading plan (dayIndex + part) or one
// chapter of a book (book + chapter).
Page {
    id: page

    property int dayIndex: -1
    property int part: -1
    property int book: -1
    property int chapter: 1

    readonly property bool passageMode: dayIndex >= 0 && part >= 0
    readonly property var passage: passageMode ? AppState.day(dayIndex).p[part] : null
    readonly property bool passageDone: passageMode && AppState.isDone(dayIndex, part)

    property var rows: []
    property bool ready: false

    allowedOrientations: Orientation.All

    function verseText(n, text) {
        return "<b><font color=\"" + Theme.highlightColor + "\">" + n + "</font></b>\u2002" + text
    }

    // Builds the rows shown: chapter headings ({h}) and verses ({v, t}).
    function buildPassage() {
        var out = []
        var segs = passage.s
        for (var s = 0; s < segs.length; s++) {
            var seg = segs[s]
            var chapters = AppState.book(seg.b)
            for (var c = seg.sc; c <= seg.ec; c++) {
                out.push({ h: AppState.chapterTitle(seg.b, c) })
                var verses = chapters[c - 1]
                var first = c === seg.sc ? seg.sv : 1
                var last = c === seg.ec ? seg.ev : verses.length
                for (var v = first; v <= last; v++)
                    out.push({ v: v, t: verses[v - 1] })
            }
        }
        return out
    }

    function buildChapter() {
        var verses = AppState.book(book)[chapter - 1] || []
        var out = []
        for (var v = 0; v < verses.length; v++)
            out.push({ v: v + 1, t: verses[v] })
        return out
    }

    function load() {
        rows = passageMode ? buildPassage() : buildChapter()
        if (!passageMode)
            AppState.setLastRead(book, chapter)
        if (ready)
            list.positionViewAtBeginning()
    }

    function stepChapter(delta) {
        var b = book, c = chapter + delta
        if (c < 1) {
            b = book - 1
            if (b < 0) return
            c = AppState.chapterCount(b)
        } else if (c > AppState.chapterCount(b)) {
            b = book + 1
            if (b > 65) return
            c = 1
        }
        book = b
        chapter = c
        load()
    }

    Component.onCompleted: { load(); ready = true }

    SilicaListView {
        id: list
        anchors.fill: parent
        model: rows

        header: PageHeader {
            title: passageMode ? passage.l : AppState.chapterTitle(book, chapter)
            description: passageMode
                         ? AppState.partName(part) + " \u00b7 " + AppState.day(dayIndex).t
                         : "King James Version"
        }

        PullDownMenu {
            visible: !passageMode
            MenuItem {
                text: "Chapters"
                onClicked: pageStack.push(Qt.resolvedUrl("ChaptersPage.qml"),
                                          { book: book, reader: page })
            }
            MenuItem {
                visible: book > 0 || chapter > 1
                text: "Previous chapter"
                onClicked: stepChapter(-1)
            }
        }

        PushUpMenu {
            MenuItem {
                visible: passageMode && part < 3
                text: passageDone ? "Next reading" : "Mark read, next reading"
                onClicked: {
                    AppState.setDone(dayIndex, part, true)
                    pageStack.replace(Qt.resolvedUrl("ReaderPage.qml"), { dayIndex: dayIndex, part: part + 1 })
                }
            }
            MenuItem {
                visible: passageMode
                text: passageDone ? "Mark unread" : (part < 3 ? "Mark read" : "Mark read, finish day")
                onClicked: {
                    AppState.setDone(dayIndex, part, !passageDone)
                    if (part === 3 && passageDone) pageStack.pop()
                }
            }
            MenuItem {
                visible: !passageMode && (book < 65 || chapter < AppState.chapterCount(book))
                text: "Next chapter"
                onClicked: stepChapter(1)
            }
        }

        delegate: Item {
            width: list.width
            height: modelData.h !== undefined ? heading.height : verse.height + (AppState.versePerLine ? Theme.paddingMedium : 0)

            SectionHeader {
                id: heading
                visible: modelData.h !== undefined
                text: modelData.h !== undefined ? modelData.h : ""
                font.pixelSize: Math.round(AppState.fontPx * 0.85)
            }

            Label {
                id: verse
                visible: modelData.h === undefined
                x: Theme.horizontalPageMargin
                width: parent.width - 2 * Theme.horizontalPageMargin
                wrapMode: Text.Wrap
                textFormat: Text.StyledText
                font.pixelSize: AppState.fontPx
                lineHeight: 1.15
                color: Theme.primaryColor
                text: modelData.h === undefined ? verseText(modelData.v, modelData.t) : ""
            }
        }

        footer: Item { width: 1; height: Theme.itemSizeMedium }

        VerticalScrollDecorator {}
    }
}
