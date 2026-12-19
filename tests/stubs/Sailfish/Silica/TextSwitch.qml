import QtQuick 2.12
import Sailfish.Silica 1.0
MouseArea {
    property bool checked
    property string text
    width: parent ? parent.width : 0; height: 80
    onClicked: checked = !checked
    Row { x: 24; spacing: 20; anchors.verticalCenter: parent.verticalCenter
        Rectangle { width: 28; height: 28; radius: 14; color: checked ? Theme.highlightColor : "#445" }
        Label { text: parent.parent.text } }
}
