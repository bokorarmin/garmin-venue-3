import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;
import Toybox.System;

// Mountains with the sun crossing behind them by day and the moon by night.
class FaceView extends BaseFace {
    function initialize() {
        BaseFace.initialize(112, 28);
    }

    function drawActive(dc as Dc, accent as Number) as Void {
        var clock = System.getClockTime();
        var hour = clock.hour + clock.min / 60.0;
        var day = hour >= 6 && hour < 18;
        // 0 at rise (6:00 or 18:00), 1 at set.
        var progress = (day ? hour - 6 : (hour + 6) - (hour >= 18 ? 24 : 0)) / 12.0;
        var x = 60 + 334 * progress;
        var y = 300 - 48 * Math.sin(Math.PI * progress);
        disc(dc, x, y, day ? 36 : 28, day ? accent : 0xEDE7D8);

        land(dc, [[0, 300], [70, 245], [125, 285], [205, 240], [275, 300], [345, 250], [454, 310]] as Array<Point2D>, shade(accent, 30));
        land(dc, [[0, 350], [90, 290], [165, 345], [255, 285], [340, 350], [400, 315], [454, 345]] as Array<Point2D>, shade(accent, 55));
        land(dc, [[0, 395], [110, 350], [200, 392], [320, 340], [454, 400]] as Array<Point2D>, shade(accent, 16));
        drawTime(dc, 128);
        drawDate(dc, 200, MUTED);
    }
}
