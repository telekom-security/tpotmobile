import contextlib
import io
from pathlib import Path
import sys
import tempfile
import unittest
from unittest.mock import patch

import test_mobile as mobile
from PyQt6.QtCore import QPointF, Qt
from PyQt6.QtTest import QTest

from modules.backend import SystemWorker
from modules.system import HELPER, SystemSampler
from tools import system_control


class BrightnessDataTests(unittest.TestCase):
    def test_sampler_reads_panel_without_ups_or_setting_brightness(self):
        with tempfile.TemporaryDirectory() as directory:
            panel = Path(directory) / "10-0045"
            panel.mkdir()
            (panel / "max_brightness").write_text("255")
            (panel / "brightness").write_text("153")
            select_panel = system_control.backlight

            def read_command(arguments, **kwargs):
                self.assertEqual(arguments, [HELPER, "brightness"])
                output = io.StringIO()
                with patch.object(sys, "argv", arguments), contextlib.redirect_stdout(output), \
                     patch.object(system_control, "backlight", lambda _: select_panel(panel.parent)), \
                     patch.object(system_control.os, "geteuid", return_value=1000):
                    self.assertEqual(system_control.main(), 0)
                return output.getvalue()

            with patch("modules.system.command", side_effect=read_command), \
                 patch("modules.ina219_module.INA219", side_effect=OSError("no UPS")):
                sampler = SystemSampler()
                self.assertEqual(sampler.sample()["brightness"], 60)
                (panel / "actual_brightness").write_text("51")
                self.assertEqual(sampler.sample()["brightness"], 20)
                self.assertEqual((panel / "brightness").read_text(), "153")

    def test_fixture_keeps_manual_value_across_samples(self):
        worker = SystemWorker("normal")
        values = []

        def capture(sample):
            values.append(sample["brightness"])
            worker.delivered.set()
            if len(values) == 1:
                worker.enqueue("brightness", 83)
            if len(values) == 3:
                worker.stop.set()

        worker.snapshot.connect(capture)
        with patch("modules.backend.time.monotonic", side_effect=range(0, 100, 6)):
            worker.run()
        self.assertEqual(values, [60, 83, 83])


class BrightnessSliderTests(unittest.TestCase):
    setUpClass = classmethod(mobile.QtTests.setUpClass.__func__)
    load_design = mobile.QtTests.load_design

    def test_drag_ignores_telemetry_and_commits_once_then_resyncs(self):
        backend, _, window = self.load_design(1280, 800)
        window.setProperty("page", 4)
        backend.receive_system({"brightness": 25})
        QTest.qWait(30)
        label = next(item for item in mobile.visual_items(window, "") if item.property("text") == "Brightness")
        row = label.parentItem()
        slider = next(item for item in row.childItems() if item.property("stepSize") == 1)
        percent = next(item for item in row.childItems() if item.property("text") == "25%")

        def point(fraction):
            return slider.mapToScene(QPointF(slider.width() * fraction, slider.height() / 2)).toPoint()

        QTest.mousePress(window, Qt.MouseButton.LeftButton, pos=point(.22))
        QTest.mouseMove(window, point(.8))
        value = round(slider.property("value"))
        self.assertGreater(value, 70)
        backend.receive_system({"brightness": 31})
        self.assertEqual(percent.property("text"), f"{value}%")
        self.assertEqual(backend.system_worker.actions, [])
        QTest.mouseRelease(window, Qt.MouseButton.LeftButton, pos=point(.8))
        self.assertEqual(backend.system_worker.actions, [("brightness", value)])
        backend.receive_system({"brightness": 32})
        self.assertEqual(percent.property("text"), f"{value}%")
        backend.receive_system({"brightnessRequest": value, "brightness": value - 1})
        self.assertEqual(percent.property("text"), f"{value - 1}%")
        backend.receive_system({"brightness": 45})
        self.assertEqual(round(slider.property("value")), 45)
        track = slider.property("background")
        fill = next(child for child in track.childItems() if child.width() > 0)
        self.assertEqual(fill.x(), 0)
        self.assertAlmostEqual(fill.width() / track.width(), (45 - 5) / 95, places=2)
