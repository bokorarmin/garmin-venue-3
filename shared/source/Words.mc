import Toybox.Lang;
import Toybox.System;

// The time in words: the hour first, then the minutes.
module Words {
    const SMALL = [
        "twelve", "one", "two", "three", "four", "five", "six", "seven", "eight", "nine", "ten",
        "eleven", "twelve", "thirteen", "fourteen", "fifteen", "sixteen", "seventeen", "eighteen", "nineteen"
    ] as Array<String>;
    const TENS = ["", "", "twenty", "thirty", "forty", "fifty"] as Array<String>;

    function now() as Array<String> {
        var clock = System.getClockTime();
        return at(clock.hour, clock.min);
    }

    function at(hour as Number, minute as Number) as Array<String> {
        var words = [SMALL[hour % 12]] as Array<String>;
        if (minute == 0) {
            words.add("o'clock");
        } else if (minute < 10) {
            words.add("oh " + SMALL[minute]);
        } else if (minute < 20) {
            words.add(SMALL[minute]);
        } else {
            words.add(TENS[minute / 10]);
            if (minute % 10 > 0) {
                words.add(SMALL[minute % 10]);
            }
        }
        return words;
    }
}
