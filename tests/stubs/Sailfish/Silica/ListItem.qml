import QtQuick 2.12
MouseArea {
    property real contentHeight: 80
    property bool highlighted: pressed
    property var menu
    width: parent ? parent.width : (ListView.view ? ListView.view.width : 0)
    height: contentHeight
}
