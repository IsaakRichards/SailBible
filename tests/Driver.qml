import QtQuick 2.0
import Sailfish.Silica 1.0
import "state"

// Walks through every page of the app on the stub toolkit, checking data and
// taking a picture of each step. Run by tests/smoke.py.
Item {
    property int step: 0
    property var page: null

    function check(ok, what) { tester.check(!!ok, what) }

    function verifyData() {
        var verses = 0
        for (var b = 0; b < 66; b++) {
            var chapters = AppState.book(b)
            check(chapters.length === AppState.chapterCount(b), "chapter count of " + AppState.bookName(b))
            for (var c = 0; c < chapters.length; c++) verses += chapters[c].length
        }
        check(verses === 31102, "31102 verses, got " + verses)
        for (var d = 0; d < AppState.dayCount; d++) {
            var day = AppState.day(d)
            check(day.p.length === 4, "4 readings on " + day.t)
            for (var p = 0; p < 4; p++) {
                for (var s = 0; s < day.p[p].s.length; s++) {
                    var seg = day.p[p].s[s]
                    var bk = AppState.book(seg.b)
                    check(bk[seg.sc - 1] && bk[seg.sc - 1][seg.sv - 1] && bk[seg.ec - 1] && bk[seg.ec - 1][seg.ev - 1],
                          "range exists " + day.p[p].l)
                }
            }
        }
        check(AppState.dayIndexFor(new Date(2028, 1, 29)) === AppState.dayIndexFor(new Date(2028, 2, 1)), "Feb 29 reads Mar 1")
        check(AppState.dayIndexFor(new Date(2026, 11, 31)) === 364, "Dec 31 is day 365")
        check(AppState.day(AppState.dayIndexFor(new Date(2026, 6, 17))).p[0].l === "1 Chronicles 24:1\u201326:11", "July 17 matches the site")
    }

    Timer {
        interval: 150
        repeat: true
        running: true
        onTriggered: {
            var S = PageStackStub
            switch (step++) {
            case 0:
                tester.grab("01-today")
                verifyData()
                break
            case 1:
                page = S.push(Qt.resolvedUrl("pages/ReaderPage.qml"), { dayIndex: AppState.todayIndex, part: 0 })
                check(page && page.rows.length > 10, "passage rows")
                break
            case 2:
                tester.grab("02-passage")
                AppState.setDone(AppState.todayIndex, 0, true)
                AppState.setDone(AppState.todayIndex, 2, true)
                S.pop()
                break
            case 3:
                tester.grab("03-today-marked")
                check(AppState.doneParts(AppState.todayIndex) === 2, "two parts done")
                check(String(AppState._doneStore.value).split(",").length === 2, "progress saved")
                page = S.push(Qt.resolvedUrl("pages/ReaderPage.qml"), { book: 18, chapter: 23 })
                check(page.rows.length === 6, "Psalm 23 has 6 verses")
                break
            case 4:
                tester.grab("04-psalm23")
                page.stepChapter(1)
                check(page.chapter === 24, "next chapter")
                page.book = 0; page.chapter = 1; page.stepChapter(-1)
                check(page.book === 0 && page.chapter === 1, "no chapter before Genesis 1")
                page.book = 65; page.chapter = 22; page.load(); page.stepChapter(1)
                check(page.book === 65 && page.chapter === 22, "no chapter after Revelation 22")
                page.book = 0; page.chapter = 50; page.load(); page.stepChapter(1)
                check(page.book === 1 && page.chapter === 1, "Genesis 50 -> Exodus 1")
                check(AppState.lastBook === 1 && AppState.lastChapter === 1, "last read saved")
                S.pop()
                break
            case 5:
                page = S.push(Qt.resolvedUrl("pages/PlanPage.qml"), {})
                break
            case 6:
                tester.grab("05-plan")
                S.pop()
                page = S.push(Qt.resolvedUrl("pages/BooksPage.qml"), {})
                break
            case 7:
                tester.grab("06-books")
                S.pop()
                page = S.push(Qt.resolvedUrl("pages/ChaptersPage.qml"), { book: 18 })
                break
            case 8:
                tester.grab("07-chapters")
                S.pop()
                page = S.push(Qt.resolvedUrl("pages/SettingsPage.qml"), {})
                break
            case 9:
                tester.grab("08-settings")
                S.pop()
                page = S.push(Qt.resolvedUrl("pages/ReaderPage.qml"), { dayIndex: 24, part: 0 })
                check(page.rows[0].h === "Genesis 50", "merged passage starts with Genesis 50")
                break
            case 10:
                tester.grab("09-merged-passage")
                S.pop()
                page = S.push(Qt.resolvedUrl("pages/DayPage.qml"), { dayIndex: 0 })
                page.goToDay(-1)
                check(page.dayIndex === 364, "previous day wraps to Dec 31")
                break
            case 11:
                var c = Qt.createComponent(Qt.resolvedUrl("cover/CoverPage.qml"))
                check(c.status === Component.Ready, "cover loads " + c.errorString())
                S.pop()
                page = c.createObject(S.host)
                break
            case 12:
                tester.grab("10-cover")
                AppState.resetProgress()
                check(AppState.doneParts(AppState.todayIndex) === 0, "reset clears progress")
                tester.done()
                break
            }
        }
    }
}
