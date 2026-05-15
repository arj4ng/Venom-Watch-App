import Toybox.WatchUi;

class VenomSettingPickerDelegate extends WatchUi.Menu2InputDelegate {
    private var _settingId;
    private var _parentMenu;

    function initialize(settingId, parentMenu as WatchUi.Menu2) {
        Menu2InputDelegate.initialize();
        _settingId = settingId;
        _parentMenu = parentMenu;
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        if (item == null) {
            return;
        }
        WatchUi.popView(WatchUi.SLIDE_IMMEDIATE);
        getApp().onSettingPickerAccepted(_settingId, item.getId(), _parentMenu);
    }

    function onBack() as Void {
        WatchUi.popView(WatchUi.SLIDE_IMMEDIATE);
    }
}
