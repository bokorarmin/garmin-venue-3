import Toybox.Graphics;
import Toybox.Lang;

// The time and day as a short sentence: "it's ten thirty eight on sunday".
class FaceView extends BaseFace {
    function initialize() {
        BaseFace.initialize(56, 28);
    }

    function drawActive(dc as Dc, accent as Number) as Void {
        drawSentence(dc, Words.now(), dayName(), MUTED, accent, Graphics.COLOR_WHITE);
    }

    function drawAlwaysOn(dc as Dc) as Void {
        drawSentence(dc, Words.now(), dayName(), AOD_COLOR, AOD_COLOR, AOD_COLOR);
    }

    function drawSentence(dc as Dc, words as Array<String>, day as String, intro as Number, time as Number, end as Number) as Void {
        var size = 56;
        var lines = layout(dc, words, day, size);
        while (size > 44 && (lines.size() > 4 || !fits(dc, lines, size, 310))) {
            size -= 4;
            lines = layout(dc, words, day, size);
        }
        var step = size + 8;
        var y = 227 - (lines.size() - 1) * step / 2;
        for (var i = 0; i < lines.size(); i++) {
            serif(dc, 76, y, size, lines[i], i == 0 ? intro : i == lines.size() - 1 ? end : time, true);
            y += step;
        }
    }

    // Puts as many words of the time on each line as fit.
    function layout(dc as Dc, words as Array<String>, day as String, size as Number) as Array<String> {
        var lines = ["it's"] as Array<String>;
        var line = words[0];
        for (var i = 1; i < words.size(); i++) {
            var longer = line + " " + words[i];
            if (fits(dc, [longer] as Array<String>, size, 310)) {
                line = longer;
            } else {
                lines.add(line);
                line = words[i];
            }
        }
        lines.add(line);
        lines.add("on " + day);
        return lines;
    }
}
