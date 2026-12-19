import QtQuick 2.0
import Sailfish.Silica 1.0
import "state"
import "pages"

ApplicationWindow {
    initialPage: Component {
        DayPage { dayIndex: AppState.todayIndex; followsToday: true }
    }
    cover: Qt.resolvedUrl("cover/CoverPage.qml")
    allowedOrientations: defaultAllowedOrientations
}
