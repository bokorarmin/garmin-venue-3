import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;

// A dial running off the left edge, with the digital time on the right.
class FaceView extends BaseFace {
    private const DIAL = 134;

    function initialize() {
        BaseFace.initialize(72, 28);
    }

    function drawActive(dc as Dc, accent as Number) as Void {
        dots(dc, DIAL, 180, 6, Graphics.COLOR_WHITE, -1);
        draw(dc, Graphics.COLOR_WHITE, accent);
    }

    function drawAlwaysOn(dc as Dc) as Void {
        draw(dc, AOD_COLOR, AOD_COLOR);
    }

    private function draw(dc as Dc, hourColor as Number, minuteColor as Number) as Void {
        spokeAt(dc, DIAL, hourAngle(), 0, 96, 10, hourColor);
        spokeAt(dc, DIAL, minuteAngle(), 0, 151, 7, minuteColor);
        disc(dc, DIAL, 227, 9, hourColor);
        number(dc, 382, 194, hourText(), hourColor);
        number(dc, 382, 260, System.getClockTime().min.format("%02d"), minuteColor);
    }
}
