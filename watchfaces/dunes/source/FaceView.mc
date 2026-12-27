import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;

// Three smooth desert dunes with a low sun.
class FaceView extends BaseFace {
    function initialize() {
        BaseFace.initialize(116, 28);
    }

    function drawActive(dc as Dc, accent as Number) as Void {
        disc(dc, 142, 252, 30, 0xEDE7D8);
        dune(dc, 292, 34, 5.2, 2.6, shade(accent, 26));
        dune(dc, 338, 30, 4.4, 0.4, shade(accent, 52));
        dune(dc, 388, 20, 5.0, 3.4, shade(accent, 84));
        drawTime(dc, 128);
        drawDate(dc, 202, MUTED);
    }

    private function dune(dc as Dc, y as Number, height as Number, length as Float, phase as Float, color as Number) as Void {
        var line = [] as Array<Point2D>;
        for (var i = 0; i <= 50; i++) {
            line.add([454 * i / 50.0, y + height * Math.sin(i / 50.0 * length + phase)]);
        }
        land(dc, line, color);
    }
}
