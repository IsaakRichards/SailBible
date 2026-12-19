import QtQuick 2.0
import Sailfish.Silica 1.0
import "../state"

// One day of the reading plan. The first page shows today.
Page {
    id: page

    property int dayIndex: 0
    // True on the first page: it keeps showing today until the reader
    // steps to another day.
    property bool followsToday: false

    readonly property var day: AppState.day(dayIndex)
    readonly property bool isToday: dayIndex === AppState.todayIndex

    allowedOrientations: Orientation.All

    function goToDay(i) {
        dayIndex = (i + AppState.dayCount) % AppState.dayCount
    }

    function openPart(part) {
        pageStack.push(Qt.resolvedUrl("ReaderPage.qml"), { dayIndex: dayIndex, part: part })
    }

    SilicaFlickable {
        anchors.fill: parent
        contentHeight: column.height + Theme.paddingLarge

        PullDownMenu {
            MenuItem {
                text: "Settings"
                onClicked: pageStack.push(Qt.resolvedUrl("SettingsPage.qml"))
            }
            MenuItem {
                text: "Read the Bible"
                onClicked: pageStack.push(Qt.resolvedUrl("BooksPage.qml"))
            }
            MenuItem {
                text: "Reading plan"
                onClicked: pageStack.push(Qt.resolvedUrl("PlanPage.qml"), { selectedIndex: dayIndex })
            }
            MenuItem {
                visible: followsToday && !isToday
                text: "Back to today"
                onClicked: dayIndex = Qt.binding(function() { return AppState.todayIndex })
            }
        }

        Column {
            id: column
            width: parent.width

            PageHeader {
                title: isToday ? "Today" : day.t
                description: (isToday ? day.t + " \u00b7 " : "") + "Day " + (dayIndex + 1) + " of " + AppState.dayCount
            }

            Item {
                width: parent.width
                height: Theme.itemSizeSmall

                IconButton {
                    anchors { left: parent.left; leftMargin: Theme.paddingMedium; verticalCenter: parent.verticalCenter }
                    icon.source: "image://theme/icon-m-left"
                    onClicked: goToDay(dayIndex - 1)
                }
                Label {
                    anchors.centerIn: parent
                    text: AppState.isDayDone(dayIndex) ? "All read \u2713" : AppState.doneParts(dayIndex) + " of 4 read"
                    color: AppState.isDayDone(dayIndex) ? Theme.highlightColor : Theme.secondaryColor
                    font.pixelSize: Theme.fontSizeSmall
                }
                IconButton {
                    anchors { right: parent.right; rightMargin: Theme.paddingMedium; verticalCenter: parent.verticalCenter }
                    icon.source: "image://theme/icon-m-right"
                    onClicked: goToDay(dayIndex + 1)
                }
            }

            Repeater {
                model: 4

                ListItem {
                    id: item
                    readonly property bool done: AppState.isDone(dayIndex, index)
                    contentHeight: Math.max(Theme.itemSizeLarge, texts.height + 2 * Theme.paddingMedium)
                    onClicked: openPart(index)

                    Column {
                        id: texts
                        anchors {
                            left: parent.left
                            leftMargin: Theme.horizontalPageMargin
                            right: toggle.left
                            verticalCenter: parent.verticalCenter
                        }
                        Label {
                            width: parent.width
                            text: AppState.partName(index)
                            font.pixelSize: Theme.fontSizeExtraSmall
                            color: item.highlighted ? Theme.secondaryHighlightColor : Theme.secondaryColor
                        }
                        Label {
                            width: parent.width
                            text: day.p[index].l
                            wrapMode: Text.Wrap
                            color: item.highlighted ? Theme.highlightColor
                                                    : (item.done ? Theme.secondaryColor : Theme.primaryColor)
                        }
                    }

                    Switch {
                        id: toggle
                        anchors { right: parent.right; rightMargin: Theme.paddingSmall; verticalCenter: parent.verticalCenter }
                        automaticCheck: false
                        checked: item.done
                        onClicked: AppState.setDone(dayIndex, index, !item.done)
                    }
                }
            }

            Item { width: 1; height: Theme.paddingLarge }

            Button {
                anchors.horizontalCenter: parent.horizontalCenter
                text: AppState.isDayDone(dayIndex) ? "Mark day unread" : "Mark day as read"
                onClicked: AppState.setDayDone(dayIndex, !AppState.isDayDone(dayIndex))
            }

            SectionHeader {
                text: "Reading the Bible"
                visible: AppState.hasLastRead
            }

            BackgroundItem {
                visible: AppState.hasLastRead
                width: parent.width
                height: Theme.itemSizeSmall
                onClicked: pageStack.push(Qt.resolvedUrl("ReaderPage.qml"),
                                          { book: AppState.lastBook, chapter: AppState.lastChapter })
                Label {
                    anchors { left: parent.left; leftMargin: Theme.horizontalPageMargin; verticalCenter: parent.verticalCenter }
                    text: "Continue with " + AppState.chapterTitle(AppState.lastBook, AppState.lastChapter)
                    color: parent.highlighted ? Theme.highlightColor : Theme.primaryColor
                }
            }

            SectionHeader { text: "This year" }

            ProgressBar {
                width: parent.width
                minimumValue: 0
                maximumValue: AppState.dayCount
                value: AppState.daysCompleted()
                label: value + " of " + AppState.dayCount + " days read"
            }
        }

        VerticalScrollDecorator {}
    }
}
