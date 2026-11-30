import os
from pathlib import Path
import unittest

os.environ.setdefault("QT_QPA_PLATFORM", "offscreen")

from PyQt6.QtCore import QPoint, Qt, QUrl
from PyQt6.QtGui import QGuiApplication
from PyQt6.QtQuick import QQuickView
from PyQt6.QtTest import QTest

from modules.backend import Backend
from modules.events import normalize


def event(n):
    return normalize({"_index": "test", "_id": str(n), "_source": {
        "@timestamp": f"2026-01-01T00:00:{n:02d}Z", "type": "Fixture",
    }}).variant()


class StreamPresentationTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.app = QGuiApplication.instance() or QGuiApplication([])

    def setUp(self):
        self.backend = Backend("normal")
        self.addCleanup(self.backend.close)

    def snapshot(self, high, low):
        fresh = [event(i) for i in range(high, low, -1)]
        self.backend.receive_data({"events": fresh + self.backend.events.rows, "fresh": fresh})

    def test_burst_advances_stream_and_alarm_together_to_latest_snapshot(self):
        self.snapshot(1, 0)
        self.snapshot(30, 1)
        self.assertEqual(self.backend.events.rows[0], event(1))
        self.assertEqual(self.backend.selected, event(1))
        self.snapshot(50, 30)
        QTest.qWait(1350)
        self.assertEqual(self.backend.selected, event(50))
        self.assertEqual(self.backend.events.rows[0], self.backend.selected)

    def test_highlighted_card_and_alarm_have_same_identity_before_and_after_tick(self):
        view = QQuickView()
        view.rootContext().setContextProperty("backend", self.backend)
        view.rootContext().setContextProperty("uiMonoFamily", "monospace")
        view.resize(500, 300)
        view.setResizeMode(QQuickView.ResizeMode.SizeRootObjectToView)
        view.setSource(QUrl.fromLocalFile(str(Path(__file__).resolve().parents[1] / "qml/EventFeed.qml")))
        view.show()
        self.addCleanup(view.close)
        self.snapshot(1, 0)
        self.snapshot(7, 1)
        QTest.qWait(80)
        self.assertEqual(self.backend.selected, event(1))
        self.assertTrue(view.rootObject().itemAtIndex(0).property("chosen"))
        for expected in (1, 7):
            if expected == 7:
                QTest.qWait(1350)
            card = view.rootObject().itemAtIndex(0)
            self.assertTrue(card.property("chosen"))
            self.assertEqual(card.property("identity"), event(expected)["identity"])
            self.assertEqual(card.property("identity"), self.backend.selected["identity"])

    def test_hold_flushes_waiting_stream_without_changing_user_selection(self):
        self.snapshot(1, 0)
        self.snapshot(30, 1)
        self.backend.selectEvent(event(1)["identity"])
        self.assertEqual(self.backend.selected, event(1))
        self.assertEqual(self.backend.events.rows[0], event(30))

    def test_hold_browse_and_resume_in_real_grid(self):
        view = QQuickView()
        view.rootContext().setContextProperty("backend", self.backend)
        view.rootContext().setContextProperty("uiMonoFamily", "monospace")
        view.setResizeMode(QQuickView.ResizeMode.SizeRootObjectToView)
        view.resize(320, 290)
        view.setSource(QUrl.fromLocalFile(str(Path(__file__).resolve().parents[1] / "qml/EventFeed.qml")))
        view.show()
        self.addCleanup(view.close)
        feed = view.rootObject()
        self.snapshot(30, 0)
        QTest.qWait(60)
        self.backend.selectEvent(event(22)["identity"])
        self.snapshot(42, 30)
        QTest.qWait(80)
        self.assertTrue(feed.property("atYBeginning"))
        self.assertEqual(self.backend.selected, event(22))

        QTest.mousePress(view, Qt.MouseButton.LeftButton, pos=QPoint(100, 240))
        for y in range(220, 49, -10):
            QTest.mouseMove(view, QPoint(100, y), 12)
        QTest.mouseRelease(view, Qt.MouseButton.LeftButton, pos=QPoint(100, 50))
        QTest.qWait(350)
        self.snapshot(45, 42)
        QTest.qWait(60)
        self.assertFalse(feed.property("atYBeginning"))
        self.assertEqual(self.backend.selected, event(22))
        self.backend.followLive()
        QTest.qWait(60)
        self.assertTrue(feed.property("atYBeginning"))
        self.assertEqual(self.backend.selected, event(45))
        # Explicit Live must work even when the selection is already following.
        feed.positionViewAtEnd()
        self.backend.followLive()
        QTest.qWait(60)
        self.assertTrue(feed.property("atYBeginning"))
