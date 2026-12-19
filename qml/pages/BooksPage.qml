import QtQuick 2.0
import Sailfish.Silica 1.0
import "../state"

Page {
    allowedOrientations: Orientation.All

    ListModel { id: books }

    Component.onCompleted: {
        for (var b = 0; b < 66; b++)
            books.append({ book: b, name: AppState.bookName(b),
                           testament: AppState.isNewTestament(b) ? "New Testament" : "Old Testament" })
    }

    SilicaListView {
        id: list
        anchors.fill: parent
        model: books
        header: PageHeader { title: "Read the Bible"; description: "King James Version" }

        section {
            property: "testament"
            delegate: SectionHeader { text: section }
        }

        delegate: ListItem {
            contentHeight: Theme.itemSizeSmall
            onClicked: {
                if (AppState.chapterCount(book) === 1)
                    pageStack.push(Qt.resolvedUrl("ReaderPage.qml"), { book: book, chapter: 1 })
                else
                    pageStack.push(Qt.resolvedUrl("ChaptersPage.qml"), { book: book })
            }
            Label {
                anchors { left: parent.left; leftMargin: Theme.horizontalPageMargin; verticalCenter: parent.verticalCenter }
                text: name
                color: highlighted ? Theme.highlightColor : Theme.primaryColor
            }
            Label {
                anchors { right: parent.right; rightMargin: Theme.horizontalPageMargin; verticalCenter: parent.verticalCenter }
                text: AppState.chapterCount(book)
                font.pixelSize: Theme.fontSizeSmall
                color: highlighted ? Theme.secondaryHighlightColor : Theme.secondaryColor
            }
        }

        VerticalScrollDecorator {}
    }
}
