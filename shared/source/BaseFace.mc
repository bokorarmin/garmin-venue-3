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
    private var _serif as Dictionary<Number, FontType> = {} as Dictionary<Number, FontType>;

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
        drawTimeIn(dc, y, Graphics.COLOR_WHITE);
    }

    function drawTimeIn(dc as Dc, y as Number, color as Number) as Void {
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.drawText(px(227), px(y), _timeFont, timeText(), CENTERED);
    }

    // Text in the face's time font, centered anywhere.
    function number(dc as Dc, x as Number, y as Number, words as String, color as Number) as Void {
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.drawText(px(x), px(y), _timeFont, words, CENTERED);
    }

    function drawDate(dc as Dc, y as Number, color as Number) as Void {
        var now = Gregorian.info(Time.now(), Time.FORMAT_MEDIUM);
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.drawText(px(227), px(y), _dateFont, Lang.format("$1$ $2$", [now.day_of_week, now.day]).toUpper(), CENTERED);
    }

    function label(dc as Dc, y as Number, size as Number, words as String, color as Number) as Void {
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.drawText(px(227), px(y), font(size, Graphics.FONT_XTINY), words, CENTERED);
    }

    // Serif text, placed from its left edge or centered.
    function serif(dc as Dc, x as Number, y as Number, size as Number, words as String, color as Number, left as Boolean) as Void {
        var justify = left ? Graphics.TEXT_JUSTIFY_LEFT : Graphics.TEXT_JUSTIFY_CENTER;
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.drawText(px(x), px(y), serifFont(size), words, justify | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    // True if every line of serif text is at most this wide.
    function fits(dc as Dc, lines as Array<String>, size as Number, width as Number) as Boolean {
        for (var i = 0; i < lines.size(); i++) {
            if (dc.getTextWidthInPixels(lines[i], serifFont(size)) > px(width)) {
                return false;
            }
        }
        return true;
    }

    private function serifFont(size as Number) as FontType {
        var known = _serif[size];
        if (known == null) {
            known = Graphics.getVectorFont({:face => "PridiRegular", :size => px(size)});
            if (known == null) {
                known = Graphics.FONT_SMALL;
            }
            _serif[size] = known;
        }
        return known;
    }

    // Written out here because the watch only provides short names.
    function dayName() as String {
        var names = ["sunday", "monday", "tuesday", "wednesday", "thursday", "friday", "saturday"];
        return names[(Gregorian.info(Time.now(), Time.FORMAT_SHORT).day_of_week as Number) - 1];
    }

    function dayNumber() as Number {
        return Gregorian.info(Time.now(), Time.FORMAT_SHORT).day;
    }

    function disc(dc as Dc, x as Numeric, y as Numeric, r as Numeric, color as Number) as Void {
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(px(x), px(y), px(r));
    }

    // Round-ended line between two distances from the center along one angle
    // (degrees clockwise from 12). A negative distance is the opposite side.
    function spoke(dc as Dc, degrees as Numeric, from as Number, to as Number, width as Number, color as Number) as Void {
        spokeAt(dc, 227, degrees, from, to, width, color);
    }

    // The same, for a dial whose center is moved sideways to cx.
    function spokeAt(dc as Dc, cx as Number, degrees as Numeric, from as Number, to as Number, width as Number, color as Number) as Void {
        var a = Math.toRadians(degrees - 90);
        var x1 = cx + from * Math.cos(a);
        var y1 = 227 + from * Math.sin(a);
        var x2 = cx + to * Math.cos(a);
        var y2 = 227 + to * Math.sin(a);
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(px(width));
        dc.drawLine(px(x1), px(y1), px(x2), px(y2));
        if (width > 4) {
            disc(dc, x1, y1, width / 2.0, color);
            disc(dc, x2, y2, width / 2.0, color);
        }
    }

    // Twelve dots around a dial, larger at 12, 3, 6 and 9. Skips one hour.
    function dots(dc as Dc, cx as Number, radius as Number, large as Number, largeColor as Number, skip as Number) as Void {
        for (var i = 0; i < 12; i++) {
            if (i != skip) {
                var a = Math.toRadians(i * 30 - 90);
                var quarter = i % 3 == 0;
                disc(dc, cx + radius * Math.cos(a), 227 + radius * Math.sin(a), quarter ? large : 4, quarter ? largeColor : MUTED);
            }
        }
    }

    // Degrees clockwise from 12.
    function hourAngle() as Float {
        var clock = System.getClockTime();
        return (clock.hour % 12) * 30 + clock.min / 2.0;
    }

    function minuteAngle() as Number {
        return System.getClockTime().min * 6;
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

    // Follows the watch's 12 or 24 hour setting.
    function hourText() as String {
        var hour = System.getClockTime().hour;
        if (System.getDeviceSettings().is24Hour) {
            return hour.format("%02d");
        }
        return (hour % 12 == 0 ? 12 : hour % 12).toString();
    }

    function timeText() as String {
        return hourText() + ":" + System.getClockTime().min.format("%02d");
    }

    function px(size as Numeric) as Number {
        return Math.round(size * _s).toNumber();
    }

    private function font(size as Number, fallback as FontType) as FontType {
        var scaled = Graphics.getVectorFont({:face => ["RobotoRegular", "RobotoCondensedRegular"], :size => px(size)});
        return scaled == null ? fallback : scaled;
    }
}
