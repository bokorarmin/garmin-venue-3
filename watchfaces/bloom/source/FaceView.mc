import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;
import Toybox.System;

// Twelve petals, one per hour, with the current hour lit.
class FaceView extends BaseFace {
    function initialize() {
        BaseFace.initialize(76, 24);
    }

    function drawActive(dc as Dc, accent as Number) as Void {
        var hour = System.getClockTime().hour % 12;
        for (var i = 0; i < 12; i++) {
            petal(dc, i * 30, i == hour ? accent : shade(accent, i % 2 == 0 ? 34 : 24));
        }
        drawTime(dc, 218);
        drawDate(dc, 272, MUTED);
    }

    // An ellipse 60 wide and 92 long, 161 from the center.
    private function petal(dc as Dc, degrees as Number, color as Number) as Void {
        var turn = Math.toRadians(degrees);
        var cos = Math.cos(turn);
        var sin = Math.sin(turn);
        var shape = [] as Array<Point2D>;
        for (var i = 0; i < 32; i++) {
            var a = Math.PI * i / 16;
            var x = 30 * Math.cos(a);
            var y = 46 * Math.sin(a) - 161;
            shape.add([px(227 + x * cos - y * sin), px(227 + x * sin + y * cos)]);
        }
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.fillPolygon(shape);
    }
}
