import Toybox.Activity;
import Toybox.ActivityMonitor;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;
import Toybox.System;
import Toybox.Time;
import Toybox.Time.Gregorian;
import Toybox.Weather;
import Toybox.WatchUi;

const C_TEXT = 0xFFFFFF;
const C_MUTED = 0xAAAAAA;
const C_ACCENT = 0xFFAA00;
const C_HEART = 0xE5534B;
const C_TRACK = 0x333333;

// Draws the whole face on every update: once a minute normally,
// once a second for a few seconds after you raise your wrist.
class SimpleView extends WatchUi.WatchFace {
    private var _sleeping as Boolean = false;
    private var _scene as WatchUi.BitmapResource?;

    function initialize() {
        WatchFace.initialize();
    }

    // Load images once, here, rather than on every update.
    function onLayout(dc as Dc) as Void {
        _scene = WatchUi.loadResource(Rez.Drawables.Scene) as WatchUi.BitmapResource;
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

        // AMOLED screens in always-on mode: time and date only, dimmed and with no picture,
        // since lit pixels left in place for hours can burn in.
        if (_sleeping && System.getDeviceSettings().requiresBurnInProtection) {
            dc.setColor(C_MUTED, Graphics.COLOR_TRANSPARENT);
            dc.drawText(cx, h * 30 / 100, Graphics.FONT_SMALL, date, just);
            dc.drawText(cx, h * 50 / 100, Graphics.FONT_NUMBER_HOT, time, just);
            return;
        }

        // The picture along the bottom, centred
        if (_scene != null) {
            dc.drawBitmap((w - _scene.getWidth()) / 2, h - _scene.getHeight(), _scene);
        }

        // Step goal as a ring round the edge, filling clockwise from the top
        var am = ActivityMonitor.getInfo();
        drawGoalRing(dc, am.steps, am.stepGoal);

        // Today's session from Plan.mc, dimmed on rest days
        var day = Gregorian.info(Time.now(), Time.FORMAT_SHORT);
        var ymd = day.year * 10000 + (day.month as Number) * 100 + day.day;
        var plan = Plan.today(ymd, day.day_of_week as Number);
        dc.setColor(Plan.isRest(plan) ? C_MUTED : C_TEXT, Graphics.COLOR_TRANSPARENT);
        var planY = h * 10 / 100;
        dc.drawText(cx, planY, fitFont(dc, plan, planY), plan, just);

        // Battery, on the picture near the bottom, red below 20%
        var batt = System.getSystemStats().battery;
        dc.setColor(batt < 20 ? C_HEART : C_TEXT, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, h * 91 / 100, Graphics.FONT_XTINY, batt.format("%d") + "%", just);

        // Date
        dc.setColor(C_ACCENT, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, h * 21 / 100, Graphics.FONT_SMALL, date, just);

        // Time
        dc.setColor(C_TEXT, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, h * 38 / 100, Graphics.FONT_NUMBER_THAI_HOT, time, just);

        // Heart rate and the temperature where the phone says you are
        var hr = heartRate();
        var temp = temperature();
        dc.setColor(C_HEART, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx - w / 6, h * 55 / 100, Graphics.FONT_SMALL, (hr == null ? "--" : hr.toString()) + " bpm", just);
        dc.setColor(C_TEXT, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx + w / 6, h * 55 / 100, Graphics.FONT_SMALL, temp == null ? "--" : temp, just);

        // Steps, floors climbed and calories
        var line = num(am.steps) + " steps   " + num(am.floorsClimbed) + " fl   " + num(am.calories) + " kcal";
        dc.setColor(C_MUTED, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, h * 63 / 100, Graphics.FONT_XTINY, line, just);
    }

    private function drawGoalRing(dc as Dc, steps as Number?, goal as Number?) as Void {
        var w = dc.getWidth();
        var r = w / 2 - 5;
        dc.setPenWidth(6);
        dc.setColor(C_TRACK, Graphics.COLOR_TRANSPARENT);
        dc.drawCircle(w / 2, dc.getHeight() / 2, r);
        if (steps == null || goal == null || goal <= 0 || steps <= 0) {
            return;
        }
        var frac = steps.toFloat() / goal;
        dc.setColor(C_ACCENT, Graphics.COLOR_TRANSPARENT);
        if (frac >= 1.0) {
            dc.drawCircle(w / 2, dc.getHeight() / 2, r);
        } else {
            // Arcs are measured in degrees anticlockwise from three o'clock.
            var end = 90 - (360 * frac).toNumber();
            dc.drawArc(w / 2, dc.getHeight() / 2, r, Graphics.ARC_CLOCKWISE, 90, end);
        }
        dc.setPenWidth(1);
    }

    // Near the top of a round screen there is little width, so use the larger font
    // only if the text clears the ring at the height of the text's top edge.
    private function fitFont(dc as Dc, text as String, y as Number) as Graphics.FontType {
        var fonts = [Graphics.FONT_TINY, Graphics.FONT_XTINY];
        var r = dc.getWidth() / 2 - 14;     // inside the ring, with a small margin
        for (var i = 0; i < fonts.size(); i++) {
            var top = y - dc.getFontHeight(fonts[i]) / 2;
            var dy = dc.getHeight() / 2 - top;
            var room = dy < r ? 2 * Math.sqrt(r * r - dy * dy) : 0;
            if (dc.getTextWidthInPixels(text, fonts[i]) <= room) {
                return fonts[i];
            }
        }
        return Graphics.FONT_XTINY;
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

    // From Garmin's weather service via the phone, in the units the watch is set to.
    private function temperature() as String? {
        var wx = Weather.getCurrentConditions();
        if (wx == null || wx.temperature == null) {
            return null;
        }
        var t = wx.temperature as Numeric;
        if (System.getDeviceSettings().temperatureUnits == System.UNIT_STATUTE) {
            return (t * 9 / 5 + 32).format("%d") + "°F";
        }
        return t.format("%d") + "°C";
    }

    private function num(n as Number?) as String {
        return n == null ? "--" : n.toString();
    }
}
