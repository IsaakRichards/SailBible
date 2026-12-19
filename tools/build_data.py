#!/usr/bin/env python3
"""Builds SailBible's data files from public sources.

    python3 tools/build_data.py KJV_DIR PLAN_JSON

KJV_DIR    folder of per-book JSON files from github.com/aruljohn/Bible-kjv
           (the King James Version, public domain)
PLAN_JSON  esveverydayinword.json from github.com/khornberg/readingplans, the
           One Year Bible schedule that bibleinayearonline.com follows
           (Old Testament, New Testament, Psalms and Proverbs every day)

Writes qml/data/b00.qml .. b65.qml (one per book), qml/data/books.js and
qml/data/plan.js. The generated files are committed, so the app build never
needs the network.
"""
import json
import os
import re
import sys

BOOKS = [
    "Genesis", "Exodus", "Leviticus", "Numbers", "Deuteronomy", "Joshua", "Judges", "Ruth",
    "1 Samuel", "2 Samuel", "1 Kings", "2 Kings", "1 Chronicles", "2 Chronicles", "Ezra",
    "Nehemiah", "Esther", "Job", "Psalms", "Proverbs", "Ecclesiastes", "Song of Solomon",
    "Isaiah", "Jeremiah", "Lamentations", "Ezekiel", "Daniel", "Hosea", "Joel", "Amos",
    "Obadiah", "Jonah", "Micah", "Nahum", "Habakkuk", "Zephaniah", "Haggai", "Zechariah",
    "Malachi", "Matthew", "Mark", "Luke", "John", "Acts", "Romans", "1 Corinthians",
    "2 Corinthians", "Galatians", "Ephesians", "Philippians", "Colossians", "1 Thessalonians",
    "2 Thessalonians", "1 Timothy", "2 Timothy", "Titus", "Philemon", "Hebrews", "James",
    "1 Peter", "2 Peter", "1 John", "2 John", "3 John", "Jude", "Revelation",
]
# Names the plan uses that differ from the KJV book names.
PLAN_NAMES = {"Psalm": "Psalms", "SongOfSongs": "Song of Solomon"}
MONTHS = ["January", "February", "March", "April", "May", "June", "July", "August",
          "September", "October", "November", "December"]
MONTH_DAYS = [31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31]
PART_NAMES = ["Old Testament", "New Testament", "Psalms", "Proverbs"]
DASH = "\u2013"


def js(value):
    return json.dumps(value, ensure_ascii=False, separators=(",", ":"))


def load_bible(kjv_dir):
    bible = []
    for name in BOOKS:
        with open(os.path.join(kjv_dir, name.replace(" ", "") + ".json"), encoding="utf-8") as f:
            data = json.load(f)
        chapters = []
        for i, ch in enumerate(data["chapters"], 1):
            assert int(ch["chapter"]) == i, (name, i)
            verses = []
            for j, v in enumerate(ch["verses"], 1):
                assert int(v["verse"]) == j, (name, i, j)
                verses.append(" ".join(v["text"].split()))
            chapters.append(verses)
        bible.append(chapters)
    count = sum(len(c) for b in bible for c in b)
    assert count == 31102, count
    return bible


def book_index(plan_name):
    name = PLAN_NAMES.get(plan_name, plan_name)
    name = re.sub(r"^([123])(?=[A-Z])", r"\1 ", name)
    return BOOKS.index(name)


def parse_ref(ref, bible):
    plan_name, rng = ref.strip().rsplit(" ", 1)
    b = book_index(plan_name)
    m = re.fullmatch(r"(\d+):(\d+)-(\d+):(\d+)", rng)
    if m:
        sc, sv, ec, ev = map(int, m.groups())
    elif re.fullmatch(r"(\d+):(\d+)-(\d+)", rng):
        sc, sv, ev = map(int, re.fullmatch(r"(\d+):(\d+)-(\d+)", rng).groups())
        ec = sc
    elif re.fullmatch(r"(\d+):(\d+)", rng):
        sc, sv = map(int, rng.split(":"))
        ec, ev = sc, sv
    elif re.fullmatch(r"(\d+)-(\d+)", rng):  # one-chapter books: "Jude 1-25"
        assert len(bible[b]) == 1, ref
        sc = ec = 1
        sv, ev = map(int, rng.split("-"))
    else:
        raise ValueError(ref)
    assert 1 <= sc <= ec <= len(bible[b]), ref
    assert 1 <= sv <= len(bible[b][sc - 1]), ref
    if ev > len(bible[b][ec - 1]):
        # The plan follows the NLT's verse numbers; a few differ from the KJV
        # (3 John has 15 verses in the NLT, 14 in the KJV).
        ev = len(bible[b][ec - 1])
        rng = ("%d:%d-%d:%d" % (sc, sv, ec, ev) if sc != ec else "%d:%d-%d" % (sc, sv, ev)) \
            if ":" in rng else "%d-%d" % (sv, ev)
        print("adjusted to KJV verse count:", ref, "->", rng)
    assert 1 <= ev <= len(bible[b][ec - 1]), ref
    assert (sc, sv) <= (ec, ev), ref
    name = "Psalm" if b == 18 else BOOKS[b]
    if len(bible[b]) == 1:
        label = "%s %d%s%d" % (name, sv, DASH, ev) if sv != ev else "%s %d" % (name, sv)
    else:
        label = "%s %s" % (name, rng.replace("-", DASH))
    return {"b": b, "sc": sc, "sv": sv, "ec": ec, "ev": ev}, label


def build_plan(plan_json, bible):
    with open(plan_json, encoding="utf-8") as f:
        raw = json.load(f)["data2"]
    assert len(raw) == 365, len(raw)
    days = []
    i = 0
    for month, ndays in enumerate(MONTH_DAYS):
        for day in range(1, ndays + 1):
            refs = [parse_ref(r, bible) for r in raw[i]]
            # A day that finishes one Old Testament book and starts the next
            # lists both; they are read as one Old Testament passage.
            while len(refs) > 4:
                (s1, l1), (s2, l2) = refs[0], refs[1]
                merged = (s1 if isinstance(s1, list) else [s1]) + [s2]
                refs = [(merged, l1 + "; " + l2)] + refs[2:]
            assert len(refs) == 4, raw[i]
            parts = []
            for n, (seg, label) in enumerate(refs):
                segs = seg if isinstance(seg, list) else [seg]
                parts.append({"l": label, "s": segs})
            assert parts[2]["s"][0]["b"] == 18 and parts[3]["s"][0]["b"] == 19, raw[i]
            assert parts[1]["s"][0]["b"] >= 39 and parts[0]["s"][0]["b"] < 39, raw[i]
            days.append({"m": month + 1, "d": day, "t": "%s %d" % (MONTHS[month], day), "p": parts})
            i += 1
    return days


def main():
    if len(sys.argv) != 3:
        sys.exit(__doc__)
    root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
    out = os.path.join(root, "qml", "data")
    os.makedirs(out, exist_ok=True)
    bible = load_bible(sys.argv[1])
    for i, chapters in enumerate(bible):
        with open(os.path.join(out, "b%02d.qml" % i), "w", encoding="utf-8") as f:
            f.write("// %s, King James Version (public domain). Generated by tools/build_data.py.\n" % BOOKS[i])
            f.write("import QtQuick 2.0\n\nQtObject {\n    readonly property var c: ")
            f.write(js(chapters))
            f.write("\n}\n")
    with open(os.path.join(out, "books.js"), "w", encoding="utf-8") as f:
        f.write(".pragma library\n// Generated by tools/build_data.py.\n")
        f.write("var names = %s;\n" % js(BOOKS))
        f.write("var chapters = %s;\n" % js([len(b) for b in bible]))
        f.write("var ntStart = 39;\n")
    days = build_plan(sys.argv[2], bible)
    with open(os.path.join(out, "plan.js"), "w", encoding="utf-8") as f:
        f.write(".pragma library\n")
        f.write("// The One Year Bible reading plan, as followed by bibleinayearonline.com.\n")
        f.write("// Generated by tools/build_data.py. b = book index, sc:sv to ec:ev = range.\n")
        f.write("var partNames = %s;\n" % js(PART_NAMES))
        f.write("var days = [\n")
        f.write(",\n".join(js(d) for d in days))
        f.write("\n];\n")
    print("wrote %d books and %d plan days" % (len(bible), len(days)))


if __name__ == "__main__":
    main()
