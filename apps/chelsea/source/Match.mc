import Toybox.Lang;
import Toybox.Time;
import Toybox.Time.Gregorian;

// One Chelsea game. Stored as [kickoff, opponent,
// home, scored, conceded, competition, finished].
class Match {
    // A saved game that was in progress counts as over after this long.
    private const PLAYING = 3 * 3600;

    var kickoff as Number;
    var opponent as String;
    var home as Boolean;
    var scored as Number; // -1 until there is a score
    var conceded as Number;
    var competition as String;
    private var _finished as Boolean;

    function initialize(row as Array) {
        kickoff = row[0] as Number;
        opponent = row[1] as String;
        home = row[2] as Boolean;
        scored = row[3] as Number;
        conceded = row[4] as Number;
        competition = row[5] as String;
        _finished = row[6] as Boolean;
    }

    function hasScore() as Boolean {
        return scored >= 0;
    }

    function isOver() as Boolean {
        return _finished || Time.now().value() > kickoff + PLAYING;
    }

    function hasStarted() as Boolean {
        return Time.now().value() >= kickoff;
    }

    // Home side first, as scores are normally written.
    function score() as String {
        return home ? scored + "-" + conceded : conceded + "-" + scored;
    }

    function title() as String {
        return opponent + (home ? " (H)" : " (A)");
    }

    // Turns "2026-12-21 20:00:00" into seconds since 1970, as if it were UTC.
    static function parseTime(text as String) as Number {
        return Gregorian.moment({
            :year => part(text, 0, 4),
            :month => part(text, 5, 7),
            :day => part(text, 8, 10),
            :hour => part(text, 11, 13),
            :minute => part(text, 14, 16),
            :second => 0
        }).value();
    }

    private static function part(text as String, from as Number, to as Number) as Number {
        var piece = text.substring(from, to);
        var number = piece == null ? null : piece.toNumber();
        return number == null ? 0 : number;
    }
}
