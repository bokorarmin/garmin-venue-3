import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;

// A classic analog dial.
class FaceView extends BaseFace {
    function initialize() {
        BaseFace.initialize(112, 26);
    }

    function drawActive(dc as Dc, accent as Number) as Void {
        for (var i = 1; i < 12; i++) {
            var quarter = i % 3 == 0;
            spoke(dc, i * 30, quarter ? 174 : 186, 206, quarter ? 5 : 3, Graphics.COLOR_WHITE);
        }
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.fillRoundedRectangle(px(216), px(19), px(5), px(36), px(2));
        dc.fillRoundedRectangle(px(233), px(19), px(5), px(36), px(2));

        drawDate(dc, 312, MUTED);
        drawHands(dc, 9, 6, Graphics.COLOR_WHITE);
        spoke(dc, System.getClockTime().sec * 6, -34, 184, 3, accent);
        disc(dc, 227, 227, 9, accent);
    }

    function drawAlwaysOn(dc as Dc) as Void {
        for (var i = 0; i < 12; i += 3) {
            spoke(dc, i * 30, 190, 206, 3, AOD_COLOR);
        }
        drawHands(dc, 7, 5, AOD_COLOR);
    }

    private function drawHands(dc as Dc, hourWidth as Number, minuteWidth as Number, color as Number) as Void {
        var clock = System.getClockTime();
        spoke(dc, (clock.hour % 12) * 30 + clock.min / 2.0, 0, 112, hourWidth, color);
        spoke(dc, clock.min * 6, 0, 168, minuteWidth, color);
    }
}
