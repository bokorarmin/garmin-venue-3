import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;
import Toybox.System;

// Three layers of sea that shift a little every minute.
class FaceView extends BaseFace {
    function initialize() {
        BaseFace.initialize(124, 28);
    }

    function drawActive(dc as Dc, accent as Number) as Void {
        var drift = System.getClockTime().min * Math.PI / 30;
        wave(dc, 300, 13, drift, shade(accent, 22));
        wave(dc, 335, 13, 1.6 - drift, shade(accent, 45));
        wave(dc, 372, 12, 3.1 + drift, shade(accent, 80));
        drawTime(dc, 155);
        drawDate(dc, 238, MUTED);
    }

    private function wave(dc as Dc, y as Number, height as Number, phase as Numeric, color as Number) as Void {
        var line = [] as Array<Point2D>;
        for (var i = 0; i <= 50; i++) {
            line.add([454 * i / 50.0, y + height * Math.sin(i / 50.0 * Math.PI * 3 + phase)]);
        }
        land(dc, line, color);
    }
}
