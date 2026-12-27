import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;

class ChelseaApp extends Application.AppBase {
    function initialize() {
        AppBase.initialize();
    }

    function getInitialView() as [Views] or [Views, InputDelegates] {
        var feed = new Feed();
        var view = new ChelseaView(feed);
        feed.refresh();
        return [view, new ChelseaDelegate(view, feed)];
    }
}

// Swipe up and down to change page, tap to refresh.
class ChelseaDelegate extends WatchUi.BehaviorDelegate {
    private var _view as ChelseaView;
    private var _feed as Feed;

    function initialize(view as ChelseaView, feed as Feed) {
        BehaviorDelegate.initialize();
        _view = view;
        _feed = feed;
    }

    function onNextPage() as Boolean {
        _view.turn(1);
        return true;
    }

    function onPreviousPage() as Boolean {
        _view.turn(-1);
        return true;
    }

    function onSelect() as Boolean {
        _feed.refresh();
        return true;
    }
}
