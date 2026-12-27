import Toybox.Graphics;
import Toybox.Lang;

// The time spelled out, one word per line.
class FaceView extends BaseFace {
    function initialize() {
        BaseFace.initialize(74, 28);
    }

    function drawActive(dc as Dc, accent as Number) as Void {
        var bottom = drawWords(dc, Words.now(), accent, Graphics.COLOR_WHITE);
        serif(dc, 98, bottom, 28, dayName() + " " + dayNumber(), MUTED, true);
    }

    function drawAlwaysOn(dc as Dc) as Void {
        drawWords(dc, Words.now(), AOD_COLOR, AOD_COLOR);
    }

    // Returns where the date goes.
    function drawWords(dc as Dc, words as Array<String>, first as Number, rest as Number) as Number {
        var size = 74;
        while (size > 50 && !fits(dc, words, size, 300)) {
            size -= 6;
        }
        var step = size + 2;
        var y = 210 - (words.size() - 1) * step / 2;
        for (var i = 0; i < words.size(); i++) {
            serif(dc, 96, y, size, words[i], i == 0 ? first : rest, true);
            y += step;
        }
        return y - 8;
    }
}
