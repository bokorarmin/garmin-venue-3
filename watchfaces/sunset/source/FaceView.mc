import Toybox.Graphics;
import Toybox.Lang;

// A striped retro sun.
class FaceView extends BaseFace {
    function initialize() {
        BaseFace.initialize(104, 26);
    }

    function drawActive(dc as Dc, accent as Number) as Void {
        disc(dc, 227, 162, 108, accent);
        var stripes = [[186, 5], [206, 8], [227, 11], [249, 14]];
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        for (var i = 0; i < stripes.size(); i++) {
            dc.fillRectangle(px(110), px(stripes[i][0]), px(234), px(stripes[i][1]));
        }
        drawTime(dc, 330);
        drawDate(dc, 396, MUTED);
    }
}
