import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;
import Toybox.System;

// A dial of dots where only the current hour appears as a number.
class FaceView extends BaseFace {
    function initialize() {
        BaseFace.initialize(72, 28);
    }

    function drawActive(dc as Dc, accent as Number) as Void {
        dots(dc, 227, 186, 4, MUTED, System.getClockTime().hour % 12);
        drawHour(dc, accent);
        drawHands(dc, Graphics.COLOR_WHITE);
    }

    function drawAlwaysOn(dc as Dc) as Void {
        drawHour(dc, AOD_COLOR);
        drawHands(dc, AOD_COLOR);
    }

    private function drawHour(dc as Dc, color as Number) as Void {
        var hour = System.getClockTime().hour % 12;
        var a = Math.toRadians(hour * 30 - 90);
        var x = Math.round(227 + 172 * Math.cos(a)).toNumber();
        var y = Math.round(227 + 172 * Math.sin(a)).toNumber();
        serif(dc, x, y, 72, (hour == 0 ? 12 : hour).toString(), color, false);
    }

    private function drawHands(dc as Dc, color as Number) as Void {
        spoke(dc, hourAngle(), -18, 92, 9, color);
        spoke(dc, minuteAngle(), -18, 164, 6, color);
        disc(dc, 227, 227, 9, color);
    }
}
