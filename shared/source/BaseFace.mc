import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;
import Toybox.System;
import Toybox.Time;
import Toybox.Time.Gregorian;
import Toybox.WatchUi;

// Common parts of a watch face: scaling, sleep, always-on mode, time and date.
// Coordinates are for the Venu 3's 454 px screen, center (227, 227); px()
// scales them to other sizes.
class BaseFace extends WatchUi.WatchFace {
    const MUTED = 0x9AA5B1;
    const AOD_COLOR = 0x7A8590;
    const CENTERED = Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER;

    protected var _s as Float = 1.0;
    private var _asleep as Boolean = false;
    private var _timeSize as Number;
    private var _dateSize as Number;
    private var _timeFont as FontType = Graphics.FONT_NUMBER_HOT;
    private var _dateFont as FontType = Graphics.FONT_XTINY;
    private var _aodFont as FontType = Graphics.FONT_NUMBER_MEDIUM;

    function initialize(timeSize as Number, dateSize as Number) {
        WatchFace.initialize();
        _timeSize = timeSize;
        _dateSize = dateSize;
    }

    // Overridden by each face.
    function drawActive(dc as Dc, accent as Number) as Void {
    }

    function drawAlwaysOn(dc as Dc) as Void {
        dc.setColor(AOD_COLOR, Graphics.COLOR_TRANSPARENT);
        dc.drawText(px(227), px(227), _aodFont, timeText(), CENTERED);
    }

    function onLayout(dc as Dc) as Void {
        _s = dc.getWidth() / 454.0;
        _timeFont = font(_timeSize, _timeFont);
        _dateFont = font(_dateSize, _dateFont);
        _aodFont = font(110, _aodFont);
    }

    function onEnterSleep() as Void {
        _asleep = true;
        WatchUi.requestUpdate();
    }

    function onExitSleep() as Void {
        _asleep = false;
        WatchUi.requestUpdate();
    }

    function onUpdate(dc as Dc) as Void {
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();
        dc.setAntiAlias(true);
        if (_asleep) {
            drawAlwaysOn(dc);
            blankRows(dc);
        } else {
            drawActive(dc, Theme.accent());
        }
    }

    // Burn-in protection: half the rows are black, and which half swaps every
    // minute, so no pixel stays lit for two minutes in a row.
    private function blankRows(dc as Dc) as Void {
        dc.setAntiAlias(false);
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        for (var y = (System.getClockTime().min % 2) * 2; y < dc.getHeight(); y += 4) {
            dc.fillRectangle(0, y, dc.getWidth(), 2);
        }
    }

    // ---- drawing helpers ----

    function drawTime(dc as Dc, y as Number) as Void {
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(px(227), px(y), _timeFont, timeText(), CENTERED);
    }

    function drawDate(dc as Dc, y as Number, color as Number) as Void {
        var now = Gregorian.info(Time.now(), Time.FORMAT_MEDIUM);
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.drawText(px(227), px(y), _dateFont, Lang.format("$1$ $2$", [now.day_of_week, now.day]).toUpper(), CENTERED);
    }

    function disc(dc as Dc, x as Numeric, y as Numeric, r as Numeric, color as Number) as Void {
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(px(x), px(y), px(r));
    }

    // Round-ended line between two distances from the center along one angle
    // (degrees clockwise from 12). A negative distance is the opposite side.
    function spoke(dc as Dc, degrees as Numeric, from as Number, to as Number, width as Number, color as Number) as Void {
        var a = Math.toRadians(degrees - 90);
        var x1 = 227 + from * Math.cos(a);
        var y1 = 227 + from * Math.sin(a);
        var x2 = 227 + to * Math.cos(a);
        var y2 = 227 + to * Math.sin(a);
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(px(width));
        dc.drawLine(px(x1), px(y1), px(x2), px(y2));
        if (width > 4) {
            disc(dc, x1, y1, width / 2.0, color);
            disc(dc, x2, y2, width / 2.0, color);
        }
    }

    // Fills everything below a line of points. Connect IQ allows 64 points.
    function land(dc as Dc, line as Array<Point2D>, color as Number) as Void {
        var shape = [[0, px(454)]] as Array<Point2D>;
        for (var i = 0; i < line.size(); i++) {
            shape.add([px(line[i][0]), px(line[i][1])]);
        }
        shape.add([px(454), px(454)]);
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.fillPolygon(shape);
    }

    function shade(accent as Number, percent as Number) as Number {
        return Theme.mix(Graphics.COLOR_BLACK, accent, percent / 100.0);
    }

    function timeText() as String {
        var clock = System.getClockTime();
        var minutes = clock.min.format("%02d");
        if (System.getDeviceSettings().is24Hour) {
            return clock.hour.format("%02d") + ":" + minutes;
        }
        return (clock.hour % 12 == 0 ? 12 : clock.hour % 12).toString() + ":" + minutes;
    }

    function px(size as Numeric) as Number {
        return Math.round(size * _s).toNumber();
    }

    private function font(size as Number, fallback as FontType) as FontType {
        var scaled = Graphics.getVectorFont({:face => ["RobotoRegular", "RobotoCondensedRegular"], :size => px(size)});
        return scaled == null ? fallback : scaled;
    }
}
