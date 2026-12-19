import QtQuick 2.12
import Sailfish.Silica 1.0
Item {
    property real minimumValue: 0
    property real maximumValue: 1
    property real value: 0
    property string label
    height: 100
    Rectangle { x: 24; y: 20; width: parent.width - 48; height: 6; color: "#445"
        Rectangle { height: parent.height; color: Theme.highlightColor; width: parent.width * (value - minimumValue) / Math.max(1, maximumValue - minimumValue) } }
    Label { anchors.horizontalCenter: parent.horizontalCenter; y: 40; text: label; font.pixelSize: Theme.fontSizeSmall; color: Theme.secondaryColor }
}
