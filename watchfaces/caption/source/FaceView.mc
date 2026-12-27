import Toybox.Graphics;
import Toybox.Lang;

// A clean dial with the digital time in small serif numbers.
class FaceView extends BaseFace {
    function initialize() {
        BaseFace.initialize(44, 28);
    }

    function drawActive(dc as Dc, accent as Number) as Void {
        for (var i = 0; i < 4; i++) {
            spoke(dc, i * 90, 196, 212, 5, Graphics.COLOR_WHITE);
        }
        drawCaption(dc, accent);
        drawHands(dc, Graphics.COLOR_WHITE);
        disc(dc, 227, 227, 9, accent);
    }

    function drawAlwaysOn(dc as Dc) as Void {
        drawCaption(dc, AOD_COLOR);
        drawHands(dc, AOD_COLOR);
    }

    private function drawHands(dc as Dc, color as Number) as Void {
        spoke(dc, hourAngle(), -18, 104, 9, color);
        spoke(dc, minuteAngle(), -18, 172, 6, color);
    }

    // Below the center, or the first other side that no hand covers. Each hand
    // can cover only one side, so there is always a free one.
    private function drawCaption(dc as Dc, color as Number) as Void {
        var spots = [[180, 227, 318], [0, 227, 136], [90, 332, 227], [270, 122, 227]];
        for (var i = 0; i < spots.size(); i++) {
            var side = spots[i][0];
            if (apart(side, hourAngle()) > 40 && apart(side, minuteAngle()) > 40) {
                serif(dc, spots[i][1], spots[i][2], 44, timeText(), color, false);
                return;
            }
        }
    }

    // The smaller angle between two directions.
    private function apart(a as Numeric, b as Numeric) as Numeric {
        var gap = (a - b).abs();
        return gap > 180 ? 360 - gap : gap;
    }
}
