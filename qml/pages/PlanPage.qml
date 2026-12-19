import QtQuick 2.0
import Sailfish.Silica 1.0
import "../state"

// The whole year of the One Year Bible plan, a month per section.
Page {
    property int selectedIndex: AppState.todayIndex

    allowedOrientations: Orientation.All

    ListModel { id: days }

    Component.onCompleted: {
        var months = ["January", "February", "March", "April", "May", "June", "July",
                      "August", "September", "October", "November", "December"]
        for (var i = 0; i < AppState.dayCount; i++) {
            var d = AppState.day(i)
            days.append({ dayIndex: i, month: months[d.m - 1], title: d.t,
                          summary: d.p[0].l + " \u00b7 " + d.p[1].l + " \u00b7 " + d.p[2].l + " \u00b7 " + d.p[3].l })
        }
    }

    Timer {
        // Scroll to the chosen day once the list has its size.
        interval: 1
        running: true
        onTriggered: list.positionViewAtIndex(selectedIndex, ListView.Center)
    }

    SilicaListView {
        id: list
        anchors.fill: parent
        model: days

        header: PageHeader {
            title: "Reading plan"
            description: AppState.daysCompleted() + " of " + AppState.dayCount + " days read"
        }

        PullDownMenu {
            MenuItem {
                text: "Show today"
                onClicked: list.positionViewAtIndex(AppState.todayIndex, ListView.Center)
            }
        }

        section {
            property: "month"
            delegate: SectionHeader { text: section }
        }

        delegate: ListItem {
            id: item
            readonly property int parts: AppState.doneParts(dayIndex)
            readonly property bool today: dayIndex === AppState.todayIndex
            contentHeight: Theme.itemSizeMedium
            onClicked: pageStack.push(Qt.resolvedUrl("DayPage.qml"), { dayIndex: dayIndex })

            menu: ContextMenu {
                MenuItem {
                    text: item.parts === 4 ? "Mark day unread" : "Mark day as read"
                    onClicked: AppState.setDayDone(dayIndex, item.parts !== 4)
                }
            }

            Column {
                anchors {
                    left: parent.left
                    leftMargin: Theme.horizontalPageMargin
                    right: status.left
                    rightMargin: Theme.paddingMedium
                    verticalCenter: parent.verticalCenter
                }
                Label {
                    width: parent.width
                    text: today ? title + " \u00b7 Today" : title
                    color: item.highlighted || today ? Theme.highlightColor : Theme.primaryColor
                    font.bold: today
                }
                Label {
                    width: parent.width
                    text: summary
                    font.pixelSize: Theme.fontSizeExtraSmall
                    color: item.highlighted ? Theme.secondaryHighlightColor : Theme.secondaryColor
                    truncationMode: TruncationMode.Fade
                }
            }

            Label {
                id: status
                anchors { right: parent.right; rightMargin: Theme.horizontalPageMargin; verticalCenter: parent.verticalCenter }
                text: item.parts === 4 ? "\u2713" : (item.parts > 0 ? item.parts + "/4" : "")
                font.pixelSize: item.parts === 4 ? Theme.fontSizeLarge : Theme.fontSizeSmall
                color: Theme.highlightColor
            }
        }

        VerticalScrollDecorator {}
    }
}
