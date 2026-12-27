import Toybox.Graphics;
import Toybox.Lang;

// The time in a serif typeface, with the date in color beneath.
class FaceView extends BaseFace {
    function initialize() {
        BaseFace.initialize(132, 32);
    }

    function drawActive(dc as Dc, accent as Number) as Void {
        serif(dc, 227, 212, 132, timeText(), Graphics.COLOR_WHITE, false);
        serif(dc, 227, 302, 32, dayName() + " " + dayNumber(), accent, false);
    }

    function drawAlwaysOn(dc as Dc) as Void {
        serif(dc, 227, 212, 110, timeText(), AOD_COLOR, false);
    }
}
