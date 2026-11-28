import Toybox.Activity;
import Toybox.ActivityMonitor;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.Time;
import Toybox.Time.Gregorian;
import Toybox.WatchUi;

const C_TEXT = 0xFFFFFF;
const C_MUTED = 0xAAAAAA;
const C_ACCENT = 0xFF8800;
const C_HEART = 0xE5534B;

// Draws the whole face on every update: once a minute normally,
// once a second for a few seconds after you raise your wrist.
class SimpleView extends WatchUi.WatchFace {
    private var _sleeping as Boolean = false;

    function initialize() {
        WatchFace.initialize();
    }

    function onEnterSleep() as Void {
        _sleeping = true;
        WatchUi.requestUpdate();
    }

    function onExitSleep() as Void {
        _sleeping = false;
        WatchUi.requestUpdate();
    }

    function onUpdate(dc as Dc) as Void {
        var w = dc.getWidth();
        var h = dc.getHeight();
        var cx = w / 2;
        var just = Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER;

        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();
        dc.setAntiAlias(true);

        var clock = System.getClockTime();
        var now = Gregorian.info(Time.now(), Time.FORMAT_MEDIUM);
        var time = clock.hour.format("%02d") + ":" + clock.min.format("%02d");
        var date = (now.day_of_week as String).toUpper() + " " + now.day + " " + (now.month as String).toUpper();

        // AMOLED screens in always-on mode: time and date only, dimmed,
        // since lit pixels left in place for hours can burn in.
        if (_sleeping && System.getDeviceSettings().requiresBurnInProtection) {
            dc.setColor(C_MUTED, Graphics.COLOR_TRANSPARENT);
            dc.drawText(cx, h * 30 / 100, Graphics.FONT_SMALL, date, just);
            dc.drawText(cx, h * 50 / 100, Graphics.FONT_NUMBER_HOT, time, just);
            return;
        }

        // Date
        dc.setColor(C_ACCENT, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, h * 22 / 100, Graphics.FONT_SMALL, date, just);

        // Time
        dc.setColor(C_TEXT, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, h * 45 / 100, Graphics.FONT_NUMBER_THAI_HOT, time, just);

        // Heart rate, from the current reading or the most recent stored sample
        dc.setColor(C_HEART, Graphics.COLOR_TRANSPARENT);
        var hr = heartRate();
        dc.drawText(cx, h * 66 / 100, Graphics.FONT_SMALL, (hr == null ? "--" : hr.toString()) + " bpm", just);

        // Steps
        var steps = ActivityMonitor.getInfo().steps;
        dc.setColor(C_TEXT, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, h * 77 / 100, Graphics.FONT_TINY, (steps == null ? "--" : steps.toString()) + " steps", just);

        // Battery, red below 20%
        var batt = System.getSystemStats().battery;
        dc.setColor(batt < 20 ? C_HEART : C_MUTED, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, h * 87 / 100, Graphics.FONT_XTINY, batt.format("%d") + "%", just);
    }

    private function heartRate() as Number? {
        var info = Activity.getActivityInfo();
        if (info != null && info.currentHeartRate != null) {
            return info.currentHeartRate;
        }
        var sample = ActivityMonitor.getHeartRateHistory(1, true).next();
        if (sample != null && sample.heartRate != ActivityMonitor.INVALID_HR_SAMPLE) {
            return sample.heartRate;
        }
        return null;
    }
}
