#!/usr/bin/env python3
"""Runs SailBible's QML on a stand-in Silica toolkit and checks every page.

    pip install PyQt5 && python3 tests/smoke.py [SCREENSHOT_DIR]

The stand-in (tests/stubs) only mimics the Silica types the app uses, so this
catches QML errors, broken bindings and bad data, not Silica styling.
"""
import os
import re
import shutil
import sys
import tempfile

os.environ.setdefault("QT_QPA_PLATFORM", "offscreen")
os.environ.setdefault("QT_QUICK_BACKEND", "software")

from PyQt5.QtCore import QObject, QTimer, QUrl, pyqtSlot, qInstallMessageHandler  # noqa: E402
from PyQt5.QtGui import QGuiApplication  # noqa: E402
from PyQt5.QtQml import QQmlApplicationEngine  # noqa: E402
from PyQt5.QtQuick import QQuickWindow  # noqa: E402,F401

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
failures = []
messages = []


class Tester(QObject):
    def __init__(self, shots):
        super().__init__()
        self.shots = shots
        self.window = None
        self.checks = 0

    @pyqtSlot(bool, str)
    def check(self, ok, what):
        self.checks += 1
        if not ok:
            failures.append(what)

    @pyqtSlot(str)
    def grab(self, name):
        if self.shots and self.window:
            self.window.grabWindow().save(os.path.join(self.shots, name + ".png"))

    @pyqtSlot()
    def done(self):
        QTimer.singleShot(0, QGuiApplication.instance().quit)


def on_message(mode, context, text):
    messages.append(text)


def main():
    shots = sys.argv[1] if len(sys.argv) > 1 else None
    if shots:
        os.makedirs(shots, exist_ok=True)
    work = tempfile.mkdtemp()
    qml = os.path.join(work, "qml")
    shutil.copytree(os.path.join(ROOT, "qml"), qml)
    shutil.copy(os.path.join(ROOT, "tests", "Driver.qml"), qml)
    # Silica enums the stand-in cannot declare.
    for dirpath, _, files in os.walk(qml):
        for f in files:
            if f.endswith(".qml") and not re.match(r"b\d\d\.qml", f):
                p = os.path.join(dirpath, f)
                s = open(p, encoding="utf-8").read()
                s = s.replace("TruncationMode.Fade", "1").replace("Orientation.All", "0")
                open(p, "w", encoding="utf-8").write(s)

    if not os.environ.get("RAW"): qInstallMessageHandler(on_message)
    app = QGuiApplication(sys.argv)
    app.setOrganizationName("sailbible-test")
    engine = QQmlApplicationEngine()
    engine.setOfflineStoragePath(os.path.join(work, "storage"))
    engine.addImportPath(os.path.join(ROOT, "tests", "stubs"))
    tester = Tester(shots)
    engine.rootContext().setContextProperty("tester", tester)
    engine.load(QUrl.fromLocalFile(os.path.join(qml, "harbour-sailbible.qml")))
    if not engine.rootObjects():
        print("\n".join(messages))
        sys.exit("main QML failed to load")
    tester.window = engine.rootObjects()[0]
    engine.load(QUrl.fromLocalFile(os.path.join(qml, "Driver.qml")))
    QTimer.singleShot(60000, app.quit)
    app.exec_()

    # The stand-in has no Sailfish theme icons.
    messages[:] = [m for m in messages if "image://theme" not in m and "XDG_RUNTIME_DIR" not in m]
    problems = [m for m in messages if re.search(r"error|ReferenceError|TypeError|Unable|is not|Cannot|undefined|STUBERROR", m, re.I)]
    for m in messages:
        print("qml:", m)
    print("%d checks, %d failed, %d QML problems" % (tester.checks, len(failures), len(problems)))
    for f in failures[:20]:
        print("FAIL:", f)
    if failures or problems or tester.checks < 100:
        sys.exit(1)


if __name__ == "__main__":
    main()
