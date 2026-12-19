import QtQuick 2.0
import Sailfish.Silica 1.0
import "../state"

// Grid of chapter numbers. Opened from the book list, or from a reader
// (then the reader jumps to the chosen chapter).
Page {
    id: page

    property int book: 0
    property var reader: null

    allowedOrientations: Orientation.All

    SilicaGridView {
        id: grid
        anchors.fill: parent
        model: AppState.chapterCount(book)

        readonly property int columns: Math.max(4, Math.floor(width / (Theme.itemSizeLarge * 1.1)))
        cellWidth: width / columns
        cellHeight: cellWidth * 0.8

        header: PageHeader { title: AppState.bookName(book); description: "Choose a chapter" }

        delegate: BackgroundItem {
            width: grid.cellWidth
            height: grid.cellHeight
            onClicked: {
                if (reader) {
                    reader.book = book
                    reader.chapter = index + 1
                    reader.load()
                    pageStack.pop()
                } else {
                    pageStack.push(Qt.resolvedUrl("ReaderPage.qml"), { book: book, chapter: index + 1 })
                }
            }
            Label {
                anchors.centerIn: parent
                text: index + 1
                font.pixelSize: Theme.fontSizeLarge
                color: highlighted || (reader && reader.book === book && reader.chapter === index + 1)
                       ? Theme.highlightColor : Theme.primaryColor
            }
        }

        VerticalScrollDecorator {}
    }
}
