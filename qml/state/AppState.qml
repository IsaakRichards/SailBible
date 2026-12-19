pragma Singleton
import QtQuick 2.0
import QtQuick.LocalStorage 2.0
import Sailfish.Silica 1.0
import "../data/plan.js" as Plan
import "../data/books.js" as Books

// Shared state for every page: reading progress, settings and the book text.
QtObject {
    id: state

    // Bumped whenever progress changes, so bindings that read it re-evaluate.
    property int revision: 0
    property int fontPx: Theme.fontSizeMedium
    property bool versePerLine: true
    property int lastBook: 0
    property int lastChapter: 1
    property bool hasLastRead: false
    property int todayIndex: dayIndexFor(new Date())

    property var _done: ({})
    property var _books: ({})
    property var _db: null

    property Timer _clock: Timer {
        // Keeps "today" right when the app stays open past midnight.
        interval: 60000
        repeat: true
        running: true
        onTriggered: state.todayIndex = state.dayIndexFor(new Date())
    }

    readonly property int dayCount: Plan.days.length

    function dayIndexFor(date) {
        var m = date.getMonth()
        var d = date.getDate()
        // The plan has 365 days. Like bibleinayearonline.com, February 29
        // reads March 1.
        if (m === 1 && d === 29) { m = 2; d = 1 }
        var start = new Date(2027, 0, 1)
        var day = new Date(2027, m, d)
        return Math.round((day - start) / 86400000)
    }

    function day(index) { return Plan.days[index] }
    function partName(n) { return Plan.partNames[n] }

    function bookName(b) { return Books.names[b] }
    function chapterCount(b) { return Books.chapters[b] }
    function isNewTestament(b) { return b >= Books.ntStart }
    function chapterTitle(b, c) { return (b === 18 ? "Psalm" : Books.names[b]) + " " + c }

    // Returns the chapters of book b as an array of arrays of verse strings.
    function book(b) {
        if (_books[b] !== undefined)
            return _books[b]
        var name = "../data/b" + (b < 10 ? "0" : "") + b + ".qml"
        var component = Qt.createComponent(Qt.resolvedUrl(name))
        if (component.status !== Component.Ready) {
            console.warn("SailBible: cannot load", name, component.errorString())
            return []
        }
        var holder = component.createObject(state)
        _books[b] = holder.c
        return _books[b]
    }

    // --- progress -------------------------------------------------------

    function isDone(dayIndex, part) {
        return revision >= 0 && _done[dayIndex * 10 + part] === true
    }

    function doneParts(dayIndex) {
        var n = 0
        for (var p = 0; p < 4; p++)
            if (isDone(dayIndex, p)) n++
        return n
    }

    function isDayDone(dayIndex) { return doneParts(dayIndex) === 4 }

    function daysCompleted() {
        var n = 0
        for (var i = 0; i < dayCount; i++)
            if (isDayDone(i)) n++
        return n
    }

    function setDone(dayIndex, part, done) {
        var key = dayIndex * 10 + part
        if ((_done[key] === true) === done)
            return
        if (done) _done[key] = true
        else delete _done[key]
        _exec(done ? "INSERT OR REPLACE INTO done(day, part) VALUES(?, ?)"
                   : "DELETE FROM done WHERE day = ? AND part = ?", [dayIndex, part])
        revision++
    }

    function setDayDone(dayIndex, done) {
        for (var p = 0; p < 4; p++)
            setDone(dayIndex, p, done)
    }

    function resetProgress() {
        _done = {}
        _exec("DELETE FROM done", [])
        revision++
    }

    // --- settings -------------------------------------------------------

    function setFontPx(px) { fontPx = px; _set("fontPx", px) }
    function setVersePerLine(on) { versePerLine = on; _set("versePerLine", on ? 1 : 0) }

    function setLastRead(b, c) {
        lastBook = b
        lastChapter = c
        hasLastRead = true
        _set("lastBook", b)
        _set("lastChapter", c)
    }

    // --- storage --------------------------------------------------------

    function _exec(sql, args) {
        if (!_db) return
        try {
            _db.transaction(function(tx) { tx.executeSql(sql, args) })
        } catch (e) {
            console.warn("SailBible: storage error", e)
        }
    }

    function _set(key, value) {
        _exec("INSERT OR REPLACE INTO settings(k, v) VALUES(?, ?)", [key, String(value)])
    }

    Component.onCompleted: {
        try {
            _db = LocalStorage.openDatabaseSync("SailBible", "", "SailBible reading progress", 100000)
            var done = {}
            var settings = {}
            _db.transaction(function(tx) {
                tx.executeSql("CREATE TABLE IF NOT EXISTS done(day INTEGER, part INTEGER, PRIMARY KEY(day, part))")
                tx.executeSql("CREATE TABLE IF NOT EXISTS settings(k TEXT PRIMARY KEY, v TEXT)")
                var rows = tx.executeSql("SELECT day, part FROM done").rows
                for (var i = 0; i < rows.length; i++)
                    done[rows.item(i).day * 10 + rows.item(i).part] = true
                rows = tx.executeSql("SELECT k, v FROM settings").rows
                for (i = 0; i < rows.length; i++)
                    settings[rows.item(i).k] = rows.item(i).v
            })
            _done = done
            if (settings.fontPx) fontPx = parseInt(settings.fontPx)
            if (settings.versePerLine !== undefined) versePerLine = settings.versePerLine === "1"
            if (settings.lastBook !== undefined) {
                lastBook = parseInt(settings.lastBook)
                lastChapter = parseInt(settings.lastChapter)
                hasLastRead = true
            }
            revision++
        } catch (e) {
            console.warn("SailBible: progress will not be saved:", e)
        }
    }
}
