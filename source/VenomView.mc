import Toybox.Graphics;
import Toybox.Math;
import Toybox.System;
import Toybox.Time;
import Toybox.WatchUi;

class VenomView extends WatchUi.View {
    private const PAGE_SPEED = 0;
    private const PAGE_BATTERY = 1;
    private const PAGE_ODOMETER = 2;
    private const PAGE_RANGE = 3;
    private const MAX_SPEED_KMH = 60;
    private const ARC_START_CLOCK_DEG = 240; // 8 o'clock
    private const ARC_END_CLOCK_DEG = 120;   // 4 o'clock
    private const PI = 3.141592653589793;
    private const ARC_OUTER_RADIUS = 124;
    private const NEEDLE_HUB_X = 120;
    private const NEEDLE_HUB_Y = 122;
    private const NEEDLE_HUB_RADIUS = 10;
    private const NEEDLE_HUB_STROKE = 3;
    private const NEEDLE_CENTER_CAP_RADIUS = 5;
    private const NEEDLE_CENTER_CAP_STROKE = 2;
    private const NEEDLE_LENGTH = 172;
    private const NEEDLE_TAIL_LENGTH = 14;
    private const NEEDLE_THICKNESS = 6;
    private const NEEDLE_OUTLINE_EXTRA = 2;
    private const CENTER_LOGO_X_OFFSET = 0;
    private const CENTER_LOGO_Y_OFFSET = 0;
    private const NEEDLE_MIN_SPEED = 0.0;
    private const NEEDLE_MAX_SPEED = 60.0;
    private const TICK_THICKNESS_MINOR = 4;
    private const TICK_THICKNESS_MAJOR = 4;
    private const TICK_LENGTH_MINOR = 16;
    private const TICK_LENGTH_MAJOR = 25;
    private const TICK_THICKNESS_SUB_MINOR = 2;
    private const TICK_LENGTH_SUB_MINOR = 9;
    private const LIMIT_25_TICK_THICKNESS = 5;
    private const LIMIT_25_TICK_LENGTH = 21;
    private const WARNING_ARC_PEN_WIDTH = 6;
    private const WARNING_ARC_RADIUS_OFFSET = 7;
    private const SPEED_MARKER_RADIUS_INSET = 2;
    private const SPEED_OUTER_GUIDE_PEN_WIDTH = 1;
    private const LABEL_GAP = 12;
    private const LABEL_ARC_SCALE = 0.95;
    private const LABEL_RADIUS_OFFSET = 1;
    private const LABEL_CENTER_X_OFFSET = 0;
    private const LABEL_CENTER_Y_OFFSET = -14;
    private const SPEED_TEXT_X = 120;
    private const SPEED_TEXT_Y = 155;
    private const TIME_TEXT_X = 120;
    private const TIME_TEXT_Y = 182;
    private const BATTERY_GAUGE_CX = 120;
    private const BATTERY_GAUGE_CY = 122;
    private const BATTERY_GAUGE_RADIUS = 118;
    private const BATTERY_GAUGE_START_DEG = 240; // Empty
    private const BATTERY_GAUGE_END_DEG = 120;   // Full
    private const BATTERY_GAUGE_TICK_LEN_MAJOR = 28;
    private const BATTERY_GAUGE_TICK_LEN_MINOR = 22;
    private const BATTERY_GAUGE_TICK_THICKNESS = 4;
    private const BATTERY_ARC_THICKNESS = 14;
    private const BATTERY_TOP_MINOR_TICK_RADIUS_OFFSET = 5;
    private const BATTERY_TOP_MINOR_TICK_EXTRA_LENGTH = 5;
    private const BATTERY_GAUGE_NEEDLE_LEN = 172;
    private const BATTERY_ARC_SMOOTH_STEPS = 96;
    private const ODOMETER_ARC_SMOOTH_STEPS = 132;
    private const ODOMETER_PROGRESS_END_TRIM_T = 0.006f;
    private const BATTERY_ARC_TRIM_T = 0.0;
    private const BATTERY_GREEN_ZONE_START = 0.515;
    private const BATTERY_ARC_END_CUT_WIDTH = 12;
    private const BATTERY_ARC_END_CUT_LENGTH = 10;
    private const BATTERY_ARC_END_CUT_RADIUS_OFFSET = 2;
    private const BATTERY_CENTER_BASE_RADIUS = 10;
    private const BATTERY_CENTER_BASE_STROKE = 3;
    private const BATTERY_SINCE_TEXT_X = 120;
    private const BATTERY_SINCE_TEXT_Y = 50;
    private const ODOMETER_MAX_KM = 22500.0f;
    private const ODOMETER_LABEL_Y = 50;
    private const ODOMETER_SINCE_Y = 74;
    private const ODOMETER_VALUE_Y = 182;
    private const ODOMETER_UNIT_Y = 155;
    private const DEFAULT_ODO_START_YM = 202405;
    private const RANGE_BATTERY_WH = 720.0f;
    private const RANGE_BATTERY_EOL_KM = 22500.0f;
    private const RANGE_EOL_HEALTH_FACTOR = 0.70f;
    private const RANGE_CAPACITY_LOSS = 0.30f;
    private const RANGE_SOC_RESERVE_PERCENT = 10.0f;
    private const RANGE_EFFICIENT_WH_PER_KM = 10.0f;
    private const RANGE_NORMAL_WH_PER_KM = 15.0f;
    private const RANGE_AGGRESSIVE_WH_PER_KM = 22.0f;
    private const HUB_WHITE_AFTER_CONNECTED_SECONDS = 15;
    private const GPS_OVERLAY_SECONDS = 3;
    private const GPS_OVERLAY_HEIGHT = 78;
    private const GPS_OVERLAY_Y = 0;
    private const GPS_OVERLAY_DOT_RADIUS = 3;
    private const SPLASH_DEFAULT_SECONDS = 4;
    private const SPEED_TEXT_SUFFIX = " km/h";
    private const RANGE_TEXT_SUFFIX = " km";
    private var _gpsSpeedKmh;
    private var _gpsMaxSpeedKmh;
    private var _hasGpsFix;
    private var _isGpsConnecting;
    private var _isSpeedAvailable;
    private var _gpsState;
    private var _hubColor;
    private var _connectedSince;
    private var _gpsOverlayText;
    private var _gpsOverlayColor;
    private var _gpsOverlayUntil;
    private var _splashUntil;
    private var _activePage;
    private var _batteryPercent;
    private var _batterySetAt;
    private var _isBatteryEditing;
    private var _odometerKm;
    private var _isOdometerEditing;
    private var _odometerCapKm;
    private var _odometerStartYm;
    private var _dialMaxKmh;
    private var _isSettingsOpen;
    private var _settingsLimitKmh;
    private var _settingsDebugModeEnabled;
    private var _centerLogo;
    private var _globeIcon;
    private var _splashLogo;
    private var _lastBatterySinceMinute;
    private var _cachedRangeBatteryPct;
    private var _cachedRangeOdoKm;
    private var _cachedRangeCapKm;
    private var _cachedEfficientText;
    private var _cachedNormalText;
    private var _cachedAggressiveText;
    private var _cachedClockMinute;
    private var _cachedClockText;
    private var _cachedSpeedInt;
    private var _cachedSpeedText;
    private var _cachedBatteryPctInt;
    private var _cachedBatteryPctText;
    private var _cachedOdoValue;
    private var _cachedOdoText;
    private var _cachedOdoSinceYm;
    private var _cachedOdoSinceText;
    private var _cachedDialLabelDialMax;
    private var _cachedDialLabelTexts;
    private var _lastHubTickSecond;

    function initialize() {
        View.initialize();
        _gpsSpeedKmh = 0.0f;
        _gpsMaxSpeedKmh = 0.0f;
        _hasGpsFix = false;
        _isGpsConnecting = true;
        _isSpeedAvailable = false;
        _gpsState = :searching;
        _hubColor = Graphics.COLOR_YELLOW;
        _connectedSince = 0;
        _gpsOverlayText = null;
        _gpsOverlayColor = Graphics.COLOR_WHITE;
        _gpsOverlayUntil = 0;
        _splashUntil = 0;
        _activePage = PAGE_SPEED;
        _batteryPercent = 80;
        _batterySetAt = Time.now().value();
        _isBatteryEditing = false;
        _odometerKm = 0;
        _isOdometerEditing = false;
        _odometerCapKm = 22500;
        _odometerStartYm = DEFAULT_ODO_START_YM;
        _dialMaxKmh = 60.0f;
        _isSettingsOpen = false;
        _settingsLimitKmh = 26.0f;
        _settingsDebugModeEnabled = false;
        _centerLogo = null;
        _globeIcon = null;
        _splashLogo = null;
        _lastBatterySinceMinute = -1;
        _cachedRangeBatteryPct = -1;
        _cachedRangeOdoKm = -1;
        _cachedRangeCapKm = -1;
        _cachedEfficientText = "0 km";
        _cachedNormalText = "0 km";
        _cachedAggressiveText = "0 km";
        _cachedClockMinute = -1;
        _cachedClockText = "00:00";
        _cachedSpeedInt = -1;
        _cachedSpeedText = "00 km/h";
        _cachedBatteryPctInt = -1;
        _cachedBatteryPctText = "0%";
        _cachedOdoValue = -1;
        _cachedOdoText = "0";
        _cachedOdoSinceYm = -1;
        _cachedOdoSinceText = "since May 2024";
        _cachedDialLabelDialMax = -1.0f;
        _cachedDialLabelTexts = ["0", "10", "20", "30", "40", "50", "60"];
        _lastHubTickSecond = -1;
    }

    // Load your resources here
    function onLayout(dc as Dc) as Void {
    }

    // Called when this View is brought to the foreground. Restore
    // the state of this View and prepare it to be shown. This includes
    // loading resources into memory.
    function onShow() as Void {
    }

    // Update the view
    function onUpdate(dc as Dc) as Void {
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);

        if (isSplashActive()) {
            drawSplash(dc);
            WatchUi.requestUpdate();
            return;
        }
        if (_splashLogo != null) {
            // Release splash bitmap after splash phase to free RAM.
            _splashLogo = null;
        }

        // Settings are shown via native Menu2; suspend view redraw work while open.
        if (_isSettingsOpen) {
            return;
        }

        if (_activePage == PAGE_BATTERY) {
            drawBatteryPage(dc);
            return;
        } else if (_activePage == PAGE_ODOMETER) {
            drawOdometerPage(dc);
            return;
        } else if (_activePage == PAGE_RANGE) {
            drawRangePage(dc);
            return;
        }

        var cx = dc.getWidth() / 2;
        var cy = 122;
        var arcRadius = ARC_OUTER_RADIUS;
        var markerRadius = arcRadius - SPEED_MARKER_RADIUS_INSET;

        drawSpeedWarningArc(dc, cx, cy, arcRadius - WARNING_ARC_RADIUS_OFFSET);
        drawSpeedOuterGuideArc(dc, cx, cy, markerRadius);
        drawMarkers(dc, cx, cy, markerRadius, 5, 10);
        drawSubMinorMarkers(dc, cx, cy, markerRadius, 1, 5);
        drawCenterLogo(dc);
        drawTimeText(dc);
        maybeAdvanceHubToWhite();
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.fillCircle(NEEDLE_HUB_X, NEEDLE_HUB_Y, NEEDLE_HUB_RADIUS + NEEDLE_HUB_STROKE);
        dc.setColor(_hubColor, _hubColor);
        dc.fillCircle(NEEDLE_HUB_X, NEEDLE_HUB_Y, NEEDLE_HUB_RADIUS);
        drawNeedle(dc);
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.fillCircle(NEEDLE_HUB_X, NEEDLE_HUB_Y, NEEDLE_CENTER_CAP_RADIUS + NEEDLE_CENTER_CAP_STROKE);
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_WHITE);
        dc.fillCircle(NEEDLE_HUB_X, NEEDLE_HUB_Y, NEEDLE_CENTER_CAP_RADIUS);
        drawSpeedText(dc);
        drawGpsOverlay(dc);

    }

    // Called when this View is removed from the screen. Save the
    // state of this View here. This includes freeing resources from
    // memory.
    function onHide() as Void {
        // Free bitmap resources when view is hidden to lower peak RAM.
        _centerLogo = null;
        _globeIcon = null;
        _splashLogo = null;
    }

    function setGpsSpeed(currentKmh, maxKmh, hasFix, isConnecting, isSpeedAvailable) as Void {
        var prevSpeed = _gpsSpeedKmh;
        var prevMax = _gpsMaxSpeedKmh;
        var prevHasFix = _hasGpsFix;
        var prevConnecting = _isGpsConnecting;
        var prevSpeedAvailable = _isSpeedAvailable;
        var prevHubColor = _hubColor;
        var prevGpsState = _gpsState;

        _gpsSpeedKmh = currentKmh;
        _gpsMaxSpeedKmh = maxKmh;
        _hasGpsFix = hasFix;
        _isGpsConnecting = isConnecting;
        _isSpeedAvailable = isSpeedAvailable;
        updateHubColor();

        // Skip high-frequency redraws while settings modal is open.
        if (_isSettingsOpen) {
            return;
        }

        // For non-speed pages, redraw only when an overlay is active.
        if (_activePage != PAGE_SPEED) {
            if (_gpsOverlayText != null) {
                WatchUi.requestUpdate();
            }
            return;
        }

        var speedDelta = absFloat(_gpsSpeedKmh - prevSpeed);
        var maxDelta = absFloat(_gpsMaxSpeedKmh - prevMax);
        var speedChanged = (speedDelta >= 0.2f) || (maxDelta >= 0.2f);
        var stateChanged = (_hasGpsFix != prevHasFix) ||
            (_isGpsConnecting != prevConnecting) ||
            (_isSpeedAvailable != prevSpeedAvailable) ||
            (_hubColor != prevHubColor) ||
            (_gpsState != prevGpsState);
        var keepAlive = shouldKeepHubCountdownTicking() || shouldRefreshClockText() || (_gpsOverlayText != null) || isSplashActive();
        // Always redraw on speed page callback to avoid stale/frozen speedometer states.
        if (!(speedChanged || stateChanged || keepAlive)) {
            WatchUi.requestUpdate();
            return;
        }
        WatchUi.requestUpdate();
    }

    function setPageState(activePage, batteryPercent, isBatteryEditing, batterySetAt, odometerKm, isOdometerEditing, odometerCapKm, dialMaxKmh, odometerStartYm) as Void {
        if ((_activePage == PAGE_RANGE) && (activePage != PAGE_RANGE)) {
            clearRangeCache();
        }
        if ((_activePage != PAGE_SPEED) && (activePage == PAGE_SPEED)) {
            clearNonSpeedTransientMemory();
        }
        _activePage = activePage;
        _batteryPercent = batteryPercent;
        _isBatteryEditing = isBatteryEditing;
        _batterySetAt = batterySetAt;
        _odometerKm = odometerKm;
        _isOdometerEditing = isOdometerEditing;
        _odometerCapKm = odometerCapKm;
        _dialMaxKmh = dialMaxKmh;
        _odometerStartYm = odometerStartYm;
        WatchUi.requestUpdate();
    }

    function setSettingsState(isOpen, selectedIndex, isEditing, settingsFlags, odometerCapKm, limitKmh, cooldownSec, repeatSec, debugModeEnabled) as Void {
        _isSettingsOpen = isOpen;
        _settingsLimitKmh = limitKmh;
        _settingsDebugModeEnabled = debugModeEnabled;
        WatchUi.requestUpdate();
    }

    function showGpsOverlay(text, color) as Void {
        var nowSec = Time.now().value();
        _gpsOverlayText = text;
        _gpsOverlayColor = color;
        var delaySec = 0;
        if (_splashUntil > nowSec) {
            delaySec = _splashUntil - nowSec;
        }
        _gpsOverlayUntil = nowSec + GPS_OVERLAY_SECONDS + delaySec;
        WatchUi.requestUpdate();
    }

    function showSplash() as Void {
        _splashUntil = Time.now().value() + SPLASH_DEFAULT_SECONDS;
        WatchUi.requestUpdate();
    }

    private function drawNeedle(dc as Dc) as Void {
        var speed = _gpsSpeedKmh;
        if (speed < NEEDLE_MIN_SPEED) {
            speed = NEEDLE_MIN_SPEED;
        } else if (speed > _dialMaxKmh) {
            speed = _dialMaxKmh;
        }

        var t = speed / _dialMaxKmh;
        var deg = interpolateClockwise(ARC_START_CLOCK_DEG, ARC_END_CLOCK_DEG, t);
        var rad = (deg * PI) / 180.0;
        var ux = Math.sin(rad);
        var uy = -Math.cos(rad);
        var tipX = arcPointX(NEEDLE_HUB_X, NEEDLE_LENGTH, deg);
        var tipY = arcPointY(NEEDLE_HUB_Y, NEEDLE_LENGTH, deg);
        var baseX = NEEDLE_HUB_X - (ux * NEEDLE_TAIL_LENGTH);
        var baseY = NEEDLE_HUB_Y - (uy * NEEDLE_TAIL_LENGTH);
        var x1 = roundToInt(baseX);
        var y1 = roundToInt(baseY);
        var x2 = roundToInt(tipX);
        var y2 = roundToInt(tipY);

        var halfInt = (NEEDLE_THICKNESS - 1) / 2;
        var outlineHalfInt = halfInt + NEEDLE_OUTLINE_EXTRA;

        // Black outline pass first so white needle sits on top.
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_TRANSPARENT);
        drawNeedleBands(dc, x1, y1, x2, y2, outlineHalfInt);
        dc.fillCircle(x1, y1, outlineHalfInt);

        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        drawNeedleBands(dc, x1, y1, x2, y2, halfInt);
        dc.fillCircle(x1, y1, halfInt);
    }

    private function drawNeedleBands(dc as Dc, x1, y1, x2, y2, halfInt) as Void {
        // Dense integer offsets in both axes render as a solid stroke on Fenix displays.
        for (var dx = -halfInt; dx <= halfInt; dx += 1) {
            dc.drawLine(x1 + dx, y1, x2 + dx, y2);
        }
        for (var dy = -halfInt; dy <= halfInt; dy += 1) {
            dc.drawLine(x1, y1 + dy, x2, y2 + dy);
        }
    }

    private function drawMarkers(dc as Dc, cx, cy, radius, minorStep, majorStep) as Void {
        var warningBaseSpeed = getWarningMarkerBaseSpeed(minorStep);
        for (var speed = 0; speed <= MAX_SPEED_KMH; speed += minorStep) {
            var t = speed.toFloat() / MAX_SPEED_KMH.toFloat();
            var deg = interpolateClockwise(ARC_START_CLOCK_DEG, ARC_END_CLOCK_DEG, t);
            var isWarningSpeed = (speed == warningBaseSpeed);
            if (isWarningSpeed) {
                dc.setColor(Graphics.COLOR_RED, Graphics.COLOR_TRANSPARENT);
            } else {
                dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
            }

            var isMajor = (speed % majorStep) == 0;
            var markerLen = isMajor ? TICK_LENGTH_MAJOR : TICK_LENGTH_MINOR;
            var tickThickness = isMajor ? TICK_THICKNESS_MAJOR : TICK_THICKNESS_MINOR;
            if (isWarningSpeed) {
                markerLen = LIMIT_25_TICK_LENGTH;
                tickThickness = LIMIT_25_TICK_THICKNESS;
            }
            drawTick(dc, cx, cy, radius, deg, markerLen, tickThickness);
            if (isMajor) {
                drawLabel(dc, cx, cy, radius, deg, markerLen, getDialLabelText(speed));
            }
        }
    }

    private function drawSubMinorMarkers(dc as Dc, cx, cy, radius, step, minorStep) as Void {
        // Draw exactly two sub-minor ticks between each minor marker.
        for (var base = 0.0f; base < MAX_SPEED_KMH.toFloat(); base += minorStep.toFloat()) {
            for (var i = 1; i <= 2; i += 1) {
                var speed = base + (minorStep.toFloat() * i.toFloat() / 3.0f);
                if (speed >= MAX_SPEED_KMH.toFloat()) {
                    continue;
                }
                if ((speed > 50.0f) && (speed < 60.0f)) {
                    dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_TRANSPARENT);
                } else {
                    dc.setColor(Graphics.COLOR_DK_GRAY, Graphics.COLOR_TRANSPARENT);
                }
                var t = speed / MAX_SPEED_KMH.toFloat();
                var deg = interpolateClockwise(ARC_START_CLOCK_DEG, ARC_END_CLOCK_DEG, t);
                drawTick(dc, cx, cy, radius, deg, TICK_LENGTH_SUB_MINOR, TICK_THICKNESS_SUB_MINOR);
            }
        }
    }

    private function drawSpeedWarningArc(dc as Dc, cx, cy, radius) as Void {
        var startT = 5.0f / 6.0f;
        var endT = 1.0f;
        var startDeg = interpolateClockwise(ARC_START_CLOCK_DEG, ARC_END_CLOCK_DEG, startT);
        var endDeg = interpolateClockwise(ARC_START_CLOCK_DEG, ARC_END_CLOCK_DEG, endT);
        drawArcClockwise(dc, cx, cy, radius, startDeg, endDeg, WARNING_ARC_PEN_WIDTH, Graphics.COLOR_RED);
    }

    private function drawSpeedOuterGuideArc(dc as Dc, cx, cy, radius) as Void {
        drawArcClockwise(dc, cx, cy, radius, ARC_START_CLOCK_DEG, ARC_END_CLOCK_DEG, SPEED_OUTER_GUIDE_PEN_WIDTH, Graphics.COLOR_DK_GRAY);
    }

    private function drawTick(dc as Dc, cx, cy, radius, deg, markerLen, tickThickness) as Void {
        var rad = (deg * PI) / 180.0;

        // Radial unit vector (from center outward)
        var ux = Math.sin(rad);
        var uy = -Math.cos(rad);

        var outerX = cx.toFloat() + (radius.toFloat() * ux);
        var outerY = cy.toFloat() + (radius.toFloat() * uy);
        var innerX = cx.toFloat() + ((radius - markerLen).toFloat() * ux);
        var innerY = cy.toFloat() + ((radius - markerLen).toFloat() * uy);
        dc.setPenWidth(tickThickness);
        dc.drawLine(
            roundToInt(outerX),
            roundToInt(outerY),
            roundToInt(innerX),
            roundToInt(innerY)
        );
        dc.setPenWidth(1);
    }

    private function drawLabel(dc as Dc, cx, cy, radius, deg, markerLen, labelText) as Void {
        var baseLabelRadius = radius - markerLen - LABEL_GAP;
        var labelRadius = (baseLabelRadius * LABEL_ARC_SCALE) + LABEL_RADIUS_OFFSET;
        var lx = roundToInt(arcPointX(cx + LABEL_CENTER_X_OFFSET, labelRadius, deg));
        var ly = roundToInt(arcPointY(cy + LABEL_CENTER_Y_OFFSET, labelRadius, deg));
        dc.drawText(lx, ly, Graphics.FONT_TINY, labelText, Graphics.TEXT_JUSTIFY_CENTER);
    }

    private function drawCenterLogo(dc as Dc) as Void {
        if (_centerLogo == null) {
            _centerLogo = WatchUi.loadResource(Rez.Drawables.CenterLogo);
        }
        if (_centerLogo == null) {
            return;
        }
        var logoW = _centerLogo.getWidth();
        var logoH = _centerLogo.getHeight();
        var x = ((dc.getWidth() - logoW) / 2) + CENTER_LOGO_X_OFFSET;
        var y = (NEEDLE_HUB_Y - (logoH / 2)) + CENTER_LOGO_Y_OFFSET;
        dc.drawBitmap(x, y, _centerLogo);
    }

    private function drawSpeedText(dc as Dc) as Void {
        if (_hasGpsFix && !_isSpeedAvailable) {
            dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_TRANSPARENT);
            dc.drawText(SPEED_TEXT_X, SPEED_TEXT_Y, Graphics.FONT_TINY, "-- km/h", Graphics.TEXT_JUSTIFY_CENTER);
            return;
        }

        var speed = _gpsSpeedKmh;
        if (!_hasGpsFix || speed < NEEDLE_MIN_SPEED) {
            speed = NEEDLE_MIN_SPEED;
        }
        var speedInt = roundToInt(speed);
        if (speedInt != _cachedSpeedInt) {
            _cachedSpeedInt = speedInt;
            _cachedSpeedText = (speedInt < 10 ? "0" : "") + speedInt.format("%d") + SPEED_TEXT_SUFFIX;
        }
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(SPEED_TEXT_X, SPEED_TEXT_Y, Graphics.FONT_TINY, _cachedSpeedText, Graphics.TEXT_JUSTIFY_CENTER);
    }

    private function drawTimeText(dc as Dc) as Void {
        var t = System.getClockTime();
        var minuteKey = (t.hour * 60) + t.min;
        if (minuteKey != _cachedClockMinute) {
            _cachedClockMinute = minuteKey;
            var hh = (t.hour < 10 ? "0" : "") + t.hour.format("%d");
            var mm = (t.min < 10 ? "0" : "") + t.min.format("%d");
            _cachedClockText = hh + ":" + mm;
        }
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(TIME_TEXT_X, TIME_TEXT_Y, Graphics.FONT_NUMBER_MEDIUM, _cachedClockText, Graphics.TEXT_JUSTIFY_CENTER);
    }

    private function drawGpsOverlay(dc as Dc) as Void {
        if (_gpsOverlayText == null) {
            return;
        }
        var nowSec = Time.now().value();
        if (nowSec > _gpsOverlayUntil) {
            _gpsOverlayText = null;
            _globeIcon = null;
            return;
        }

        var w = dc.getWidth();
        var boxX = 0;
        var boxY = GPS_OVERLAY_Y;
        var iconY;
        var textY;

        // Full-width top notification area (~30% of the screen).
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.fillRectangle(boxX, boxY, w, GPS_OVERLAY_HEIGHT);
        dc.setColor(Graphics.COLOR_DK_GRAY, Graphics.COLOR_TRANSPARENT);
        dc.drawLine(boxX, boxY + GPS_OVERLAY_HEIGHT - 1, boxX + w, boxY + GPS_OVERLAY_HEIGHT - 1);
        dc.drawLine(boxX, boxY + GPS_OVERLAY_HEIGHT - 2, boxX + w, boxY + GPS_OVERLAY_HEIGHT - 2);

        if (_globeIcon == null) {
            _globeIcon = WatchUi.loadResource(Rez.Drawables.GlobeIcon);
        }
        if (_globeIcon != null) {
            iconY = boxY + 4;
            var iconX = (w - _globeIcon.getWidth()) / 2;
            dc.drawBitmap(iconX, iconY, _globeIcon);
            textY = boxY + 44;
        } else {
            textY = boxY + 32;
        }
        dc.setColor(_gpsOverlayColor, Graphics.COLOR_TRANSPARENT);
        dc.drawText(w / 2, textY, Graphics.FONT_XTINY, _gpsOverlayText, Graphics.TEXT_JUSTIFY_CENTER);

        // Keep refreshing while the overlay is active so it can auto-expire.
        WatchUi.requestUpdate();
    }

    private function isSplashActive() {
        return Time.now().value() < _splashUntil;
    }

    private function drawSplash(dc as Dc) as Void {
        var w = dc.getWidth();
        var h = dc.getHeight();
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.fillRectangle(0, 0, w, h);

        if (_splashLogo == null) {
            _splashLogo = WatchUi.loadResource(Rez.Drawables.SplashLogo);
        }
        if (_splashLogo != null) {
            var logoX = (w - _splashLogo.getWidth()) / 2;
            var logoY = (h - _splashLogo.getHeight()) / 2;
            dc.drawBitmap(logoX, logoY, _splashLogo);
        }
    }

    private function getDialLabelText(baseSpeed) {
        ensureDialLabelCache();
        var idx = (baseSpeed / 10).toNumber();
        if (idx < 0) { idx = 0; }
        if (idx >= _cachedDialLabelTexts.size()) { idx = _cachedDialLabelTexts.size() - 1; }
        return _cachedDialLabelTexts[idx];
    }

    private function getWarningMarkerBaseSpeed(minorStep) {
        if (_settingsLimitKmh <= 0.0f) {
            return -1;
        }
        var n = _settingsLimitKmh / _dialMaxKmh;
        if (n < 0.0f) {
            n = 0.0f;
        } else if (n > 1.0f) {
            n = 1.0f;
        }
        var mappedBase = n * MAX_SPEED_KMH.toFloat();
        var stepped = roundToInt(mappedBase / minorStep.toFloat()) * minorStep;
        if (stepped < 0) {
            return 0;
        } else if (stepped > MAX_SPEED_KMH) {
            return MAX_SPEED_KMH;
        }
        return stepped;
    }

    private function drawBatteryPage(dc as Dc) as Void {
        var cx = BATTERY_GAUGE_CX;
        var cy = BATTERY_GAUGE_CY;
        var radius = BATTERY_GAUGE_RADIUS;
        var pct = _batteryPercent.toFloat();
        var gaugeStart = BATTERY_ARC_TRIM_T;
        var gaugeEnd = 1.0 - BATTERY_ARC_TRIM_T;
        var gaugeSpan = gaugeEnd - gaugeStart;
        var usedStart = gaugeStart + (gaugeSpan * (pct / 100.0));

        // Fixed battery zones: 0-20 red, 20-50 yellow, 50-100 green.
        drawBatteryArc(dc, cx, cy, radius, gaugeStart, gaugeStart + (gaugeSpan * 0.20), Graphics.COLOR_RED, BATTERY_ARC_THICKNESS);
        drawBatteryArc(dc, cx, cy, radius, gaugeStart + (gaugeSpan * 0.20), gaugeStart + (gaugeSpan * BATTERY_GREEN_ZONE_START), Graphics.COLOR_YELLOW, BATTERY_ARC_THICKNESS);
        drawBatteryArc(dc, cx, cy, radius, gaugeStart + (gaugeSpan * BATTERY_GREEN_ZONE_START), gaugeEnd, Graphics.COLOR_GREEN, BATTERY_ARC_THICKNESS);
        // Battery that is gone becomes gray.
        drawBatteryArc(dc, cx, cy, radius, usedStart, gaugeEnd, Graphics.COLOR_LT_GRAY, BATTERY_ARC_THICKNESS);
        clipBatteryArcEnds(dc, cx, cy, radius, gaugeStart, gaugeEnd);

        drawBatteryTicks(dc, cx, cy, radius);
        drawBatteryNeedle(dc, cx, cy, pct);

        var pctInt = roundToInt(pct);
        if (pctInt != _cachedBatteryPctInt) {
            _cachedBatteryPctInt = pctInt;
            _cachedBatteryPctText = pctInt.format("%d") + "%";
        }
        dc.setColor(batteryColorForPercent(pct), Graphics.COLOR_TRANSPARENT);
        dc.drawText(dc.getWidth() / 2, 182, Graphics.FONT_NUMBER_MEDIUM, _cachedBatteryPctText, Graphics.TEXT_JUSTIFY_CENTER);

        if (_isBatteryEditing) {
            dc.setColor(Graphics.COLOR_YELLOW, Graphics.COLOR_TRANSPARENT);
            dc.drawText(dc.getWidth() / 2, 24, Graphics.FONT_XTINY, "EDIT", Graphics.TEXT_JUSTIFY_CENTER);
        }

        dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_TRANSPARENT);
        dc.drawText(BATTERY_SINCE_TEXT_X, BATTERY_SINCE_TEXT_Y, Graphics.FONT_XTINY, formatSinceLastSet(), Graphics.TEXT_JUSTIFY_CENTER);

        // Refresh once per minute for the elapsed-time label.
        var nowMinute = Time.now().value() / 60;
        if (nowMinute != _lastBatterySinceMinute) {
            _lastBatterySinceMinute = nowMinute;
            WatchUi.requestUpdate();
        }
    }

    private function drawOdometerPage(dc as Dc) as Void {
        var cx = BATTERY_GAUGE_CX;
        var cy = BATTERY_GAUGE_CY;
        var radius = BATTERY_GAUGE_RADIUS;
        var odometer = _odometerKm.toFloat();
        if (odometer < 0.0f) {
            odometer = 0.0f;
        } else if (odometer > ODOMETER_MAX_KM) {
            odometer = ODOMETER_MAX_KM;
        }
        var pct = (odometer / ODOMETER_MAX_KM) * 100.0f;
        var gaugeStart = BATTERY_ARC_TRIM_T;
        var gaugeEnd = 1.0 - BATTERY_ARC_TRIM_T;
        var usedStart = gaugeStart + ((gaugeEnd - gaugeStart) * (pct / 100.0));
        var usedStartForArc = usedStart - ODOMETER_PROGRESS_END_TRIM_T;
        if (usedStartForArc < gaugeStart) {
            usedStartForArc = gaugeStart;
        }

        // Base arc + progress arc.
        drawSmoothArc(dc, cx, cy, radius, gaugeStart, gaugeEnd, Graphics.COLOR_LT_GRAY, BATTERY_ARC_THICKNESS, ODOMETER_ARC_SMOOTH_STEPS);
        drawSmoothArc(dc, cx, cy, radius, gaugeStart, usedStartForArc, Graphics.COLOR_WHITE, BATTERY_ARC_THICKNESS, ODOMETER_ARC_SMOOTH_STEPS);
        drawOdometerArcCaps(dc, cx, cy, radius, gaugeStart, usedStartForArc, gaugeEnd);

        // Reuse needle style for consistency.
        drawBatteryNeedle(dc, cx, cy, pct);

        if (_odometerKm != _cachedOdoValue) {
            _cachedOdoValue = _odometerKm;
            _cachedOdoText = _odometerKm.format("%d");
        }
        if (_odometerStartYm != _cachedOdoSinceYm) {
            _cachedOdoSinceYm = _odometerStartYm;
            _cachedOdoSinceText = "since " + formatStartDateYm(_odometerStartYm);
        }
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(dc.getWidth() / 2, ODOMETER_LABEL_Y, Graphics.FONT_XTINY, "ODOMETER", Graphics.TEXT_JUSTIFY_CENTER);
        dc.drawText(dc.getWidth() / 2, ODOMETER_SINCE_Y, Graphics.FONT_SYSTEM_TINY, _cachedOdoSinceText, Graphics.TEXT_JUSTIFY_CENTER);
        dc.drawText(dc.getWidth() / 2, ODOMETER_VALUE_Y, Graphics.FONT_NUMBER_MEDIUM, _cachedOdoText, Graphics.TEXT_JUSTIFY_CENTER);
        dc.drawText(dc.getWidth() / 2, ODOMETER_UNIT_Y, Graphics.FONT_XTINY, "km", Graphics.TEXT_JUSTIFY_CENTER);

        if (_isOdometerEditing) {
            dc.setColor(Graphics.COLOR_YELLOW, Graphics.COLOR_TRANSPARENT);
            dc.drawText(dc.getWidth() / 2, 24, Graphics.FONT_XTINY, "EDIT", Graphics.TEXT_JUSTIFY_CENTER);
        }
    }

    private function drawOdometerArcCaps(dc as Dc, cx, cy, radius, gaugeStart, usedStart, gaugeEnd) as Void {
        var capRadius = BATTERY_ARC_THICKNESS / 2;
        var startDeg = interpolateClockwise(BATTERY_GAUGE_START_DEG, BATTERY_GAUGE_END_DEG, gaugeStart);
        var usedDeg = interpolateClockwise(BATTERY_GAUGE_START_DEG, BATTERY_GAUGE_END_DEG, usedStart);
        var endDeg = interpolateClockwise(BATTERY_GAUGE_START_DEG, BATTERY_GAUGE_END_DEG, gaugeEnd);

        var pStartX = roundToInt(arcPointX(cx, radius, startDeg));
        var pStartY = roundToInt(arcPointY(cy, radius, startDeg));
        var pUsedX = roundToInt(arcPointX(cx, radius, usedDeg));
        var pUsedY = roundToInt(arcPointY(cy, radius, usedDeg));
        var pEndX = roundToInt(arcPointX(cx, radius, endDeg));
        var pEndY = roundToInt(arcPointY(cy, radius, endDeg));

        // Base arc end caps.
        dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_LT_GRAY);
        dc.fillCircle(pStartX, pStartY, capRadius);
        dc.fillCircle(pEndX, pEndY, capRadius);
        // Progress arc end cap.
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_WHITE);
        dc.fillCircle(pStartX, pStartY, capRadius);
        dc.fillCircle(pUsedX, pUsedY, capRadius);
    }

    private function drawRangePage(dc as Dc) as Void {
        var cx = dc.getWidth() / 2;
        updateRangeCacheIfNeeded();
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, 28, Graphics.FONT_SYSTEM_TINY, "EXPECTED RANGE", Graphics.TEXT_JUSTIFY_CENTER);

        drawRangeRow(dc, 64, Graphics.COLOR_GREEN, "Efficient", _cachedEfficientText);
        drawRangeRow(dc, 122, Graphics.COLOR_YELLOW, "Normal", _cachedNormalText);
        drawRangeRow(dc, 180, Graphics.COLOR_RED, "Aggressive", _cachedAggressiveText);
    }

    private function updateRangeCacheIfNeeded() as Void {
        if ((_cachedRangeBatteryPct == _batteryPercent) && (_cachedRangeOdoKm == _odometerKm) && (_cachedRangeCapKm == _odometerCapKm)) {
            return;
        }
        _cachedRangeBatteryPct = _batteryPercent;
        _cachedRangeOdoKm = _odometerKm;
        _cachedRangeCapKm = _odometerCapKm;
        _cachedEfficientText = computeRangeKm(RANGE_EFFICIENT_WH_PER_KM).format("%d") + RANGE_TEXT_SUFFIX;
        _cachedNormalText = computeRangeKm(RANGE_NORMAL_WH_PER_KM).format("%d") + RANGE_TEXT_SUFFIX;
        _cachedAggressiveText = computeRangeKm(RANGE_AGGRESSIVE_WH_PER_KM).format("%d") + RANGE_TEXT_SUFFIX;
    }

    private function clearRangeCache() as Void {
        _cachedRangeBatteryPct = -1;
        _cachedRangeOdoKm = -1;
        _cachedRangeCapKm = -1;
        _cachedEfficientText = "0 km";
        _cachedNormalText = "0 km";
        _cachedAggressiveText = "0 km";
    }

    private function ensureDialLabelCache() as Void {
        if (_cachedDialLabelDialMax == _dialMaxKmh) {
            return;
        }
        _cachedDialLabelDialMax = _dialMaxKmh;
        _cachedDialLabelTexts = [];
        for (var base = 0; base <= MAX_SPEED_KMH; base += 10) {
            var mapped = (base.toFloat() / MAX_SPEED_KMH.toFloat()) * _dialMaxKmh;
            _cachedDialLabelTexts.add(roundToInt(mapped).format("%d"));
        }
    }

    private function clearNonSpeedTransientMemory() as Void {
        // Keep speed page lean: drop non-speed assets/caches and lazy-load when needed again.
        clearRangeCache();
    }

    private function drawRangeRow(dc as Dc, y, color, modeText, rangeText) as Void {
        dc.setColor(color, color);
        dc.fillCircle(50, y + 6, 3);
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(dc.getWidth() / 2, y - 8, Graphics.FONT_SYSTEM_TINY, modeText, Graphics.TEXT_JUSTIFY_CENTER);
        dc.drawText(dc.getWidth() / 2, y + 14, Graphics.FONT_SYSTEM_TINY, rangeText, Graphics.TEXT_JUSTIFY_CENTER);
    }

    private function clampPercent(p) {
        if (p < 0.0f) {
            return 0.0f;
        }
        if (p > 100.0f) {
            return 100.0f;
        }
        return p;
    }

    private function getRemainingWh() {
        var p = clampPercent(_batteryPercent.toFloat());
        var pEffective = p - RANGE_SOC_RESERVE_PERCENT;
        if (pEffective < 0.0f) {
            pEffective = 0.0f;
        }
        return getEffectiveBatteryWh() * (pEffective / 100.0f);
    }

    private function getBatteryHealthFactorFromOdometer() {
        var odo = _odometerKm.toFloat();
        if (odo < 0.0f) {
            odo = 0.0f;
        }
        var cap = _odometerCapKm.toFloat();
        if (cap <= 0.0f) {
            cap = RANGE_BATTERY_EOL_KM;
        }
        var progress = odo / cap;
        if (progress > 1.0f) {
            progress = 1.0f;
        }
        var health = 1.0f - (RANGE_CAPACITY_LOSS * progress);
        if (health < RANGE_EOL_HEALTH_FACTOR) {
            return RANGE_EOL_HEALTH_FACTOR;
        }
        return health;
    }

    private function getEffectiveBatteryWh() {
        return RANGE_BATTERY_WH * getBatteryHealthFactorFromOdometer();
    }

    private function computeRangeKm(whPerKm) {
        if (whPerKm <= 0.0f) {
            return 0;
        }
        var km = getRemainingWh() / whPerKm;
        var rounded = roundToInt(km);
        if (rounded < 0) {
            return 0;
        }
        return rounded;
    }

    private function formatStartDateYm(value) {
        var ym = value.toNumber();
        var year = ym / 100;
        var month = ym % 100;
        if (year < 2000) { year = 2000; }
        if (year > 2035) { year = 2035; }
        if (month < 1) { month = 1; }
        if (month > 12) { month = 12; }
        return monthShortName(month) + " " + year.format("%d");
    }

    private function monthShortName(month) {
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

    private function drawBatteryArc(dc as Dc, cx, cy, radius, startT, endT, color, penWidth) as Void {
        drawSmoothArc(dc, cx, cy, radius, startT, endT, color, penWidth, BATTERY_ARC_SMOOTH_STEPS);
    }

    private function drawSmoothArc(dc as Dc, cx, cy, radius, startT, endT, color, penWidth, steps) as Void {
        if (endT <= startT) {
            return;
        }
        var d1 = interpolateClockwise(BATTERY_GAUGE_START_DEG, BATTERY_GAUGE_END_DEG, startT);
        var d2 = interpolateClockwise(BATTERY_GAUGE_START_DEG, BATTERY_GAUGE_END_DEG, endT);
        drawArcClockwise(dc, cx, cy, radius, d1, d2, penWidth, color);
    }

    private function clipBatteryArcEnds(dc as Dc, cx, cy, radius, startT, endT) as Void {
        var startDeg = interpolateClockwise(BATTERY_GAUGE_START_DEG, BATTERY_GAUGE_END_DEG, startT);
        var endDeg = interpolateClockwise(BATTERY_GAUGE_START_DEG, BATTERY_GAUGE_END_DEG, endT);
        // Cut rounded end caps on exact marker angles so tails terminate cleanly.
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_TRANSPARENT);
        drawTick(dc, cx, cy, radius + BATTERY_ARC_END_CUT_RADIUS_OFFSET, startDeg, BATTERY_ARC_END_CUT_LENGTH, BATTERY_ARC_END_CUT_WIDTH);
        drawTick(dc, cx, cy, radius + BATTERY_ARC_END_CUT_RADIUS_OFFSET, endDeg, BATTERY_ARC_END_CUT_LENGTH, BATTERY_ARC_END_CUT_WIDTH);
    }

    private function drawBatteryTicks(dc as Dc, cx, cy, radius) as Void {
        for (var v = 0; v <= 100; v += 10) {
            var isMajor = (v % 20) == 0;
            var len = isMajor ? BATTERY_GAUGE_TICK_LEN_MAJOR : BATTERY_GAUGE_TICK_LEN_MINOR;
            var thickness = isMajor ? BATTERY_GAUGE_TICK_THICKNESS : 2;
            var t = v.toFloat() / 100.0;
            var deg = interpolateClockwise(BATTERY_GAUGE_START_DEG, BATTERY_GAUGE_END_DEG, t);
            dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
            var tickRadius = radius + 1;
            // 50% is at 12 o'clock; nudge this minor tick outward to match the rim.
            if (v == 50) {
                tickRadius += BATTERY_TOP_MINOR_TICK_RADIUS_OFFSET;
                len += BATTERY_TOP_MINOR_TICK_EXTRA_LENGTH;
            }
            drawTick(dc, cx, cy, tickRadius, deg, len, thickness);
        }

        var eX = roundToInt(arcPointX(cx, radius - 36, BATTERY_GAUGE_START_DEG));
        var fX = roundToInt(arcPointX(cx, radius - 36, BATTERY_GAUGE_END_DEG));
        dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_TRANSPARENT);
        drawBoldText(dc, eX + 2, 148, Graphics.FONT_XTINY, "E");
        drawBoldText(dc, fX - 2, 148, Graphics.FONT_XTINY, "F");
    }

    private function drawBatteryNeedle(dc as Dc, cx, cy, percent) as Void {
        var t = percent / 100.0;
        var deg = interpolateClockwise(BATTERY_GAUGE_START_DEG, BATTERY_GAUGE_END_DEG, t);
        var rad = (deg * PI) / 180.0;
        var ux = Math.sin(rad);
        var uy = -Math.cos(rad);
        var tipX = arcPointX(cx, BATTERY_GAUGE_NEEDLE_LEN, deg);
        var tipY = arcPointY(cy, BATTERY_GAUGE_NEEDLE_LEN, deg);
        var baseX = cx - (ux * NEEDLE_TAIL_LENGTH);
        var baseY = cy - (uy * NEEDLE_TAIL_LENGTH);
        var x1 = roundToInt(baseX);
        var y1 = roundToInt(baseY);
        var x2 = roundToInt(tipX);
        var y2 = roundToInt(tipY);

        var halfInt = (NEEDLE_THICKNESS - 1) / 2;
        var outlineHalfInt = halfInt + NEEDLE_OUTLINE_EXTRA;

        // Larger base circle under needle.
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.fillCircle(cx, cy, BATTERY_CENTER_BASE_RADIUS + BATTERY_CENTER_BASE_STROKE);
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_WHITE);
        dc.fillCircle(cx, cy, BATTERY_CENTER_BASE_RADIUS);

        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_TRANSPARENT);
        drawNeedleBands(dc, x1, y1, x2, y2, outlineHalfInt);
        dc.fillCircle(x1, y1, outlineHalfInt);
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        drawNeedleBands(dc, x1, y1, x2, y2, halfInt);
        dc.fillCircle(x1, y1, halfInt);

        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.fillCircle(cx, cy, NEEDLE_CENTER_CAP_RADIUS + NEEDLE_CENTER_CAP_STROKE);
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_WHITE);
        dc.fillCircle(cx, cy, NEEDLE_CENTER_CAP_RADIUS);
    }

    private function batteryColorForPercent(percent) {
        if (percent <= 20.0) {
            return Graphics.COLOR_RED;
        } else if (percent <= 50.0) {
            return Graphics.COLOR_YELLOW;
        }
        return Graphics.COLOR_GREEN;
    }

    private function drawBoldText(dc as Dc, x, y, font, text) as Void {
        dc.drawText(x, y, font, text, Graphics.TEXT_JUSTIFY_CENTER);
        dc.drawText(x + 1, y, font, text, Graphics.TEXT_JUSTIFY_CENTER);
        dc.drawText(x, y + 1, font, text, Graphics.TEXT_JUSTIFY_CENTER);
    }

    private function formatSinceLastSet() {
        var nowSec = Time.now().value();
        var delta = nowSec - _batterySetAt;
        if (delta < 0) {
            delta = 0;
        }

        var sec = delta;
        var min = (sec / 60).toNumber();
        var hour = (min / 60).toNumber();
        var day = (hour / 24).toNumber();
        var week = (day / 7).toNumber();
        var year = (day / 365).toNumber();
        var minR = min - ((min / 60).toNumber() * 60);
        var hourR = hour - ((hour / 24).toNumber() * 24);
        var dayR = day - ((day / 7).toNumber() * 7);
        var weekR = week - ((week / 52).toNumber() * 52);

        if (sec < 60) {
            return "<1 min";
        } else if (sec < 3600) {
            return min.format("%d") + "m";
        } else if (sec < 86400) {
            return hour.format("%d") + "h " + minR.format("%d") + "m";
        } else if (sec < 604800) {
            return day.format("%d") + "d " + hourR.format("%d") + "h";
        } else if (sec < 31536000) {
            return week.format("%d") + "w " + dayR.format("%d") + "d";
        }
        return year.format("%d") + "y " + weekR.format("%d") + "w";
    }

    private function updateHubColor() as Void {
        var nowSec = Time.now().value();
        var nextState;
        if (_hasGpsFix) {
            nextState = :connected;
        } else if (_isGpsConnecting) {
            nextState = :searching;
        } else {
            nextState = :lost;
        }

        // Change color immediately on state transitions.
        if (nextState != _gpsState) {
            _gpsState = nextState;
            if (nextState == :connected) {
                _hubColor = Graphics.COLOR_GREEN;
                _connectedSince = nowSec;
            } else if (nextState == :searching) {
                _hubColor = Graphics.COLOR_YELLOW;
                _connectedSince = 0;
            } else {
                _hubColor = Graphics.COLOR_RED;
                _connectedSince = 0;
            }
            return;
        }

        // Keep connected timing valid even if callback ordering/state initialization was odd.
        if (_gpsState == :connected) {
            if (_connectedSince <= 0) {
                _connectedSince = nowSec;
                _hubColor = Graphics.COLOR_GREEN;
                return;
            }
            // If connection remains stable for 15 seconds, settle to white.
            if ((_hubColor != Graphics.COLOR_WHITE) && ((nowSec - _connectedSince) >= HUB_WHITE_AFTER_CONNECTED_SECONDS)) {
                _hubColor = Graphics.COLOR_WHITE;
            }
        }
    }

    private function maybeAdvanceHubToWhite() as Void {
        if ((_gpsState != :connected) || (_hubColor == Graphics.COLOR_WHITE) || (_connectedSince <= 0)) {
            return;
        }
        var nowSec = Time.now().value();
        if ((nowSec - _connectedSince) >= HUB_WHITE_AFTER_CONNECTED_SECONDS) {
            _hubColor = Graphics.COLOR_WHITE;
            return;
        }
        // Keep a lightweight refresh ticking only until we reach white, at most once per second.
        if (nowSec != _lastHubTickSecond) {
            _lastHubTickSecond = nowSec;
            WatchUi.requestUpdate();
        }
    }

    private function shouldKeepHubCountdownTicking() {
        return (_gpsState == :connected) && (_hubColor != Graphics.COLOR_WHITE) && (_connectedSince > 0);
    }

    private function shouldRefreshClockText() {
        var t = System.getClockTime();
        var minuteKey = (t.hour * 60) + t.min;
        return minuteKey != _cachedClockMinute;
    }

    private function interpolateClockwise(startDeg, endDeg, t) {
        var sweep = endDeg - startDeg;
        if (sweep < 0) {
            sweep += 360;
        }
        return startDeg.toFloat() + (sweep.toFloat() * t);
    }

    private function arcPointX(cx, radius, clockDeg) {
        var rad = (clockDeg * PI) / 180.0;
        return cx.toFloat() + (radius.toFloat() * Math.sin(rad));
    }

    private function arcPointY(cy, radius, clockDeg) {
        var rad = (clockDeg * PI) / 180.0;
        return cy.toFloat() - (radius.toFloat() * Math.cos(rad));
    }

    private function clockToDrawDeg(clockDeg) {
        var drawDeg = 90.0f - clockDeg.toFloat();
        while (drawDeg < 0.0f) {
            drawDeg += 360.0f;
        }
        while (drawDeg >= 360.0f) {
            drawDeg -= 360.0f;
        }
        return drawDeg;
    }

    private function drawArcClockwise(dc as Dc, cx, cy, radius, startClockDeg, endClockDeg, penWidth, color) as Void {
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(penWidth);
        dc.drawArc(
            cx,
            cy,
            radius,
            Graphics.ARC_CLOCKWISE,
            clockToDrawDeg(startClockDeg),
            clockToDrawDeg(endClockDeg)
        );
        dc.setPenWidth(1);
    }

    private function roundToInt(value) {
        if (value >= 0) {
            return (value + 0.5).toNumber();
        }
        return (value - 0.5).toNumber();
    }

    private function absFloat(value) {
        if (value < 0.0f) {
            return -value;
        }
        return value;
    }

}
