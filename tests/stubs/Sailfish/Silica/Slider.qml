import QtQuick 2.12
import Sailfish.Silica 1.0
Item {
    property real minimumValue: 0
    property real maximumValue: 1
    property real value: 0
    property real stepSize: 0
    property string label
    property string valueText
    property bool down: false
    height: 120
    Label { anchors.horizontalCenter: parent.horizontalCenter; text: valueText; color: Theme.highlightColor }
    Rectangle { x: 24; y: 60; width: parent.width - 48; height: 4; color: "#445" }
    Label { anchors.horizontalCenter: parent.horizontalCenter; y: 80; text: label; font.pixelSize: Theme.fontSizeSmall; color: Theme.secondaryColor }
}
