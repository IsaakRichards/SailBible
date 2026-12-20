# SailBible

<img src="icons/256x256/harbour-sailbible.png" width="96" align="right" alt="SailBible icon">

A simple King James Bible for Sailfish OS, made for the Commodore Callback,
with the daily One Year Bible reading plan followed by
[bibleinayearonline.com](https://bibleinayearonline.com/).

- **Today**: the app opens on today's four readings (Old Testament, New
  Testament, Psalms, Proverbs). Tap one to read it, flip its switch to mark it
  read, or step to other days with the arrows.
- **Reading plan**: all 365 days, a month per section, with ticks for the days
  you have read. Long-press a day to mark it read or unread.
- **Read the Bible**: every book and chapter of the KJV, with previous/next
  chapter in the pull-down and push-up menus. The first page offers to
  continue where you left off.
- **Cover**: today's readings, crossed off as you read them.
- **Settings**: text size, verse spacing, clearing progress for a new year.

Everything is on the phone; the app needs no network and no permissions.
On February 29 the plan reads March 1, as the website does. The plan follows
the NLT's verse numbers; where the KJV differs (3 John has 14 verses, not 15)
the KJV's count is used.

## Install

Each push to `main` builds a release. Download the `.rpm` from the
[latest release](https://github.com/IsaakRichards/SailBible/releases/latest)
and open it on the phone (allow untrusted software in Settings), or run:

```sh
devel-su pkcon install-local harbour-sailbible-*.noarch.rpm
```

The app is pure QML run by `sailfish-qml`, so one noarch package fits aarch64
and armv7hl phones alike.

## Layout

| Path | What |
| --- | --- |
| `qml/harbour-sailbible.qml` | the window |
| `qml/pages/` | Today/day, reader, plan, books, chapters, settings |
| `qml/state/AppState.qml` | progress and settings (Nemo.Configuration), book loading |
| `qml/data/` | generated: KJV text (one file per book), `books.js`, `plan.js` |
| `tools/build_data.py` | regenerates `qml/data` from the sources below |
| `tools/make_icons.py` | draws the launcher icon |
| `tests/smoke.py` | runs every page on a stand-in Silica and checks all 365 days |
| `rpm/harbour-sailbible.spec` | the package |

## Building by hand

```sh
rpmbuild -bb rpm/harbour-sailbible.spec --define "_srcdir $PWD"
pip install PyQt5 && QT_QPA_PLATFORM=offscreen python3 tests/smoke.py
```

## Sources

- King James Version text (public domain), from
  [aruljohn/Bible-kjv](https://github.com/aruljohn/Bible-kjv)
- One Year Bible reading schedule, from
  [khornberg/readingplans](https://github.com/khornberg/readingplans), checked
  against bibleinayearonline.com

To regenerate the data:

```sh
python3 tools/build_data.py path/to/Bible-kjv path/to/esveverydayinword.json
```
