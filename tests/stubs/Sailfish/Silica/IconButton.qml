import QtQuick 2.12
MouseArea {
    width: 64; height: 64
    property alias icon: img
    Rectangle { anchors.fill: parent; radius: 32; color: "#335" }
    Image { id: img }
}
