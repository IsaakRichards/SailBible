import QtQuick 2.12
import Sailfish.Silica 1.0
MouseArea {
    property bool checked
    property bool automaticCheck: true
    width: 80; height: 80
    onClicked: if (automaticCheck) checked = !checked
    Rectangle { anchors.centerIn: parent; width: 28; height: 28; radius: 14; color: checked ? Theme.highlightColor : "#445" }
}
