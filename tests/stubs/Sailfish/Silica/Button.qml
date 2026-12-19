import QtQuick 2.12
import Sailfish.Silica 1.0
MouseArea {
    property string text
    width: Math.max(300, t.width + 60); height: 70
    Rectangle { anchors.fill: parent; radius: 8; color: "#2a3f5f" }
    Label { id: t; anchors.centerIn: parent; text: parent.text }
}
