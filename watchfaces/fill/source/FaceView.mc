import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;

// Digits that fill with color from the bottom as the hour passes.
class FaceView extends BaseFace {
    private const TOP = 156;
    private const BOTTOM = 268;

    function initialize() {
        BaseFace.initialize(152, 28);
    }

    function drawActive(dc as Dc, accent as Number) as Void {
        drawTimeIn(dc, 212, shade(accent, 28));
        var level = BOTTOM - (BOTTOM - TOP) * System.getClockTime().min / 60;
        dc.setClip(0, px(level), dc.getWidth(), px(BOTTOM + 10) - px(level));
        drawTimeIn(dc, 212, accent);
        dc.clearClip();
        drawDate(dc, 316, MUTED);
    }
}
