import unittest

from tests import test_mobile
from modules.events import target_service
from PyQt6.QtGui import QFont, QFontDatabase, QFontMetricsF, QGuiApplication
from PyQt6.QtTest import QTest


class PortLayoutTests(unittest.TestCase):
    def test_live_service_labels_fit_beside_aligned_tracks(self):
        self.application = QGuiApplication.instance() or QGuiApplication([])
        previous = self.application.font()
        self.addCleanup(self.application.setFont, previous)
        families = QFontDatabase.families()
        family = next((f for f in ("DejaVu Sans", "Helvetica") if f in families), previous.family())
        self.application.setFont(QFont(family))

        services = [(9200, 1234567), (11211, 1488), (65535, 467), (5432, 8)]
        for width, height in ((800, 480), (1280, 800)):
            backend, engine, window = test_mobile.QtTests.load_design(self, width, height)
            window.setProperty("page", 3)
            backend.state["services"] = [{**target_service(port)._asdict(), "count": count} for port, count in services]
            backend.stateChanged.emit()
            QTest.qWait(60)
            tracks = test_mobile.visual_items(window, "portTrack")
            self.assertEqual(len(tracks), len(services))
            for track, (port, _) in zip(tracks, services):
                name = f"{target_service(port).protocol} / {port}"
                with self.subTest(size=(width, height), service=name):
                    label = next(item for item in track.parentItem().childItems()
                                 if item.property("text") == name)
                    required = QFontMetricsF(label.property("font")).horizontalAdvance(name)
                    self.assertGreaterEqual(label.width(), required)
                    self.assertFalse(label.property("truncated"))
                    self.assertLessEqual(label.x() + label.width(), track.x())
                    self.assertGreater(track.width(), 0)
                    self.assertAlmostEqual(track.width(), tracks[0].width(), delta=1)
