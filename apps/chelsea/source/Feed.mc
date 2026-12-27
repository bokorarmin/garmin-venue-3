import Toybox.Application;
import Toybox.Communications;
import Toybox.Lang;
import Toybox.Time;
import Toybox.Time.Gregorian;
import Toybox.WatchUi;

// Downloads games and the league table through the phone, and keeps the last
// good copy so the app opens instantly and works offline.
// Both come from the data behind premierleague.com, which covers cups too.
// Replies must stay small: the watch rejects a 23 KB one with error -402,
// so games are fetched in pages of about 8 KB.
class Feed {
    // Change these keys whenever the shape of a saved row changes, so an updated
    // app ignores data saved by an older one.
    private const GAMES_KEY = "games2";
    private const TABLE_KEY = "table1";
    private const PAGE_SIZE = 15;
    private const MAX_PAGES = 8;
    private const TEAM_ID = "8";
    private const API = "https://sdp-prem-prod.premier-league-prod.pulselive.com/api";

    var matches as Array<Match> = [] as Array<Match>;
    // Rows of [name, played, goal difference, points], in league order.
    var table as Array<Array> = [] as Array<Array>;
    var loading as Boolean = false;
    var error as Number?;

    private var _rows as Array<Array> = [] as Array<Array>;
    private var _pages as Number = 0;

    function initialize() {
        var games = Application.Storage.getValue(GAMES_KEY);
        if (games instanceof Array) {
            setMatches(games as Array<Array>);
        }
        var rows = Application.Storage.getValue(TABLE_KEY);
        if (rows instanceof Array) {
            table = rows as Array<Array>;
        }
    }

    function refresh() as Void {
        if (loading) {
            return;
        }
        loading = true;
        error = null;
        _rows = [] as Array<Array>;
        _pages = 0;
        requestGames(null);
        WatchUi.requestUpdate();
    }

    // Seconds since 1970 of the last complete refresh.
    function updated() as Number? {
        return Application.Storage.getValue("updated") as Number?;
    }

    function upcoming() as Array<Match> {
        var result = [] as Array<Match>;
        for (var i = 0; i < matches.size(); i++) {
            if (!matches[i].isOver()) {
                result.add(matches[i]);
            }
        }
        return result;
    }

    // The latest games, newest first.
    function results(count as Number) as Array<Match> {
        var result = [] as Array<Match>;
        for (var i = matches.size() - 1; i >= 0 && result.size() < count; i--) {
            if (matches[i].isOver() && matches[i].hasScore()) {
                result.add(matches[i]);
            }
        }
        return result;
    }

    // ---- games ----

    private function requestGames(cursor as String?) as Void {
        var parameters = {"season" => season(), "team" => TEAM_ID, "_limit" => PAGE_SIZE};
        if (cursor != null) {
            parameters["_next"] = cursor;
        }
        get(API + "/v2/matches", parameters, method(:onGames));
    }

    function onGames(code as Number, data as Dictionary or String or Null) as Void {
        if (code != 200 || !(data instanceof Dictionary)) {
            finish(code == 200 ? Communications.INVALID_HTTP_BODY_IN_NETWORK_RESPONSE : code);
            return;
        }
        var games = data["data"] as Array<Dictionary>;
        for (var i = 0; i < games.size(); i++) {
            _rows.add(row(games[i]));
        }
        _pages++;
        var cursor = (data["pagination"] as Dictionary)["_next"] as String?;
        if (cursor != null && _pages < MAX_PAGES) {
            requestGames(cursor);
            return;
        }
        setMatches(_rows);
        Application.Storage.setValue(GAMES_KEY, _rows as Application.Storage.ValueType);
        WatchUi.requestUpdate();
        get(API + "/v5/competitions/8/seasons/" + season() + "/standings", null, method(:onTable));
    }

    private function row(game as Dictionary) as Array {
        var homeTeam = game["homeTeam"] as Dictionary;
        var awayTeam = game["awayTeam"] as Dictionary;
        var home = TEAM_ID.equals(homeTeam["id"] as String?);
        var us = home ? homeTeam : awayTeam;
        var them = home ? awayTeam : homeTeam;
        var scored = us["score"];
        var conceded = them["score"];
        var kickoff = Match.parseTime(game["kickoff"] as String);
        if ("BST".equals(game["kickoffTimezone"] as String?)) {
            kickoff -= 3600; // times are UK local
        }
        return [
            kickoff,
            shortName(them["shortName"] as String),
            home,
            scored == null || conceded == null ? -1 : scored,
            scored == null || conceded == null ? -1 : conceded,
            shortName(game["competition"] as String),
            "FullTime".equals(game["period"] as String?)
        ];
    }

    // Keeps games in kickoff order, since rescheduled ones arrive out of order.
    private function setMatches(rows as Array<Array>) as Void {
        var sorted = [] as Array<Match>;
        for (var i = 0; i < rows.size(); i++) {
            var match = new Match(rows[i]);
            sorted.add(match);
            var j = i;
            while (j > 0 && sorted[j - 1].kickoff > match.kickoff) {
                sorted[j] = sorted[j - 1];
                j--;
            }
            sorted[j] = match;
        }
        matches = sorted;
    }

    // ---- table ----

    function onTable(code as Number, data as Dictionary or String or Null) as Void {
        if (code != 200 || !(data instanceof Dictionary)) {
            finish(code == 200 ? Communications.INVALID_HTTP_BODY_IN_NETWORK_RESPONSE : code);
            return;
        }
        var group = (data["tables"] as Array<Dictionary>)[0];
        var entries = group["entries"] as Array<Dictionary>;
        var rows = [] as Array<Array>;
        for (var i = 0; i < entries.size(); i++) {
            var name = (entries[i]["team"] as Dictionary)["shortName"] as String;
            var total = entries[i]["overall"] as Dictionary;
            var difference = (total["goalsFor"] as Number) - (total["goalsAgainst"] as Number);
            rows.add([shortName(name), (total["played"] as Number).toString(), (difference > 0 ? "+" : "") + difference, (total["points"] as Number).toString()]);
        }
        table = rows;
        Application.Storage.setValue(TABLE_KEY, rows as Application.Storage.ValueType);
        Application.Storage.setValue("updated", Time.now().value());
        finish(null);
    }

    // ---- shared ----

    // Seasons are named after the year they start in; new ones appear in July.
    private function season() as Number {
        var now = Gregorian.info(Time.now(), Time.FORMAT_SHORT);
        return (now.month as Number) >= 7 ? now.year : now.year - 1;
    }

    private function shortName(name as String) as String {
        var names = {
            "Aston Villa" => "Villa",
            "Crystal Palace" => "Palace",
            "Nott'm Forest" => "Forest",
            "English FA Cup" => "FA Cup",
            "English League Cup" => "League Cup"
        };
        var short = names[name];
        return short == null ? name : short as String;
    }

    private function get(url as String, parameters as Dictionary?, callback as Method) as Void {
        Communications.makeWebRequest(url, parameters as Dictionary<Object, Object>?, {
            :method => Communications.HTTP_REQUEST_METHOD_GET,
            :responseType => Communications.HTTP_RESPONSE_CONTENT_TYPE_JSON
        }, callback as Method(code as Number, data as Dictionary or String or Null) as Void);
    }

    private function finish(code as Number?) as Void {
        loading = false;
        error = code;
        WatchUi.requestUpdate();
    }
}
