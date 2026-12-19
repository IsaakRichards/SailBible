import QtQuick 2.0
import Sailfish.Silica 1.0
import "../state"

CoverBackground {
    readonly property int dayIndex: AppState.todayIndex
    readonly property var day: AppState.day(dayIndex)

    Column {
        x: Theme.paddingLarge
        y: Theme.paddingLarge
        width: parent.width - 2 * Theme.paddingLarge
        spacing: Theme.paddingSmall

        Label {
            width: parent.width
            text: day.t
            color: Theme.highlightColor
            font.pixelSize: Theme.fontSizeMedium
            truncationMode: TruncationMode.Fade
        }

        Repeater {
            model: day.p.length
            Label {
                width: parent.width
                text: day.p[index].l
                font.pixelSize: Theme.fontSizeExtraSmall
                font.strikeout: AppState.isDone(dayIndex, index)
                color: AppState.isDone(dayIndex, index) ? Theme.secondaryColor : Theme.primaryColor
                truncationMode: TruncationMode.Fade
            }
        }
    }

    Label {
        anchors {
            bottom: parent.bottom
            bottomMargin: Theme.paddingLarge * 2
            horizontalCenter: parent.horizontalCenter
        }
        text: AppState.isDayDone(dayIndex)
              ? "Read today \u2713"
              : AppState.doneParts(dayIndex) + " of 4 read"
        color: Theme.secondaryHighlightColor
        font.pixelSize: Theme.fontSizeSmall
    }
}
