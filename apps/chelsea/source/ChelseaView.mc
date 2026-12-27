import Toybox.Communications;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;
import Toybox.System;
import Toybox.Time;
import Toybox.Time.Gregorian;
import Toybox.WatchUi;

// Pages, top to bottom: next games, last results, league table in three parts.
// Coordinates are for the Venu 3's 454 px screen; px() scales them.
class ChelseaView extends WatchUi.View {
    private const PAGES = 5;
    private const TABLE_ROWS = 7;
    private const BLUE = 0x4C8DFF;
    private const CLUB_BLUE = 0x034694;
    private const MUTED = 0x9AA5B1;
    private const LINE = 0x2A313A;
    private const LEFT = Graphics.TEXT_JUSTIFY_LEFT;
    private const CENTER = Graphics.TEXT_JUSTIFY_CENTER;
    private const RIGHT = Graphics.TEXT_JUSTIFY_RIGHT;

    private var _feed as Feed;
    private var _page as Number = 0;
    private var _s as Float = 1.0;
    private var _fonts as Dictionary<Number, FontType> = {} as Dictionary<Number, FontType>;

    function initialize(feed as Feed) {
        View.initialize();
        _feed = feed;
    }

    function onLayout(dc as Dc) as Void {
        _s = dc.getWidth() / 454.0;
    }

    function turn(step as Number) as Void {
        var page = _page + step;
        if (page >= 0 && page < PAGES) {
            _page = page;
            WatchUi.requestUpdate();
        }
    }

    function onUpdate(dc as Dc) as Void {
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();
        dc.setAntiAlias(true);

        if (_page == 0) {
            drawNext(dc);
        } else if (_page == 1) {
            drawResults(dc);
        } else {
            drawTable(dc, (_page - 2) * TABLE_ROWS);
        }
        text(dc, 227, 406, 20, _feed.error == null ? MUTED : 0xFFB020, CENTER, status());
        for (var i = 0; i < PAGES; i++) {
            dc.setColor(i == _page ? Graphics.COLOR_WHITE : 0x4A535E, Graphics.COLOR_TRANSPARENT);
            dc.fillCircle(px(441), px(199 + i * 14), px(i == _page ? 4 : 3));
        }
    }

    // ---- pages ----

    private function drawNext(dc as Dc) as Void {
        var games = _feed.upcoming();
        var live = games.size() > 0 && games[0].hasStarted();
        text(dc, 227, 60, 24, BLUE, CENTER, live ? "PLAYING NOW" : "NEXT MATCH");
        if (games.size() == 0) {
            text(dc, 227, 227, 28, MUTED, CENTER, _feed.loading ? "Loading games" : "No games to show");
            return;
        }

        var next = games[0];
        text(dc, 227, 112, 46, Graphics.COLOR_WHITE, CENTER, next.title());
        text(dc, 227, 163, 34, Graphics.COLOR_WHITE, CENTER,
            live && next.hasScore() ? next.score() : day(next.kickoff, true) + "  " + clock(next.kickoff));
        text(dc, 227, 202, 25, MUTED, CENTER, next.competition + (live ? "" : ", " + countdown(next)));

        dc.setColor(LINE, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(px(2));
        dc.drawLine(px(80), px(232), px(374), px(232));
        for (var i = 1; i < games.size() && i < 4; i++) {
            var y = 262 + (i - 1) * 44;
            text(dc, 62, y, 25, MUTED, LEFT, day(games[i].kickoff, false) + " " + clock(games[i].kickoff));
            text(dc, 394, y, 25, Graphics.COLOR_WHITE, RIGHT, games[i].title());
        }
    }

    private function drawResults(dc as Dc) as Void {
        text(dc, 227, 54, 24, BLUE, CENTER, "LAST 5");
        var games = _feed.results(5);
        if (games.size() == 0) {
            text(dc, 227, 227, 28, MUTED, CENTER, _feed.loading ? "Loading results" : "No results to show");
        }
        for (var i = 0; i < games.size(); i++) {
            var game = games[i];
            var y = 108 + i * 58;
            var margin = game.scored - game.conceded;
            var letter = margin > 0 ? "W" : margin < 0 ? "L" : "D";
            var color = margin > 0 ? 0x1E9E4A : margin < 0 ? 0xD0342C : 0x59636F;
            dc.setColor(color, Graphics.COLOR_TRANSPARENT);
            dc.fillCircle(px(78), px(y), px(18));
            text(dc, 78, y, 22, Graphics.COLOR_WHITE, CENTER, letter);
            text(dc, 110, y - 12, 29, Graphics.COLOR_WHITE, LEFT, game.title());
            text(dc, 110, y + 15, 20, MUTED, LEFT, day(game.kickoff, true) + "  "
                + ("Premier League".equals(game.competition) ? clock(game.kickoff) : game.competition));
            text(dc, 392, y, 38, Graphics.COLOR_WHITE, RIGHT, game.score());
        }
    }

    private function drawTable(dc as Dc, first as Number) as Void {
        text(dc, 227, 46, 24, BLUE, CENTER, "PREMIER LEAGUE");
        var table = _feed.table;
        if (table.size() == 0) {
            text(dc, 227, 227, 28, MUTED, CENTER, _feed.loading ? "Loading table" : "No table to show");
            return;
        }
        text(dc, 284, 86, 19, MUTED, RIGHT, "P");
        text(dc, 338, 86, 19, MUTED, RIGHT, "GD");
        text(dc, 384, 86, 19, MUTED, RIGHT, "PTS");
        for (var i = first; i < first + TABLE_ROWS && i < table.size(); i++) {
            var y = 114 + (i - first) * 40;
            var row = table[i];
            if ("Chelsea".equals(row[0] as String)) {
                dc.setColor(CLUB_BLUE, Graphics.COLOR_TRANSPARENT);
                dc.fillRoundedRectangle(px(48), px(y - 19), px(356), px(38), px(10));
            }
            text(dc, 86, y, 26, MUTED, RIGHT, (i + 1).toString());
            text(dc, 100, y, 27, Graphics.COLOR_WHITE, LEFT, row[0] as String);
            text(dc, 284, y, 25, MUTED, RIGHT, row[1] as String);
            text(dc, 338, y, 25, MUTED, RIGHT, row[2] as String);
            text(dc, 392, y, 27, Graphics.COLOR_WHITE, RIGHT, row[3] as String);
        }
    }

    // ---- wording ----

    private function status() as String {
        if (_feed.loading) {
            return "Updating...";
        }
        var error = _feed.error;
        if (error != null) {
            var offline = error == Communications.BLE_CONNECTION_UNAVAILABLE || error == Communications.BLE_HOST_TIMEOUT;
            return offline ? "Phone not connected" : "Update failed (" + error + ")";
        }
        var updated = _feed.updated();
        return updated == null ? "Tap to update" : "Updated " + day(updated, false) + " " + clock(updated);
    }

    private function countdown(game as Match) as String {
        var minutes = (game.kickoff - Time.now().value()) / 60;
        if (minutes < 60) {
            return "in " + (minutes + 1) + " min";
        }
        if (minutes < 48 * 60) {
            return "in " + minutes / 60 + " h";
        }
        return "in " + minutes / (24 * 60) + " days";
    }

    // Dates and times are in the watch's own time zone.
    private function day(time as Number, weekday as Boolean) as String {
        var date = Gregorian.info(new Time.Moment(time), Time.FORMAT_MEDIUM);
        return (weekday ? date.day_of_week + " " : "") + date.day + " " + date.month;
    }

    private function clock(time as Number) as String {
        var date = Gregorian.info(new Time.Moment(time), Time.FORMAT_SHORT);
        var minutes = date.min.format("%02d");
        if (System.getDeviceSettings().is24Hour) {
            return date.hour.format("%02d") + ":" + minutes;
        }
        return (date.hour % 12 == 0 ? 12 : date.hour % 12) + ":" + minutes + (date.hour < 12 ? "a" : "p");
    }

    // ---- drawing helpers ----

    private function text(dc as Dc, x as Number, y as Number, size as Number, color as Number, justify as Graphics.TextJustification, words as String) as Void {
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.drawText(px(x), px(y), font(size), words, justify | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    private function font(size as Number) as FontType {
        var known = _fonts[size];
        if (known != null) {
            return known;
        }
        var made = Graphics.getVectorFont({:face => ["RobotoRegular", "RobotoCondensedRegular"], :size => px(size)});
        var result = made == null ? Graphics.FONT_XTINY : made;
        _fonts[size] = result;
        return result;
    }

    private function px(size as Number) as Number {
        return Math.round(size * _s).toNumber();
    }
}
