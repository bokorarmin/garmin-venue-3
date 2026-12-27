import Toybox.Graphics;
import Toybox.Lang;

// Two rows of pine trees under a small moon.
class FaceView extends BaseFace {
    function initialize() {
        BaseFace.initialize(116, 28);
    }

    function drawActive(dc as Dc, accent as Number) as Void {
        disc(dc, 318, 232, 20, 0xEDE7D8);
        row(dc, 372, [[50, 96], [98, 120], [142, 88], [186, 112], [232, 92], [276, 122], [322, 94], [366, 116], [410, 90]], shade(accent, 30));
        row(dc, 430, [[20, 130], [82, 108], [150, 134], [222, 104], [292, 132], [362, 110], [432, 132]], shade(accent, 68));
        drawTime(dc, 130);
        drawDate(dc, 204, MUTED);
    }

    // Trees are [center, height], standing on ground that starts at y.
    private function row(dc as Dc, y as Number, trees as Array<Array<Number>>, color as Number) as Void {
        land(dc, [[0, y - 6], [454, y - 6]] as Array<Point2D>, color);
        for (var i = 0; i < trees.size(); i++) {
            var x = trees[i][0];
            var height = trees[i][1];
            for (var tier = 0; tier < 3; tier++) {
                var top = y - height + tier * height * 0.26;
                var bottom = top + height * 0.42;
                var half = height * (0.17 + tier * 0.075);
                dc.fillPolygon([[px(x), px(top)], [px(x - half), px(bottom)], [px(x + half), px(bottom)]] as Array<Point2D>);
            }
        }
    }
}
