import QtQuick 2.12
// Stand-in for Nemo.Configuration's dconf-backed value.
QtObject {
    property string key
    property var defaultValue
    property var value: defaultValue
}
