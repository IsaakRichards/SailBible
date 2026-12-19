import QtQuick 2.0
import Sailfish.Silica 1.0
import "../state"

Page {
    allowedOrientations: Orientation.All

    RemorsePopup { id: remorse }

    SilicaFlickable {
        anchors.fill: parent
        contentHeight: column.height + Theme.paddingLarge

        Column {
            id: column
            width: parent.width

            PageHeader { title: "Settings" }

            SectionHeader { text: "Reading" }

            Slider {
                id: size
                width: parent.width
                minimumValue: Theme.fontSizeExtraSmall
                maximumValue: Theme.fontSizeHuge
                stepSize: 1
                value: AppState.fontPx
                label: "Text size"
                valueText: Math.round(value) + " px"
                onDownChanged: if (!down) AppState.setFontPx(Math.round(value))
            }

            Label {
                x: Theme.horizontalPageMargin
                width: parent.width - 2 * x
                wrapMode: Text.Wrap
                textFormat: Text.StyledText
                font.pixelSize: Math.round(size.value)
                text: "<b><font color=\"" + Theme.highlightColor + "\">16</font></b>\u2002For God so loved the world, "
                      + "that he gave his only begotten Son, that whosoever believeth in him should not perish, "
                      + "but have everlasting life."
            }

            TextSwitch {
                text: "Space between verses"
                checked: AppState.versePerLine
                onCheckedChanged: if (checked !== AppState.versePerLine) AppState.setVersePerLine(checked)
            }

            SectionHeader { text: "Reading plan" }

            Label {
                x: Theme.horizontalPageMargin
                width: parent.width - 2 * x
                wrapMode: Text.Wrap
                font.pixelSize: Theme.fontSizeSmall
                color: Theme.secondaryHighlightColor
                text: AppState.daysCompleted() + " of " + AppState.dayCount + " days read. "
                      + "Clear your progress to start the plan again for a new year."
            }

            Item { width: 1; height: Theme.paddingMedium }

            Button {
                anchors.horizontalCenter: parent.horizontalCenter
                text: "Clear progress"
                onClicked: remorse.execute("Clearing progress", function() { AppState.resetProgress() })
            }

            SectionHeader { text: "About" }

            Label {
                x: Theme.horizontalPageMargin
                width: parent.width - 2 * x
                wrapMode: Text.Wrap
                font.pixelSize: Theme.fontSizeSmall
                color: Theme.secondaryColor
                text: "SailBible gives you the King James Version (public domain) and the daily "
                      + "One Year Bible plan followed by bibleinayearonline.com: a passage each from "
                      + "the Old Testament, New Testament, Psalms and Proverbs. "
                      + "On February 29 the plan reads March 1, as the site does.\n\n"
                      + "Everything stays on this phone; the app needs no network."
            }
        }

        VerticalScrollDecorator {}
    }
}
