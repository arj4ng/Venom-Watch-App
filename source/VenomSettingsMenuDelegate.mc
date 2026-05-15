import Toybox.WatchUi;

class VenomSettingsMenuDelegate extends WatchUi.Menu2InputDelegate {
    private var _menu;

    function initialize(menu as WatchUi.Menu2) {
        Menu2InputDelegate.initialize();
        _menu = menu;
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        if (item == null) {
            return;
        }
        var id = item.getId();
        if (id == :settings_done) {
            closeMenu();
            return;
        }

        getApp().onSettingsMenuSelect(_menu, item);
    }

    function onBack() as Void {
        closeMenu();
    }

    function onDone() as Void {
        closeMenu();
    }

    private function closeMenu() as Void {
        getApp().onSettingsMenuClosed();
        WatchUi.popView(WatchUi.SLIDE_IMMEDIATE);
    }
}
