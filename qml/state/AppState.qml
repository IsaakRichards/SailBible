pragma Singleton
import QtQuick 2.0
import Nemo.Configuration 1.0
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
        _saveDone()
        revision++
    }

    function setDayDone(dayIndex, done) {
        for (var p = 0; p < 4; p++)
            setDone(dayIndex, p, done)
    }

    function resetProgress() {
        _done = {}
        _saveDone()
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
    // Saved with Nemo.Configuration (dconf), which every Sailfish OS phone has.

    property ConfigurationValue _doneStore: ConfigurationValue {
        key: "/apps/harbour-sailbible/done"
        defaultValue: ""
    }
    property ConfigurationValue _fontStore: ConfigurationValue {
        key: "/apps/harbour-sailbible/fontPx"
        defaultValue: 0
    }
    property ConfigurationValue _spacingStore: ConfigurationValue {
        key: "/apps/harbour-sailbible/versePerLine"
        defaultValue: true
    }
    property ConfigurationValue _bookStore: ConfigurationValue {
        key: "/apps/harbour-sailbible/lastBook"
        defaultValue: -1
    }
    property ConfigurationValue _chapterStore: ConfigurationValue {
        key: "/apps/harbour-sailbible/lastChapter"
        defaultValue: 1
    }

    function _saveDone() {
        var keys = []
        for (var k in _done)
            keys.push(k)
        _doneStore.value = keys.join(",")
    }

    function _set(key, value) {
        if (key === "fontPx") _fontStore.value = value
        else if (key === "versePerLine") _spacingStore.value = value === 1
        else if (key === "lastBook") _bookStore.value = value
        else if (key === "lastChapter") _chapterStore.value = value
    }

    Component.onCompleted: {
        var done = {}
        var saved = String(_doneStore.value || "")
        if (saved.length > 0) {
            var keys = saved.split(",")
            for (var i = 0; i < keys.length; i++)
                if (keys[i] !== "") done[parseInt(keys[i])] = true
        }
        _done = done
        var px = parseInt(_fontStore.value)
        if (px > 0) fontPx = px
        versePerLine = _spacingStore.value === true || _spacingStore.value === "true"
        var b = parseInt(_bookStore.value)
        if (b >= 0 && b < 66) {
            lastBook = b
            lastChapter = Math.max(1, parseInt(_chapterStore.value) || 1)
            hasLastRead = true
        }
        revision++
    }
}
