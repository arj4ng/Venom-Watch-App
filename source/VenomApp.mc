import Toybox.Application;
import Toybox.Attention;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;
import Toybox.Position;
import Toybox.System;
import Toybox.Time;
import Toybox.Timer;
import Toybox.WatchUi;

class VenomApp extends Application.AppBase {
    private const PAGE_SPEED = 0;
    private const PAGE_BATTERY = 1;
    private const PAGE_ODOMETER = 2;
    private const PAGE_RANGE = 3;
    private const PAGE_COUNT = 4;
    private const ODOMETER_STEP_KM = 100;
    private const ODOMETER_MAX_KM = 22500;
    private const DEFAULT_ODOMETER_CAP_KM = 22500;
    private const ODOMETER_CAP_STEP_KM = 500;
    private const ODOMETER_CAP_MIN_KM = 500;
    private const ODOMETER_CAP_MAX_KM = 100000;
    private const DEFAULT_DIAL_MAX_KMH = 60.0;
    private const MPS_TO_KMH = 3.6;
    private const MIN_VALID_SPEED_KMH = 0.5;
    private const SPEED_SMOOTHING_ALPHA = 0.25;
    private const DEFAULT_OVER_SPEED_KMH = 26.0;
    private const DEFAULT_OVER_SPEED_REARM_KMH = 25.0;
    private const DEFAULT_OVER_SPEED_COOLDOWN_SEC = 5;
    private const DEFAULT_OVER_SPEED_REPEAT_SEC = 10;
    private const DEBUG_SIM_LOOP_SEC = 36;
    private const DEBUG_SIM_TICK_MS = 250;
    private const GPS_STATE_ALERT_COOLDOWN_SEC = 4;
    private const GPS_STALE_FIX_TIMEOUT_SEC = 6;
    private const BATTERY_PERCENT_STORE_KEY = "battery_percent";
    private const BATTERY_SET_AT_STORE_KEY = "battery_set_at";
    private const ODOMETER_KM_STORE_KEY = "odometer_km";
    private const SETTINGS_DIAL_MAX_STORE_KEY = "settings_dial_max";
    private const SETTINGS_ODOMETER_CAP_STORE_KEY = "settings_odometer_cap";
    private const SETTINGS_SPEED_LIMIT_STORE_KEY = "settings_speed_limit";
    private const SETTINGS_ALERT_SOUND_STORE_KEY = "settings_alert_sound";
    private const SETTINGS_ALERT_VIBE_STORE_KEY = "settings_alert_vibe";
    private const SETTINGS_LIMIT_COOLDOWN_STORE_KEY = "settings_limit_cooldown";
    private const SETTINGS_REPEAT_ENABLED_STORE_KEY = "settings_repeat_enabled";
    private const SETTINGS_REPEAT_ALERT_STORE_KEY = "settings_repeat_alert";
    private const SETTINGS_DEMO_MODE_STORE_KEY = "settings_demo_mode";
    private const SETTINGS_ODO_START_YM_STORE_KEY = "settings_odo_start_ym";
    private const DEFAULT_ODO_START_YM = 202405;
    private const ODO_START_YEAR_MIN = 2020;
    private const ODO_START_YEAR_MAX = 2030;
    private const BATTERY_TOGGLE_DEBOUNCE_MS = 600;

    private var _view as VenomView;
    private var _rawSpeedKmh as Float;
    private var _displaySpeedKmh as Float;
    private var _maxSpeedKmh as Float;
    private var _hasGpsFix as Boolean;
    private var _hasEverGpsFix as Boolean;
    private var _isSpeedAvailable as Boolean;
    private var _isOverSpeedActive as Boolean;
    private var _lastOverSpeedAlertAt as Number;
    private var _overSpeedThresholdKmh as Float;
    private var _overSpeedRearmKmh as Float;
    private var _overSpeedCooldownSec as Number;
    private var _overSpeedRepeatSec as Number;
    private var _overSpeedRepeatEnabled as Boolean;
    private var _alertSoundEnabled as Boolean;
    private var _alertVibeEnabled as Boolean;
    private var _gpsUiState as Symbol;
    private var _lastGpsStateAlertAt as Number;
    private var _activePage as Number;
    private var _batteryPercent as Number;
    private var _batterySetAt as Number;
    private var _isBatteryEditing as Boolean;
    private var _odometerKm as Number;
    private var _isOdometerEditing as Boolean;
    private var _lastBatteryToggleMs as Number;
    private var _isSettingsOpen as Boolean;
    private var _settingsIndex as Number;
    private var _isSettingsEditing as Boolean;
    private var _dialMaxKmh as Float;
    private var _odometerCapKm as Number;
    private var _odometerStartYm as Number;
    private var _pendingOdoStartYear as Number;
    private var _debugModeEnabled as Boolean;
    private var _debugSimStartSec as Number;
    private var _debugLastTickMs as Number;
    private var _restartAfterSettingsClose as Boolean;
    private var _gpsEventsEnabled as Boolean;
    private var _debugTimer;
    private var _lastFreshGpsSec as Number;

    function initialize() {
        AppBase.initialize();
        _view = new VenomView();
        _rawSpeedKmh = 0.0f;
        _displaySpeedKmh = 0.0f;
        _maxSpeedKmh = 0.0f;
        _hasGpsFix = false;
        _hasEverGpsFix = false;
        _isSpeedAvailable = false;
        _isOverSpeedActive = false;
        _lastOverSpeedAlertAt = -1000;
        _overSpeedThresholdKmh = DEFAULT_OVER_SPEED_KMH;
        _overSpeedRearmKmh = DEFAULT_OVER_SPEED_REARM_KMH;
        _overSpeedCooldownSec = DEFAULT_OVER_SPEED_COOLDOWN_SEC;
        _overSpeedRepeatSec = DEFAULT_OVER_SPEED_REPEAT_SEC;
        _overSpeedRepeatEnabled = true;
        _alertSoundEnabled = true;
        _alertVibeEnabled = true;
        _gpsUiState = :none;
        _lastGpsStateAlertAt = 0;
        _activePage = PAGE_SPEED;
        _batteryPercent = loadBatteryPercent();
        _batterySetAt = loadBatterySetAt();
        _isBatteryEditing = false;
        _odometerKm = loadOdometerKm();
        _isOdometerEditing = false;
        _lastBatteryToggleMs = -10000;
        _isSettingsOpen = false;
        _settingsIndex = 0;
        _isSettingsEditing = false;
        _dialMaxKmh = DEFAULT_DIAL_MAX_KMH;
        _odometerCapKm = DEFAULT_ODOMETER_CAP_KM;
        _odometerStartYm = DEFAULT_ODO_START_YM;
        _pendingOdoStartYear = DEFAULT_ODO_START_YM / 100;
        _debugModeEnabled = false;
        _debugSimStartSec = 0;
        _debugLastTickMs = -1000;
        _restartAfterSettingsClose = false;
        _gpsEventsEnabled = false;
        _debugTimer = null;
        _lastFreshGpsSec = 0;
        loadUserSettings();
    }

    // onStart() is called on application start up
    function onStart(state as Dictionary?) as Void {
        refreshGpsEventMode();
        _view.showSplash();
        _view.setGpsSpeed(_displaySpeedKmh, _maxSpeedKmh, _hasGpsFix, true, _isSpeedAvailable);
        syncViewPageState();
        // Avoid startup GPS overlay/symbol allocation; first real state update comes from GPS callbacks.
        _gpsUiState = :searching;
        _view.showGpsOverlay("GPS SEARCHING", Graphics.COLOR_YELLOW);
    }

    // onStop() is called when your application is exiting
    function onStop(state as Dictionary?) as Void {
        setGpsEventMode(false);
    }

    // Return the initial view of your application here
    function getInitialView() as [Views] or [Views, InputDelegates] {
        return [ _view, new VenomDelegate() ];
    }

    // GPS location callback. Position.Info.speed is in m/s.
    function onPosition(info as Position.Info) as Void {
        // Freeze live runtime updates while settings is open.
        if (_isSettingsOpen) {
            return;
        }
        if (_debugModeEnabled) {
            // Demo mode is driven by debugTick(); ignore GPS callbacks to reduce load.
            return;
        }

        var nowSec = Time.now().value();
        var hasLocationFix = (info.position != null) && (info.accuracy != Position.QUALITY_NOT_AVAILABLE);
        var speedMps = info.speed;
        var hasFreshData = hasLocationFix && (speedMps != null);
        if (hasFreshData) {
            _lastFreshGpsSec = nowSec;
            _hasEverGpsFix = true;
        }
        var isFixStale = hasLocationFix && (_hasEverGpsFix) && ((nowSec - _lastFreshGpsSec) > GPS_STALE_FIX_TIMEOUT_SEC);
        var effectiveFix = hasLocationFix && !isFixStale;
        _hasGpsFix = effectiveFix;

        if (effectiveFix) {
            notifyGpsState(:connected);
        } else if (_hasEverGpsFix) {
            notifyGpsState(:lost);
        } else {
            notifyGpsState(:searching);
        }
        if (speedMps == null) {
            _isSpeedAvailable = false;
            _rawSpeedKmh = 0.0f;
            // Decay display speed smoothly to zero when signal is missing.
            _displaySpeedKmh = _displaySpeedKmh * 0.75f;
            if (_displaySpeedKmh < 0.1f) {
                _displaySpeedKmh = 0.0f;
            }
            _view.setGpsSpeed(_displaySpeedKmh, _maxSpeedKmh, _hasGpsFix, !_hasGpsFix && !_hasEverGpsFix, _isSpeedAvailable);
            return;
        }
        _isSpeedAvailable = true;
        _rawSpeedKmh = (speedMps.toFloat() * MPS_TO_KMH);
        if (_rawSpeedKmh < MIN_VALID_SPEED_KMH) {
            _rawSpeedKmh = 0.0f;
        }

        _displaySpeedKmh = (_displaySpeedKmh * (1.0f - SPEED_SMOOTHING_ALPHA)) + (_rawSpeedKmh * SPEED_SMOOTHING_ALPHA);
        if (_displaySpeedKmh < 0.0f) {
            _displaySpeedKmh = 0.0f;
        }

        updateOverSpeedAlert();

        if (_displaySpeedKmh > _maxSpeedKmh) {
            _maxSpeedKmh = _displaySpeedKmh;
        }

        _view.setGpsSpeed(_displaySpeedKmh, _maxSpeedKmh, _hasGpsFix, false, _isSpeedAvailable);
    }

    function getCurrentSpeedKmh() as Float {
        return _displaySpeedKmh;
    }

    function getRawSpeedKmh() as Float {
        return _rawSpeedKmh;
    }

    function getMaxSpeedKmh() as Float {
        return _maxSpeedKmh;
    }

    function getNormalizedSpeed() as Float {
        var n = _displaySpeedKmh / _dialMaxKmh;
        if (n < 0.0f) {
            return 0.0f;
        } else if (n > 1.0f) {
            return 1.0f;
        }
        return n;
    }

    function hasGpsFix() as Boolean {
        return _hasGpsFix;
    }

    function setOverSpeedThresholds(limitKmh as Float, rearmKmh as Float) as Void {
        _overSpeedThresholdKmh = limitKmh;
        _overSpeedRearmKmh = rearmKmh;
    }

    function setOverSpeedAlertTiming(cooldownSec as Number, repeatSec as Number) as Void {
        _overSpeedCooldownSec = cooldownSec;
        _overSpeedRepeatSec = repeatSec;
    }

    function setOverSpeedRepeatEnabled(enabled as Boolean) as Void {
        _overSpeedRepeatEnabled = enabled;
    }

    function setDebugModeEnabled(enabled as Boolean) as Void {
        _debugModeEnabled = enabled;
        if (_debugModeEnabled) {
            _debugSimStartSec = Time.now().value();
            _debugLastTickMs = -1000;
            _hasGpsFix = true;
            _hasEverGpsFix = true;
            _isSpeedAvailable = true;
            ensureDebugTimerRunning();
            runDebugSimulation();
        } else {
            stopDebugTimer();
            // Exit debug mode cleanly and return to live/default state immediately.
            _rawSpeedKmh = 0.0f;
            _displaySpeedKmh = 0.0f;
            _isSpeedAvailable = false;
            _isOverSpeedActive = false;
            _view.setGpsSpeed(_displaySpeedKmh, _maxSpeedKmh, _hasGpsFix, !_hasEverGpsFix, _isSpeedAvailable);
            _restartAfterSettingsClose = true;
        }
    }

    function debugTick() as Void {
        if (_debugModeEnabled) {
            var nowMs = currentTimeMs();
            if ((nowMs - _debugLastTickMs) < DEBUG_SIM_TICK_MS) {
                return;
            }
            _debugLastTickMs = nowMs;
            runDebugSimulation();
        }
    }

    function onDebugTimerTick() as Void {
        if (!_debugModeEnabled) {
            return;
        }
        runDebugSimulation();
    }

    function resetMaxSpeed() as Void {
        _maxSpeedKmh = _displaySpeedKmh;
        _view.setGpsSpeed(_displaySpeedKmh, _maxSpeedKmh, _hasGpsFix, !_hasEverGpsFix, _isSpeedAvailable);
    }

    function getActivePage() as Number {
        return _activePage;
    }

    function isBatteryEditing() as Boolean {
        return _isBatteryEditing;
    }

    function isOdometerEditing() as Boolean {
        return _isOdometerEditing;
    }

    function getOdometerKm() as Number {
        return _odometerKm;
    }

    function isSettingsOpen() as Boolean {
        return _isSettingsOpen;
    }

    function isSettingsEditing() as Boolean {
        return _isSettingsEditing;
    }

    function openSettingsMenu() as Boolean {
        return openSettingsMenuWithFocus(0);
    }

    private function openSettingsMenuWithFocus(focusIdx as Number) as Boolean {
        if (_activePage != PAGE_SPEED) {
            return false;
        }
        if (_isSettingsOpen) {
            return true;
        }

        _isSettingsOpen = true;
        _settingsIndex = focusIdx;
        _isSettingsEditing = false;
        refreshGpsEventMode();
        syncViewPageState();

        var menu = buildSettingsMenu();
        WatchUi.pushView(menu, new VenomSettingsMenuDelegate(menu), WatchUi.SLIDE_IMMEDIATE);
        return true;
    }

    function onSettingsMenuClosed() as Void {
        if (!_isSettingsOpen) {
            return;
        }
        _isSettingsOpen = false;
        _settingsIndex = 0;
        _isSettingsEditing = false;
        refreshGpsEventMode();
        syncViewPageState();
        if (_restartAfterSettingsClose) {
            _restartAfterSettingsClose = false;
            softRestartRuntime();
        }
    }

    function adjustSettingFromMenu(settingId, delta as Number) as Boolean {
        if (!_isSettingsOpen) {
            return false;
        }
        var idx = menuSettingIdToIndex(settingId);
        if (idx < 0) {
            return false;
        }
        if (isSettingDisabledBySpeedLimit(idx)) {
            return false;
        }
        _settingsIndex = idx;
        return applyActiveSetting(delta, true);
    }

    function onSettingsMenuSelect(menu as WatchUi.Menu2, item) as Void {
        if (!_isSettingsOpen || (item == null)) {
            return;
        }
        var itemId = item.getId();
        if ((itemId == :cat_gauge) || (itemId == :cat_battery) || (itemId == :cat_alert) || (itemId == :cat_app)) {
            openSettingsCategoryMenu(itemId);
            return;
        }
        if (itemId == :submenu_back) {
            WatchUi.popView(WatchUi.SLIDE_IMMEDIATE);
            return;
        }

        var settingId = item.getId();
        var idx = menuSettingIdToIndex(settingId);
        if (idx < 0) {
            return;
        }
        _settingsIndex = idx;

        if (isSettingDisabledBySpeedLimit(idx)) {
            refreshSettingsMenu(menu);
            return;
        }

        // Toggle items apply immediately via native switch state.
        if (isToggleSetting(idx)) {
            applyToggleSettingFromMenuItem(idx);
            saveUserSettings();
            syncViewPageState();
            refreshSettingsMenu(menu);
            return;
        }
        openSettingPicker(item.getId(), menu);
    }

    function onSettingPickerAccepted(settingId, value, menu as WatchUi.Menu2) as Void {
        if (settingId == :setting_odo_start_year) {
            _pendingOdoStartYear = value.toNumber();
            openStartDateMonthPicker(menu);
            return;
        }
        if (settingId == :setting_odo_start_month) {
            var month = value.toNumber();
            if (month < 1) { month = 1; }
            if (month > 12) { month = 12; }
            _odometerStartYm = sanitizeStartDateYm((_pendingOdoStartYear * 100) + month);
            saveUserSettings();
            syncViewPageState();
            refreshSettingsMenu(menu);
            return;
        }

        var idx = menuSettingIdToIndex(settingId);
        if (idx < 0) {
            return;
        }

        if (idx == 0) {
            _dialMaxKmh = value.toFloat();
            clampSpeedLimitToDialMax();
        } else if (idx == 1) {
            _odometerCapKm = value.toNumber();
            if (_odometerCapKm < ODOMETER_CAP_MIN_KM) { _odometerCapKm = ODOMETER_CAP_MIN_KM; }
            if (_odometerCapKm > ODOMETER_CAP_MAX_KM) { _odometerCapKm = ODOMETER_CAP_MAX_KM; }
        } else if (idx == 2) {
            _overSpeedThresholdKmh = value.toFloat();
            if ((_overSpeedThresholdKmh > 0.0f) && (_overSpeedThresholdKmh > _dialMaxKmh)) {
                _overSpeedThresholdKmh = _dialMaxKmh;
            }
            _overSpeedRearmKmh = (_overSpeedThresholdKmh > 1.0f) ? (_overSpeedThresholdKmh - 1.0f) : 0.0f;
        } else if (idx == 5) {
            _overSpeedCooldownSec = value.toNumber();
        } else if (idx == 7) {
            _overSpeedRepeatSec = value.toNumber();
        }

        saveUserSettings();
        syncViewPageState();
        if (idx == 2) {
            // Rebuild menu live so speed-limit dependent rows appear/disappear immediately.
            if (_overSpeedThresholdKmh <= 0.0f) {
                _settingsIndex = 2;
            } else if (_settingsIndex < 2) {
                _settingsIndex = 2;
            }
            reopenSettingsMenu(menu);
            return;
        }
        refreshSettingsMenu(menu);
    }

    function refreshSettingsMenu(menu as WatchUi.Menu2) as Void {
        if (menu == null) {
            return;
        }
        menu.setTitle("SETTINGS");
        updateSettingsMenuItem(menu, :setting_dial_max);
        updateSettingsMenuItem(menu, :setting_odo_cap);
        updateSettingsMenuItem(menu, :setting_speed_limit);
        updateSettingsMenuItem(menu, :setting_alert_sound);
        updateSettingsMenuItem(menu, :setting_alert_vibe);
        updateSettingsMenuItem(menu, :setting_limit_cooldown);
        updateSettingsMenuItem(menu, :setting_repeat_enabled);
        updateSettingsMenuItem(menu, :setting_repeat_alert);
        updateSettingsMenuItem(menu, :setting_odo_start_date);
        updateSettingsMenuItem(menu, :setting_demo_mode);
        var focusIdx = menu.findItemById(indexToSettingId(_settingsIndex));
        if (focusIdx >= 0) {
            menu.setFocus(focusIdx);
        }
    }

    function toggleSettings() as Boolean {
        if (_isSettingsOpen) {
            return closeSettings();
        }
        return openSettingsMenu();
    }

    function closeSettings() as Boolean {
        if (!_isSettingsOpen) {
            return false;
        }
        onSettingsMenuClosed();
        return true;
    }

    function toggleSettingsEditing() as Boolean {
        if (!_isSettingsOpen) {
            return false;
        }
        _isSettingsEditing = !_isSettingsEditing;
        syncViewPageState();
        return true;
    }

    function onSettingsSelect() as Boolean {
        if (!_isSettingsOpen) {
            return false;
        }
        if (isSettingDisabledBySpeedLimit(_settingsIndex)) {
            return true;
        }
        // Toggle-style settings should change immediately on select.
        if (!_isSettingsEditing && isToggleSetting(_settingsIndex)) {
            return applyActiveSetting(1, true);
        }
        return toggleSettingsEditing();
    }

    function navigateSettings(delta as Number) as Boolean {
        if (!_isSettingsOpen || _isSettingsEditing) {
            return false;
        }
        var count = 10;
        var next = _settingsIndex;
        for (var i = 0; i < count; i += 1) {
            next += delta;
            if (next < 0) {
                next = count - 1;
            } else if (next >= count) {
                next = 0;
            }
            if (!isSettingDisabledBySpeedLimit(next)) {
                _settingsIndex = next;
                syncViewPageState();
                return true;
            }
        }
        _settingsIndex = next;
        syncViewPageState();
        return true;
    }

    private function applyActiveSetting(delta as Number, force as Boolean) as Boolean {
        if (!_isSettingsOpen || (!_isSettingsEditing && !force)) {
            return false;
        }
        if (_settingsIndex == 0) {
            if (delta > 0) {
                cycleDialMaxForward();
            } else if (delta < 0) {
                cycleDialMaxBackward();
            }
        } else if (_settingsIndex == 1) {
            _odometerCapKm += (delta * ODOMETER_CAP_STEP_KM);
            if (_odometerCapKm < ODOMETER_CAP_MIN_KM) {
                _odometerCapKm = ODOMETER_CAP_MAX_KM;
            } else if (_odometerCapKm > ODOMETER_CAP_MAX_KM) {
                _odometerCapKm = ODOMETER_CAP_MIN_KM;
            }
        } else if (_settingsIndex == 2) {
            // Speed limit options: OFF, then 5..DialMax.
            if (delta < 0) {
                if (_overSpeedThresholdKmh <= 0.0f) {
                    _overSpeedThresholdKmh = _dialMaxKmh;
                } else if (_overSpeedThresholdKmh <= 5.0f) {
                    _overSpeedThresholdKmh = 0.0f;
                } else {
                    _overSpeedThresholdKmh -= 1.0f;
                }
            } else if (delta > 0) {
                if (_overSpeedThresholdKmh <= 0.0f) {
                    _overSpeedThresholdKmh = 5.0f;
                } else if (_overSpeedThresholdKmh >= _dialMaxKmh) {
                    _overSpeedThresholdKmh = 0.0f;
                } else {
                    _overSpeedThresholdKmh += 1.0f;
                }
            }
            if (_overSpeedThresholdKmh > _dialMaxKmh) {
                _overSpeedThresholdKmh = _dialMaxKmh;
            }
            _overSpeedRearmKmh = (_overSpeedThresholdKmh > 1.0f) ? (_overSpeedThresholdKmh - 1.0f) : 0.0f;
        } else if (_settingsIndex == 3) {
            if ((_overSpeedThresholdKmh > 0.0f) && (delta != 0)) {
                _alertSoundEnabled = !_alertSoundEnabled;
                if (_alertSoundEnabled && shouldPlayAlertTone() && (Attention has :playTone) && (Attention has :TONE_KEY)) {
                    Attention.playTone(Attention.TONE_KEY);
                }
            }
        } else if (_settingsIndex == 4) {
            if ((_overSpeedThresholdKmh > 0.0f) && (delta != 0)) {
                _alertVibeEnabled = !_alertVibeEnabled;
                if (_alertVibeEnabled && (Attention has :vibrate)) {
                    Attention.vibrate([ new Attention.VibeProfile(50, 120) ]);
                }
            }
        } else if (_settingsIndex == 5) {
            _overSpeedCooldownSec += delta;
            if (_overSpeedCooldownSec < 1) { _overSpeedCooldownSec = 30; }
            if (_overSpeedCooldownSec > 30) { _overSpeedCooldownSec = 1; }
        } else if (_settingsIndex == 6) {
            if (delta != 0) {
                _overSpeedRepeatEnabled = !_overSpeedRepeatEnabled;
            }
        } else if (_settingsIndex == 7) {
            _overSpeedRepeatSec += delta;
            if (_overSpeedRepeatSec < 2) { _overSpeedRepeatSec = 60; }
            if (_overSpeedRepeatSec > 60) { _overSpeedRepeatSec = 2; }
        } else if (_settingsIndex == 9) {
            if (delta != 0) {
                setDebugModeEnabled(!_debugModeEnabled);
            }
        }
        saveUserSettings();
        syncViewPageState();
        return true;
    }

    function adjustActiveSetting(delta as Number) as Boolean {
        return applyActiveSetting(delta, false);
    }

    private function isToggleSetting(idx as Number) as Boolean {
        return (idx == 3) || (idx == 4) || (idx == 6) || (idx == 9);
    }

    private function isSettingDisabledBySpeedLimit(idx as Number) as Boolean {
        if (_overSpeedThresholdKmh > 0.0f) {
            return false;
        }
        return (idx >= 3) && (idx <= 7);
    }

    private function buildSettingsMenu() as WatchUi.Menu2 {
        var menu = new WatchUi.Menu2({:title=>"SETTINGS"});
        menu.addItem(new WatchUi.MenuItem("Gauge", null, :cat_gauge, null));
        menu.addItem(new WatchUi.MenuItem("Battery", null, :cat_battery, null));
        menu.addItem(new WatchUi.MenuItem("Alert", null, :cat_alert, null));
        menu.addItem(new WatchUi.MenuItem("App", null, :cat_app, null));
        menu.addItem(new WatchUi.MenuItem("Done", null, :settings_done, null));
        return menu;
    }

    private function openSettingsCategoryMenu(categoryId) as Void {
        var subMenu = buildSettingsCategoryMenu(categoryId);
        refreshSettingsMenu(subMenu);
        WatchUi.pushView(subMenu, new VenomSettingsSubMenuDelegate(subMenu), WatchUi.SLIDE_IMMEDIATE);
    }

    private function buildSettingsCategoryMenu(categoryId) as WatchUi.Menu2 {
        var menu;
        if (categoryId == :cat_gauge) {
            menu = new WatchUi.Menu2({:title=>"GAUGE"});
            menu.addItem(new WatchUi.MenuItem("Dial Max", getMenuSettingValue(0), :setting_dial_max, null));
            menu.addItem(new WatchUi.MenuItem("Odo Cap", getMenuSettingValue(1), :setting_odo_cap, null));
        } else if (categoryId == :cat_battery) {
            menu = new WatchUi.Menu2({:title=>"BATTERY"});
            menu.addItem(new WatchUi.MenuItem("Start Date", getMenuSettingValue(8), :setting_odo_start_date, null));
        } else if (categoryId == :cat_alert) {
            menu = new WatchUi.Menu2({:title=>"ALERT"});
            menu.addItem(new WatchUi.MenuItem("Speed Limit", getMenuSettingValue(2), :setting_speed_limit, null));
            if (_overSpeedThresholdKmh > 0.0f) {
                menu.addItem(new WatchUi.ToggleMenuItem("Alert Sound", {:enabled=>"On", :disabled=>"Off"}, :setting_alert_sound, _alertSoundEnabled, null));
                menu.addItem(new WatchUi.ToggleMenuItem("Alert Vibe", {:enabled=>"On", :disabled=>"Off"}, :setting_alert_vibe, _alertVibeEnabled, null));
                menu.addItem(new WatchUi.MenuItem("Limit Cooldown", getMenuSettingValue(5), :setting_limit_cooldown, null));
                menu.addItem(new WatchUi.ToggleMenuItem("Repeat", {:enabled=>"On", :disabled=>"Off"}, :setting_repeat_enabled, _overSpeedRepeatEnabled, null));
                menu.addItem(new WatchUi.MenuItem("Repeat Alert", getMenuSettingValue(7), :setting_repeat_alert, null));
            }
        } else {
            menu = new WatchUi.Menu2({:title=>"APP"});
            menu.addItem(new WatchUi.ToggleMenuItem("Demo Mode", {:enabled=>"On", :disabled=>"Off"}, :setting_demo_mode, _debugModeEnabled, null));
        }
        menu.addItem(new WatchUi.MenuItem("Back", null, :submenu_back, null));
        return menu;
    }

    private function reopenSettingsMenu(menu as WatchUi.Menu2) as Void {
        if (menu != null) {
            WatchUi.popView(WatchUi.SLIDE_IMMEDIATE);
        }
        _isSettingsOpen = false;
        openSettingsMenuWithFocus(_settingsIndex);
    }

    private function menuSettingIdToIndex(settingId) as Number {
        if (settingId == :setting_dial_max) { return 0; }
        if (settingId == :setting_odo_cap) { return 1; }
        if (settingId == :setting_speed_limit) { return 2; }
        if (settingId == :setting_alert_sound) { return 3; }
        if (settingId == :setting_alert_vibe) { return 4; }
        if (settingId == :setting_limit_cooldown) { return 5; }
        if (settingId == :setting_repeat_enabled) { return 6; }
        if (settingId == :setting_repeat_alert) { return 7; }
        if (settingId == :setting_odo_start_date) { return 8; }
        if (settingId == :setting_demo_mode) { return 9; }
        return -1;
    }

    private function indexToSettingId(idx as Number) {
        if (idx == 0) { return :setting_dial_max; }
        if (idx == 1) { return :setting_odo_cap; }
        if (idx == 2) { return :setting_speed_limit; }
        if (idx == 3) { return :setting_alert_sound; }
        if (idx == 4) { return :setting_alert_vibe; }
        if (idx == 5) { return :setting_limit_cooldown; }
        if (idx == 6) { return :setting_repeat_enabled; }
        if (idx == 7) { return :setting_repeat_alert; }
        if (idx == 8) { return :setting_odo_start_date; }
        if (idx == 9) { return :setting_demo_mode; }
        return :setting_dial_max;
    }

    private function applyToggleSettingFromMenuItem(idx as Number) as Void {
        if (idx == 3) {
            _alertSoundEnabled = !_alertSoundEnabled;
            if (_alertSoundEnabled && shouldPlayAlertTone() && (Attention has :playTone) && (Attention has :TONE_KEY)) {
                Attention.playTone(Attention.TONE_KEY);
            }
        } else if (idx == 4) {
            _alertVibeEnabled = !_alertVibeEnabled;
            if (_alertVibeEnabled && (Attention has :vibrate)) {
                Attention.vibrate([ new Attention.VibeProfile(50, 120) ]);
            }
        } else if (idx == 6) {
            _overSpeedRepeatEnabled = !_overSpeedRepeatEnabled;
        } else if (idx == 9) {
            setDebugModeEnabled(!_debugModeEnabled);
        }
    }

    private function getMenuSettingValue(idx as Number) {
        if (isSettingDisabledBySpeedLimit(idx)) {
            return "N/A";
        }
        if (idx == 0) {
            return _dialMaxKmh.format("%.0f");
        } else if (idx == 1) {
            return _odometerCapKm.format("%d") + " km";
        } else if (idx == 2) {
            return (_overSpeedThresholdKmh <= 0.0f) ? "Off" : (_overSpeedThresholdKmh.format("%.0f") + " km/h");
        } else if (idx == 3) {
            return _alertSoundEnabled ? "On" : "Off";
        } else if (idx == 4) {
            return _alertVibeEnabled ? "On" : "Off";
        } else if (idx == 5) {
            return _overSpeedCooldownSec.format("%d") + " s";
        } else if (idx == 6) {
            return _overSpeedRepeatEnabled ? "On" : "Off";
        } else if (idx == 7) {
            return _overSpeedRepeatSec.format("%d") + " s";
        } else if (idx == 8) {
            return formatStartDateYm(_odometerStartYm);
        }
        return _debugModeEnabled ? "On" : "Off";
    }

    private function updateSettingsMenuItem(menu as WatchUi.Menu2, settingId) as Void {
        var idx = menu.findItemById(settingId);
        if (idx < 0) {
            return;
        }
        var item = menu.getItem(idx);
        if (item == null) {
            return;
        }
        var settingIdx = menuSettingIdToIndex(settingId);
        var label = item.getLabel();
        if (settingIdx >= 0) {
            if (settingIdx == 0) {
                label = "Dial Max";
            } else if (settingIdx == 1) {
                label = "Odo Cap";
            } else if (settingIdx == 2) {
                label = "Speed Limit";
            } else if (settingIdx == 3) {
                label = "Alert Sound";
            } else if (settingIdx == 4) {
                label = "Alert Vibe";
            } else if (settingIdx == 5) {
                label = "Limit Cooldown";
            } else if (settingIdx == 6) {
                label = "Repeat";
            } else if (settingIdx == 7) {
                label = "Repeat Alert";
            } else if (settingIdx == 8) {
                label = "Start Date";
            } else if (settingIdx == 9) {
                label = "Demo Mode";
            }
            item.setLabel(label);
            item.setSubLabel(getMenuSettingValue(settingIdx));
            menu.updateItem(item, idx);
        }
    }

    private function openSettingPicker(settingId, menu as WatchUi.Menu2) as Void {
        var idx = menuSettingIdToIndex(settingId);
        if (idx < 0) {
            return;
        }
        var values = [];
        var labels = [];
        var currentIndex = 0;

        if (idx == 0) {
            values = [30, 60, 120, 240];
            labels = ["30 km/h", "60 km/h", "120 km/h", "240 km/h"];
            for (var i0 = 0; i0 < values.size(); i0 += 1) {
                if (values[i0] == _dialMaxKmh.toNumber()) { currentIndex = i0; break; }
            }
        } else if (idx == 1) {
            for (var c = ODOMETER_CAP_MIN_KM; c <= ODOMETER_CAP_MAX_KM; c += ODOMETER_CAP_STEP_KM) {
                values.add(c);
                labels.add(c.format("%d") + " km");
                if (c == _odometerCapKm) {
                    currentIndex = values.size() - 1;
                }
            }
        } else if (idx == 2) {
            values.add(0);
            labels.add("Off");
            for (var s = 5; s <= _dialMaxKmh.toNumber(); s += 1) {
                values.add(s);
                labels.add(s.format("%d") + " km/h");
            }
            if (_overSpeedThresholdKmh <= 0.0f) {
                currentIndex = 0;
            } else {
                currentIndex = (_overSpeedThresholdKmh.toNumber() - 4).toNumber();
            }
        } else if (idx == 5) {
            for (var cd = 1; cd <= 30; cd += 1) {
                values.add(cd);
                labels.add(cd.format("%d") + " s");
            }
            currentIndex = (_overSpeedCooldownSec - 1).toNumber();
        } else if (idx == 7) {
            for (var rp = 2; rp <= 60; rp += 1) {
                values.add(rp);
                labels.add(rp.format("%d") + " s");
            }
            currentIndex = (_overSpeedRepeatSec - 2).toNumber();
        } else if (idx == 8) {
            openStartDateYearPicker(menu);
            return;
        } else {
            return;
        }

        currentIndex = currentIndex.toNumber();
        if (currentIndex < 0) { currentIndex = 0; }
        if (currentIndex >= values.size()) { currentIndex = values.size() - 1; }

        var valueMenu = new WatchUi.Menu2({:title=>getPickerTitle(idx)});
        for (var i = 0; i < values.size(); i += 1) {
            valueMenu.addItem(new WatchUi.MenuItem(labels[i], null, values[i], null));
        }
        if (currentIndex >= 0) {
            valueMenu.setFocus(currentIndex);
        }
        WatchUi.pushView(valueMenu, new VenomSettingPickerDelegate(settingId, menu), WatchUi.SLIDE_IMMEDIATE);
    }

    private function getPickerTitle(idx as Number) {
        if (idx == 0) { return "Dial Max"; }
        if (idx == 1) { return "Odo Cap"; }
        if (idx == 2) { return "Speed Limit"; }
        if (idx == 5) { return "Cooldown"; }
        if (idx == 8) { return "Start Date"; }
        return "Repeat Alert";
    }

    private function openStartDateYearPicker(menu as WatchUi.Menu2) as Void {
        var valueMenu = new WatchUi.Menu2({:title=>"Start Year"});
        var currentYear = sanitizeStartDateYm(_odometerStartYm) / 100;
        var focus = 0;
        var row = 0;
        for (var yy = ODO_START_YEAR_MIN; yy <= ODO_START_YEAR_MAX; yy += 1) {
            valueMenu.addItem(new WatchUi.MenuItem(yy.format("%d"), null, yy, null));
            if (yy == currentYear) {
                focus = row;
            }
            row += 1;
        }
        valueMenu.setFocus(focus);
        WatchUi.pushView(valueMenu, new VenomSettingPickerDelegate(:setting_odo_start_year, menu), WatchUi.SLIDE_IMMEDIATE);
    }

    private function openStartDateMonthPicker(menu as WatchUi.Menu2) as Void {
        var valueMenu = new WatchUi.Menu2({:title=>"Start Month"});
        var currentMonth = sanitizeStartDateYm(_odometerStartYm) % 100;
        var focus = 0;
        for (var mm = 1; mm <= 12; mm += 1) {
            valueMenu.addItem(new WatchUi.MenuItem(monthShortName(mm), null, mm, null));
            if (mm == currentMonth) {
                focus = mm - 1;
            }
        }
        valueMenu.setFocus(focus);
        WatchUi.pushView(valueMenu, new VenomSettingPickerDelegate(:setting_odo_start_month, menu), WatchUi.SLIDE_IMMEDIATE);
    }

    private function cycleDialMaxForward() as Void {
        if (_dialMaxKmh == 30.0f) {
            _dialMaxKmh = 60.0f;
        } else if (_dialMaxKmh == 60.0f) {
            _dialMaxKmh = 120.0f;
        } else if (_dialMaxKmh == 120.0f) {
            _dialMaxKmh = 240.0f;
        } else {
            _dialMaxKmh = 30.0f;
        }
        clampSpeedLimitToDialMax();
    }

    private function cycleDialMaxBackward() as Void {
        if (_dialMaxKmh == 30.0f) {
            _dialMaxKmh = 240.0f;
        } else if (_dialMaxKmh == 60.0f) {
            _dialMaxKmh = 30.0f;
        } else if (_dialMaxKmh == 120.0f) {
            _dialMaxKmh = 60.0f;
        } else {
            _dialMaxKmh = 120.0f;
        }
        clampSpeedLimitToDialMax();
    }

    private function clampSpeedLimitToDialMax() as Void {
        if ((_overSpeedThresholdKmh > 0.0f) && (_overSpeedThresholdKmh > _dialMaxKmh)) {
            _overSpeedThresholdKmh = _dialMaxKmh;
            _overSpeedRearmKmh = _overSpeedThresholdKmh - 1.0f;
        }
    }

    function nextPage() as Void {
        if (_isSettingsOpen) {
            return;
        }
        _activePage = (_activePage + 1) % PAGE_COUNT;
        _isBatteryEditing = false;
        _isOdometerEditing = false;
        refreshGpsEventMode();
        syncViewPageState();
    }

    function previousPage() as Void {
        if (_isSettingsOpen) {
            return;
        }
        _activePage = (_activePage - 1 + PAGE_COUNT) % PAGE_COUNT;
        _isBatteryEditing = false;
        _isOdometerEditing = false;
        refreshGpsEventMode();
        syncViewPageState();
    }

    function toggleBatteryEditing() as Boolean {
        if (_activePage != PAGE_BATTERY) {
            return false;
        }
        var nowMs = currentTimeMs();
        if ((nowMs - _lastBatteryToggleMs) < BATTERY_TOGGLE_DEBOUNCE_MS) {
            // Consume duplicated key paths (onSelect + onKey) on some devices.
            return true;
        }
        _lastBatteryToggleMs = nowMs;
        var wasEditing = _isBatteryEditing;
        _isBatteryEditing = !_isBatteryEditing;
        // Save when user exits edit mode to keep this as the last logged value.
        if (wasEditing && !_isBatteryEditing) {
            _batterySetAt = Time.now().value();
            saveBatteryPercent();
        }
        syncViewPageState();
        return true;
    }

    function adjustBatteryPercent(delta as Number) as Boolean {
        if ((_activePage != PAGE_BATTERY) || !_isBatteryEditing) {
            return false;
        }
        _batteryPercent += delta;
        if (_batteryPercent < 0) {
            _batteryPercent = 0;
        } else if (_batteryPercent > 100) {
            _batteryPercent = 100;
        }
        syncViewPageState();
        return true;
    }

    function toggleOdometerEditing() as Boolean {
        if (_activePage != PAGE_ODOMETER) {
            return false;
        }
        _isOdometerEditing = !_isOdometerEditing;
        if (!_isOdometerEditing) {
            saveOdometerKm();
        }
        syncViewPageState();
        return true;
    }

    function adjustOdometer(delta as Number) as Boolean {
        if ((_activePage != PAGE_ODOMETER) || !_isOdometerEditing) {
            return false;
        }
        _odometerKm += (delta * ODOMETER_STEP_KM);
        _odometerKm = clampOdometerKm(_odometerKm);
        syncViewPageState();
        return true;
    }

    private function notifyGpsState(state as Symbol) as Void {
        if (state == _gpsUiState) {
            return;
        }
        var isInitialSearching = (_gpsUiState == :none) && (state == :searching);
        _gpsUiState = state;

        var nowSec = Time.now().value();
        if ((nowSec - _lastGpsStateAlertAt) < GPS_STATE_ALERT_COOLDOWN_SEC) {
            return;
        }
        _lastGpsStateAlertAt = nowSec;

        if (state == :connected) {
            _view.showGpsOverlay("GPS OK", Graphics.COLOR_GREEN);
        } else if (state == :lost) {
            _view.showGpsOverlay("GPS LOST", Graphics.COLOR_RED);
        } else if (state == :searching) {
            _view.showGpsOverlay("SEARCHING", Graphics.COLOR_YELLOW);
        }
        if (isInitialSearching) {
            // Skip startup vibration/sound on the very first GPS search state.
            return;
        }
        triggerGpsStateAlert(state);
    }

    private function updateOverSpeedAlert() as Void {
        if (_overSpeedThresholdKmh <= 0.0f) {
            _isOverSpeedActive = false;
            return;
        }
        var nowSec = Time.now().value();
        var isOverLimit = _displaySpeedKmh >= _overSpeedThresholdKmh;
        var canTrigger = (nowSec - _lastOverSpeedAlertAt) >= _overSpeedCooldownSec;

        if (isOverLimit) {
            if (!_isOverSpeedActive) {
                // Trigger when crossing upward into overspeed.
                if (canTrigger) {
                    triggerOverSpeedAlert();
                    _lastOverSpeedAlertAt = nowSec;
                }
                _isOverSpeedActive = true;
            } else if (_overSpeedRepeatEnabled && ((nowSec - _lastOverSpeedAlertAt) >= _overSpeedRepeatSec)) {
                // Repeat while still above limit.
                triggerOverSpeedAlert();
                _lastOverSpeedAlertAt = nowSec;
            }
            return;
        }

        // Rearm once speed drops below rearm threshold.
        if (_displaySpeedKmh <= _overSpeedRearmKmh) {
            _isOverSpeedActive = false;
        }
    }

    private function runDebugSimulation() as Void {
        var nowSec = Time.now().value();
        var elapsed = nowSec - _debugSimStartSec;
        var phase = elapsed % DEBUG_SIM_LOOP_SEC;

        // 0-12s accelerate, 12-24s rolling cruise, 24-36s decelerate.
        if (phase < 12) {
            _rawSpeedKmh = (_dialMaxKmh * 0.78f) * (phase.toFloat() / 12.0f);
        } else if (phase < 24) {
            var cruiseT = (phase - 12).toFloat() / 12.0f;
            _rawSpeedKmh = (_dialMaxKmh * 0.72f) + (Math.sin(cruiseT * 6.283185f) * (_dialMaxKmh * 0.06f));
        } else {
            var decelT = (phase - 24).toFloat() / 12.0f;
            _rawSpeedKmh = (_dialMaxKmh * 0.78f) * (1.0f - decelT);
        }

        if (_rawSpeedKmh < 0.0f) {
            _rawSpeedKmh = 0.0f;
        }
        _displaySpeedKmh = (_displaySpeedKmh * (1.0f - SPEED_SMOOTHING_ALPHA)) + (_rawSpeedKmh * SPEED_SMOOTHING_ALPHA);
        _hasGpsFix = true;
        _isSpeedAvailable = true;
        notifyGpsState(:connected);
        updateOverSpeedAlert();
        if (_displaySpeedKmh > _maxSpeedKmh) {
            _maxSpeedKmh = _displaySpeedKmh;
        }
        _view.setGpsSpeed(_displaySpeedKmh, _maxSpeedKmh, true, false, true);
    }

    private function triggerOverSpeedAlert() as Void {
        if (_alertVibeEnabled && (Attention has :vibrate)) {
            var vibeData = [
                new Attention.VibeProfile(80, 120),
                new Attention.VibeProfile(1, 80),
                new Attention.VibeProfile(80, 120),
                new Attention.VibeProfile(1, 80),
                new Attention.VibeProfile(80, 120)
            ];
            Attention.vibrate(vibeData);
        }

        if (_alertSoundEnabled && shouldPlayAlertTone() && (Attention has :playTone) && (Attention has :TONE_LOUD_BEEP)) {
            Attention.playTone(Attention.TONE_LOUD_BEEP);
        }
    }

    private function triggerGpsStateAlert(state as Symbol) as Void {
        var vibeStrength = 50;
        var vibeDuration = 140;
        var tone = Attention.TONE_KEY;

        if (state == :connected) {
            vibeStrength = 60;
            vibeDuration = 150;
            tone = Attention.TONE_ALERT_HI;
        } else if (state == :lost) {
            vibeStrength = 75;
            vibeDuration = 180;
            tone = Attention.TONE_ALERT_LO;
        } else if (state == :searching) {
            vibeStrength = 40;
            vibeDuration = 120;
            tone = Attention.TONE_KEY;
        }

        if (_alertVibeEnabled && (Attention has :vibrate)) {
            var vibeData = [
                new Attention.VibeProfile(vibeStrength, vibeDuration)
            ];
            Attention.vibrate(vibeData);
        }

        if (_alertSoundEnabled && shouldPlayAlertTone() && (Attention has :playTone)) {
            Attention.playTone(tone);
        }
    }

    private function shouldPlayAlertTone() as Boolean {
        if (!(System has :getDeviceSettings)) {
            return true;
        }
        var ds = System.getDeviceSettings();
        if ((ds == null) || !(ds has :tonesOn)) {
            return true;
        }
        return ds.tonesOn;
    }

    private function syncViewPageState() as Void {
        var settingsFlags = 0;
        if (_alertSoundEnabled) {
            settingsFlags += 1;
        }
        if (_alertVibeEnabled) {
            settingsFlags += 2;
        }
        if (_overSpeedRepeatEnabled) {
            settingsFlags += 4;
        }
        _view.setPageState(_activePage, _batteryPercent, _isBatteryEditing, _batterySetAt, _odometerKm, _isOdometerEditing, _odometerCapKm, _dialMaxKmh, _odometerStartYm);
        _view.setSettingsState(_isSettingsOpen, _settingsIndex, false, settingsFlags, _odometerCapKm, _overSpeedThresholdKmh, _overSpeedCooldownSec, _overSpeedRepeatSec, _debugModeEnabled);
    }

    private function loadBatteryPercent() as Number {
        var stored = Application.Storage.getValue(BATTERY_PERCENT_STORE_KEY);
        if (stored == null) {
            return 80;
        }
        var valueFloat = stored.toFloat();
        if (valueFloat == null) {
            return 80;
        }
        var value = valueFloat as Number;
        if (value < 0) {
            return 0;
        } else if (value > 100) {
            return 100;
        }
        return value;
    }

    private function saveBatteryPercent() as Void {
        Application.Storage.setValue(BATTERY_PERCENT_STORE_KEY, _batteryPercent);
        Application.Storage.setValue(BATTERY_SET_AT_STORE_KEY, _batterySetAt);
    }

    private function loadBatterySetAt() as Number {
        var stored = Application.Storage.getValue(BATTERY_SET_AT_STORE_KEY);
        if (stored == null) {
            return Time.now().value();
        }
        var valueFloat = stored.toFloat();
        if (valueFloat == null) {
            return Time.now().value();
        }
        var value = valueFloat as Number;
        if (value <= 0) {
            return Time.now().value();
        }
        return value;
    }

    private function loadOdometerKm() as Number {
        var stored = Application.Storage.getValue(ODOMETER_KM_STORE_KEY);
        if (stored == null) {
            return 0;
        }
        var valueFloat = stored.toFloat();
        if (valueFloat == null) {
            return 0;
        }
        return clampOdometerKm(valueFloat as Number);
    }

    private function saveOdometerKm() as Void {
        Application.Storage.setValue(ODOMETER_KM_STORE_KEY, clampOdometerKm(_odometerKm));
    }

    private function clampOdometerKm(value as Number) as Number {
        if (value < 0) {
            return 0;
        }
        if (value > ODOMETER_MAX_KM) {
            return ODOMETER_MAX_KM;
        }
        return value;
    }

    private function currentTimeMs() as Number {
        if (System has :getTimer) {
            return System.getTimer();
        }
        return Time.now().value() * 1000;
    }

    private function loadUserSettings() as Void {
        var dialMax = Application.Storage.getValue(SETTINGS_DIAL_MAX_STORE_KEY);
        if (dialMax != null) {
            _dialMaxKmh = dialMax.toFloat();
            if (!((_dialMaxKmh == 30.0f) || (_dialMaxKmh == 60.0f) || (_dialMaxKmh == 120.0f) || (_dialMaxKmh == 240.0f))) {
                _dialMaxKmh = DEFAULT_DIAL_MAX_KMH;
            }
        }
        var odometerCap = Application.Storage.getValue(SETTINGS_ODOMETER_CAP_STORE_KEY);
        if (odometerCap != null) {
            var capValue = odometerCap.toFloat();
            if (capValue != null) {
                _odometerCapKm = capValue as Number;
                if (_odometerCapKm < ODOMETER_CAP_MIN_KM) { _odometerCapKm = ODOMETER_CAP_MIN_KM; }
                if (_odometerCapKm > ODOMETER_CAP_MAX_KM) { _odometerCapKm = ODOMETER_CAP_MAX_KM; }
            }
        }

        var speedLimit = Application.Storage.getValue(SETTINGS_SPEED_LIMIT_STORE_KEY);
        if (speedLimit != null) {
            _overSpeedThresholdKmh = speedLimit.toFloat();
        }
        if (_overSpeedThresholdKmh < 0.0f) {
            _overSpeedThresholdKmh = 0.0f;
        }
        if ((_overSpeedThresholdKmh > 0.0f) && (_overSpeedThresholdKmh < 5.0f)) {
            _overSpeedThresholdKmh = 5.0f;
        }
        if (_overSpeedThresholdKmh > _dialMaxKmh) {
            _overSpeedThresholdKmh = _dialMaxKmh;
        }
        _overSpeedRearmKmh = (_overSpeedThresholdKmh > 1.0f) ? (_overSpeedThresholdKmh - 1.0f) : 0.0f;

        var alertSound = Application.Storage.getValue(SETTINGS_ALERT_SOUND_STORE_KEY);
        if (alertSound != null) {
            _alertSoundEnabled = toBoolSetting(alertSound, _alertSoundEnabled);
        }
        var alertVibe = Application.Storage.getValue(SETTINGS_ALERT_VIBE_STORE_KEY);
        if (alertVibe != null) {
            _alertVibeEnabled = toBoolSetting(alertVibe, _alertVibeEnabled);
        }

        var cooldown = Application.Storage.getValue(SETTINGS_LIMIT_COOLDOWN_STORE_KEY);
        if (cooldown != null) {
            var cooldownValue = cooldown.toFloat();
            if (cooldownValue != null) {
                _overSpeedCooldownSec = cooldownValue as Number;
                if (_overSpeedCooldownSec < 1) { _overSpeedCooldownSec = 1; }
                if (_overSpeedCooldownSec > 30) { _overSpeedCooldownSec = 30; }
            }
        }

        var repeatEnabled = Application.Storage.getValue(SETTINGS_REPEAT_ENABLED_STORE_KEY);
        if (repeatEnabled != null) {
            _overSpeedRepeatEnabled = toBoolSetting(repeatEnabled, _overSpeedRepeatEnabled);
        }

        var repeatAlert = Application.Storage.getValue(SETTINGS_REPEAT_ALERT_STORE_KEY);
        if (repeatAlert != null) {
            var repeatValue = repeatAlert.toFloat();
            if (repeatValue != null) {
                _overSpeedRepeatSec = repeatValue as Number;
                if (_overSpeedRepeatSec < 2) { _overSpeedRepeatSec = 2; }
                if (_overSpeedRepeatSec > 60) { _overSpeedRepeatSec = 60; }
            }
        }
        var odoStartYm = Application.Storage.getValue(SETTINGS_ODO_START_YM_STORE_KEY);
        if (odoStartYm != null) {
            var ym = odoStartYm.toFloat();
            if (ym != null) {
                _odometerStartYm = sanitizeStartDateYm(ym.toNumber());
            }
        } else {
            _odometerStartYm = DEFAULT_ODO_START_YM;
        }

        // Demo mode is session-only: always start in normal mode.
        _debugModeEnabled = false;
        Application.Storage.setValue(SETTINGS_DEMO_MODE_STORE_KEY, false);
    }

    private function toBoolSetting(value, fallback as Boolean) as Boolean {
        if (value == null) {
            return fallback;
        }
        if (value == true) {
            return true;
        }
        if (value == false) {
            return false;
        }
        if (value has :toFloat) {
            return value.toFloat() != 0.0f;
        }
        return fallback;
    }

    private function saveUserSettings() as Void {
        Application.Storage.setValue(SETTINGS_DIAL_MAX_STORE_KEY, _dialMaxKmh);
        Application.Storage.setValue(SETTINGS_ODOMETER_CAP_STORE_KEY, _odometerCapKm);
        Application.Storage.setValue(SETTINGS_SPEED_LIMIT_STORE_KEY, _overSpeedThresholdKmh);
        Application.Storage.setValue(SETTINGS_ALERT_SOUND_STORE_KEY, _alertSoundEnabled);
        Application.Storage.setValue(SETTINGS_ALERT_VIBE_STORE_KEY, _alertVibeEnabled);
        Application.Storage.setValue(SETTINGS_LIMIT_COOLDOWN_STORE_KEY, _overSpeedCooldownSec);
        Application.Storage.setValue(SETTINGS_REPEAT_ENABLED_STORE_KEY, _overSpeedRepeatEnabled);
        Application.Storage.setValue(SETTINGS_REPEAT_ALERT_STORE_KEY, _overSpeedRepeatSec);
        Application.Storage.setValue(SETTINGS_ODO_START_YM_STORE_KEY, _odometerStartYm);
        // Do not persist demo mode across launches.
        Application.Storage.setValue(SETTINGS_DEMO_MODE_STORE_KEY, false);
    }

    private function sanitizeStartDateYm(value as Number) as Number {
        var year = value / 100;
        var month = value % 100;
        if (year < ODO_START_YEAR_MIN) { year = ODO_START_YEAR_MIN; }
        if (year > ODO_START_YEAR_MAX) { year = ODO_START_YEAR_MAX; }
        if (month < 1) { month = 1; }
        if (month > 12) { month = 12; }
        return (year * 100) + month;
    }

    private function formatStartDateYm(value as Number) {
        var ym = sanitizeStartDateYm(value);
        var year = ym / 100;
        var month = ym % 100;
        return monthShortName(month) + " " + year.format("%d");
    }

    private function monthShortName(month as Number) {
        if (month == 1) { return "Jan"; }
        if (month == 2) { return "Feb"; }
        if (month == 3) { return "Mar"; }
        if (month == 4) { return "Apr"; }
        if (month == 5) { return "May"; }
        if (month == 6) { return "Jun"; }
        if (month == 7) { return "Jul"; }
        if (month == 8) { return "Aug"; }
        if (month == 9) { return "Sep"; }
        if (month == 10) { return "Oct"; }
        if (month == 11) { return "Nov"; }
        return "Dec";
    }

    private function softRestartRuntime() as Void {
        stopDebugTimer();
        setGpsEventMode(false);
        _rawSpeedKmh = 0.0f;
        _displaySpeedKmh = 0.0f;
        _maxSpeedKmh = 0.0f;
        _hasGpsFix = false;
        _hasEverGpsFix = false;
        _isSpeedAvailable = false;
        _isOverSpeedActive = false;
        _lastOverSpeedAlertAt = -1000;
        _gpsUiState = :none;
        _lastGpsStateAlertAt = 0;
        refreshGpsEventMode();
        _view.showSplash();
        _view.setGpsSpeed(_displaySpeedKmh, _maxSpeedKmh, _hasGpsFix, true, _isSpeedAvailable);
        syncViewPageState();
        _gpsUiState = :searching;
        _view.showGpsOverlay("GPS SEARCHING", Graphics.COLOR_YELLOW);
    }

    private function refreshGpsEventMode() as Void {
        // Keep GPS callbacks active only when speed page is visible and settings are closed.
        var shouldEnable = (_activePage == PAGE_SPEED) && !_isSettingsOpen;
        setGpsEventMode(shouldEnable);
    }

    private function setGpsEventMode(enabled as Boolean) as Void {
        if (_gpsEventsEnabled == enabled) {
            return;
        }
        _gpsEventsEnabled = enabled;
        if (enabled) {
            Position.enableLocationEvents(Position.LOCATION_CONTINUOUS, method(:onPosition));
            return;
        }
        Position.enableLocationEvents(Position.LOCATION_DISABLE, method(:onPosition));
    }

    private function ensureDebugTimerRunning() as Void {
        if (_debugTimer == null) {
            _debugTimer = new Timer.Timer();
        }
        _debugTimer.start(method(:onDebugTimerTick), DEBUG_SIM_TICK_MS, true);
    }

    private function stopDebugTimer() as Void {
        if (_debugTimer != null) {
            _debugTimer.stop();
        }
    }

}

function getApp() as VenomApp {
    return Application.getApp() as VenomApp;
}
