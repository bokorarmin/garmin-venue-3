import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;
import Toybox.Time;

// The current moon phase, drawn as seen from the northern hemisphere.
class FaceView extends BaseFace {
    private const X = 227;
    private const Y = 138;
    private const R = 78;
    private const NEW_MOON = 947182440; // 2000-01-06 18:14 UTC
    private const CYCLE = 2551443; // seconds from one new moon to the next

    function initialize() {
        BaseFace.initialize(112, 28);
    }

    function drawActive(dc as Dc, accent as Number) as Void {
        var stars = [[92, 120, 3], [120, 205, 2], [70, 225, 2], [345, 95, 3], [372, 170, 2], [338, 215, 3], [150, 62, 2], [298, 48, 2], [390, 235, 2]];
        for (var i = 0; i < stars.size(); i++) {
            disc(dc, stars[i][0], stars[i][1], stars[i][2], 0xC9D1DA);
        }
        drawMoon(dc, ((Time.now().value() - NEW_MOON) % CYCLE).toFloat() / CYCLE);
        drawTime(dc, 296);
        drawDate(dc, 370, accent);
    }

    // phase: 0 is new, 0.5 is full.
    private function drawMoon(dc as Dc, phase as Float) as Void {
        disc(dc, X, Y, R, 0x1B2027);

        // Down the sunlit edge, then back up the line between light and dark.
        var side = phase < 0.5 ? 1 : -1;
        var inner = side * Math.cos(2 * Math.PI * phase);
        var shape = [] as Array<Point2D>;
        for (var i = 0; i <= 28; i++) {
            shape.add(edge(i, side));
        }
        for (var i = 28; i >= 0; i--) {
            shape.add(edge(i, inner));
        }
        dc.setColor(0xEDE7D8, Graphics.COLOR_TRANSPARENT);
        dc.fillPolygon(shape);

        var craters = [[-27, -20, 11], [-5, 30, 15], [18, -26, 7]];
        for (var i = 0; i < craters.size(); i++) {
            var x = craters[i][0];
            var y = craters[i][1];
            var r = craters[i][2];
            var terminator = inner * Math.sqrt(R * R - y * y);
            if ((x - terminator) * side > r) {
                disc(dc, X + x, Y + y, r, 0xD8D0BD);
            }
        }
    }

    private function edge(step as Number, stretch as Numeric) as Point2D {
        var a = Math.PI * step / 28 - Math.PI / 2;
        return [px(X + R * stretch * Math.cos(a)), px(Y + R * Math.sin(a))];
    }
}
