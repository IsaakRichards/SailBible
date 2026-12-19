import QtQuick 2.12
import Sailfish.Silica 1.0
Column {
    property string title
    property string description
    width: parent ? parent.width : 0
    topPadding: 20; bottomPadding: 20
    Text { width: parent.width - 24; horizontalAlignment: Text.AlignRight; text: title; color: Theme.highlightColor; font.pixelSize: 40; elide: Text.ElideRight }
    Text { width: parent.width - 24; horizontalAlignment: Text.AlignRight; text: description; color: Theme.secondaryHighlightColor; font.pixelSize: 24; visible: description !== "" }
}
