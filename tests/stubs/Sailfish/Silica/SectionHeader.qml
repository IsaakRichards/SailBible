import QtQuick 2.12
import Sailfish.Silica 1.0
Label {
    x: Theme.horizontalPageMargin
    width: parent ? parent.width - 2 * x : 0
    height: 70
    verticalAlignment: Text.AlignVCenter
    horizontalAlignment: Text.AlignRight
    color: Theme.highlightColor
    font.pixelSize: Theme.fontSizeSmall
}
