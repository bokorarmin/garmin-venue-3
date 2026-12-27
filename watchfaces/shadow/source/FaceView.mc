import Toybox.Graphics;
import Toybox.Lang;

// Hands over the digital time in large, dim digits.
class FaceView extends BaseFace {
    function initialize() {
        BaseFace.initialize(160, 28);
    }

    function drawActive(dc as Dc, accent as Number) as Void {
        drawTimeIn(dc, 227, shade(accent, 34));
        drawHands(dc, Graphics.COLOR_WHITE);
        disc(dc, 227, 227, 9, accent);
    }

    function drawAlwaysOn(dc as Dc) as Void {
        drawHands(dc, AOD_COLOR);
    }

    private function drawHands(dc as Dc, color as Number) as Void {
        spoke(dc, hourAngle(), -22, 108, 8, color);
        spoke(dc, minuteAngle(), -22, 184, 6, color);
    }
}
