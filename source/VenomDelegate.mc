import Toybox.Lang;
import Toybox.WatchUi;

class VenomDelegate extends WatchUi.BehaviorDelegate {

    function initialize() {
        BehaviorDelegate.initialize();
    }

    function onMenu() as Boolean {
        return getApp().openSettingsMenu();
    }

    function onNextPage() as Boolean {
        var app = getApp();
        if (app.isSettingsOpen()) {
            // Native settings menu handles its own key navigation.
            return true;
        }
        if ((app.getActivePage() == 1) && app.isBatteryEditing()) {
            app.adjustBatteryPercent(-10);
        } else if ((app.getActivePage() == 2) && app.isOdometerEditing()) {
            app.adjustOdometer(-1);
        } else {
            app.nextPage();
        }
        return true;
    }

    function onPreviousPage() as Boolean {
        var app = getApp();
        if (app.isSettingsOpen()) {
            // Native settings menu handles its own key navigation.
            return true;
        }
        if ((app.getActivePage() == 1) && app.isBatteryEditing()) {
            app.adjustBatteryPercent(10);
        } else if ((app.getActivePage() == 2) && app.isOdometerEditing()) {
            app.adjustOdometer(1);
        } else {
            app.previousPage();
        }
        return true;
    }

    function onSelect() as Boolean {
        var app = getApp();
        if (app.getActivePage() == 0) {
            return app.openSettingsMenu();
        } else if (app.getActivePage() == 1) {
            return app.toggleBatteryEditing();
        } else if (app.getActivePage() == 2) {
            return app.toggleOdometerEditing();
        }
        return true;
    }

    function onBack() as Boolean {
        var app = getApp();
        if (app.isSettingsOpen()) {
            return true;
        }
        if ((app.getActivePage() == 1) && app.isBatteryEditing()) {
            return app.toggleBatteryEditing();
        }
        if ((app.getActivePage() == 2) && app.isOdometerEditing()) {
            return app.toggleOdometerEditing();
        }
        return false;
    }

    function onKey(evt as KeyEvent) as Boolean {
        return false;
    }

}
