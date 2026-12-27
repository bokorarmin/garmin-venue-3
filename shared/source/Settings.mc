import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;

class SettingsMenu extends WatchUi.Menu2 {
    function initialize() {
        Menu2.initialize({:title => Rez.Strings.SettingsTitle});
        addItem(new WatchUi.MenuItem(Rez.Strings.ThemeTitle, Theme.NAMES[Theme.index()], :theme, null));
    }
}

class SettingsDelegate extends WatchUi.Menu2InputDelegate {
    function initialize() {
        Menu2InputDelegate.initialize();
    }

    function onSelect(item as MenuItem) as Void {
        var next = (Theme.index() + 1) % Theme.NAMES.size();
        Application.Properties.setValue("Theme", next);
        item.setSubLabel(Theme.NAMES[next]);
    }
}
