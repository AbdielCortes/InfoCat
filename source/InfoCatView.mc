import Toybox.Application;
import Toybox.ActivityMonitor;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;
import Toybox.System;
import Toybox.Time;
import Toybox.WatchUi;
import Toybox.Weather;

class InfoCatView extends WatchUi.WatchFace {
    private var faceWidth;
    private var faceHeight;
    private var background;
    private var pawPrints;
    private var stairs;
    private var heart;
    private var sun;
    private var moon;
    private var fire;
    private var distance;
    private var battery;
    private var notifications;

    function initialize() {
        WatchFace.initialize();
    }

    // Load your resources here
    function onLayout(dc as Dc) as Void {
        faceWidth = dc.getWidth();
        faceHeight = dc.getHeight();
        background = WatchUi.loadResource(Rez.Drawables.Cat);
        pawPrints = WatchUi.loadResource(Rez.Drawables.PawPrints);
        stairs = WatchUi.loadResource(Rez.Drawables.Stairs);
        heart = WatchUi.loadResource(Rez.Drawables.Heart);
        sun = WatchUi.loadResource(Rez.Drawables.Sun);
        moon = WatchUi.loadResource(Rez.Drawables.Moon);
        fire = WatchUi.loadResource(Rez.Drawables.Fire);
        distance = WatchUi.loadResource(Rez.Drawables.Distance);
        battery = WatchUi.loadResource(Rez.Drawables.Battery);
        notifications = WatchUi.loadResource(Rez.Drawables.Notifications);
        setLayout(Rez.Layouts.WatchFace(dc));
    }

    // Called when this View is brought to the foreground. Restore
    // the state of this View and prepare it to be shown. This includes
    // loading resources into memory.
    function onShow() as Void {
    }

    // Update the view
    function onUpdate(dc as Dc) as Void {
        View.onUpdate(dc);
        var activityInfo = ActivityMonitor.getInfo();

        drawBackground(dc);
        var topLeftDataType = getSelectedDataType("TopLeftDataType");
        if (topLeftDataType != 5) {
            drawTopLeftData(
                dc,
                GetData.getData(topLeftDataType, activityInfo),
                getDataIcon(topLeftDataType)
            );
        }
        var topMiddleDataType = getSelectedDataType("TopMiddleDataType");
        if (topMiddleDataType != 5) {
            drawTopMiddleData(
                dc,
                GetData.getData(topMiddleDataType, activityInfo),
                getDataIcon(topMiddleDataType)
            );
        }
        var topRightDataType = getSelectedDataType("TopRightDataType");
        if (topRightDataType != 5) {
            drawTopRightData(
                dc,
                GetData.getData(topRightDataType, activityInfo),
                getDataIcon(topRightDataType)
            );
        }
        drawTime(dc);
        var temperature = getSelectedTemperature();
        if (temperature != 2) {
            drawTemperature(dc, temperature);
        }
        if (isFieldEnabled("Date")) {
            drawDate(dc);
        }
        if (isFieldEnabled("ProgressBar")) {
            drawDaylightProgress(dc);
        }
    }

    private function isFieldEnabled(propertyKey as String) as Boolean {
        var setting = Application.Properties.getValue(propertyKey);
        if ((setting == null) || !(setting instanceof Lang.Boolean)) {
            return true;
        }

        return setting as Lang.Boolean;
    }

    private function getDataIcon(dataType as Number) as Graphics.BitmapType {
        if (dataType == 0) {
            return battery;
        } else if (dataType == 1) {
            return fire;
        } else if (dataType == 2) {
            return distance;
        } else if (dataType == 3) {
            return stairs;
        } else if (dataType == 4) {
            return heart;
        } else if (dataType == 6) {
            return notifications;
        } else if (dataType == 7) {
            return pawPrints;
        }

        return heart;
    }

    // Called when this View is removed from the screen. Save the
    // state of this View here. This includes freeing resources from
    // memory.
    function onHide() as Void {
    }

    // The user has just looked at their watch. Timers and animations may be started here.
    function onExitSleep() as Void {
    }

    // Terminate any active timers and prepare for slow updates.
    function onEnterSleep() as Void {
    }

    private function drawBackground(dc as Dc) as Void {
        dc.drawScaledBitmap(0, 0, faceWidth, faceHeight, background);
    }

    private function drawTopLeftData(
        dc as Dc,
        dataText as String,
        icon as Graphics.BitmapType
    ) as Void {
        var font = Graphics.FONT_XTINY;
        var iconX = faceWidth * 0.3;
        var iconSize = Graphics.getFontHeight(font);
        var textX = iconX + iconSize;
        var y = faceHeight * 0.04;

        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawScaledBitmap(iconX, y, iconSize, iconSize, icon);
        dc.drawText(textX, y, font, dataText, Graphics.TEXT_JUSTIFY_LEFT);
    }

    private function drawTopMiddleData(
        dc as Dc,
        dataText as String,
        icon as Graphics.BitmapType
    ) as Void {
        var font = Graphics.FONT_XTINY;
        var iconSize = Graphics.getFontHeight(font);
        var textWidth = dc.getTextDimensions(dataText, font)[0];
        var iconX = ((faceWidth - (iconSize + textWidth)) / 2) - (faceWidth * 0.003);
        var textX = iconX + iconSize;
        var y = faceHeight * 0.11;

        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawScaledBitmap(iconX, y, iconSize, iconSize, icon);
        dc.drawText(textX, y, font, dataText, Graphics.TEXT_JUSTIFY_LEFT);
    }

    private function drawTopRightData(
        dc as Dc,
        dataText as String,
        icon as Graphics.BitmapType
    ) as Void {
        var font = Graphics.FONT_XTINY;
        var iconX = faceWidth * 0.53;
        var iconSize = Graphics.getFontHeight(font);
        var textX = iconX + iconSize;
        var y = faceHeight * 0.04;

        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawScaledBitmap(iconX, y, iconSize, iconSize, icon);
        dc.drawText(textX, y, font, dataText, Graphics.TEXT_JUSTIFY_LEFT);
    }

    private function drawTime(dc as Dc) as Void {
        var clockTime = System.getClockTime();
        var hoursText = clockTime.hour.format("%02d");
        var minutesText = clockTime.min.format("%02d");

        var hourX = faceWidth * 0.3;
        var minuteX = faceWidth * 0.698;
        var y = faceHeight * 0.345;

        var font = Graphics.FONT_NUMBER_MEDIUM;
        if (Toybox.Graphics has :getVectorFont) {
            var vectorFont = Graphics.getVectorFont({:face => "RobotoCondensedBold", :size => faceHeight * 0.25});
            if (vectorFont != null) {
                font = vectorFont;
            }
        }

        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_TRANSPARENT);
        dc.drawText(hourX, y, font, hoursText, Graphics.TEXT_JUSTIFY_CENTER);
        dc.drawText(minuteX, y, font, minutesText, Graphics.TEXT_JUSTIFY_CENTER);
    }

    private function drawTemperature(dc as Dc, temperature as Number) as Void {
        var conditions = Weather.getCurrentConditions();
        var settings = System.getDeviceSettings();
        var temperatureText = "";

        if (conditions != null) {
            var temperatureValue;
            if (temperature == 1) {
                temperatureValue = conditions.feelsLikeTemperature;
            } else {
                temperatureValue = conditions.temperature;
            }

            if (temperatureValue != null) {
                var temperatureInDisplayUnits = temperatureValue.toFloat();
                // Regardless of the selected units, temperature is stored as Celsius.
                if (settings.temperatureUnits == System.UNIT_STATUTE) {
                    temperatureInDisplayUnits = (temperatureInDisplayUnits * 9.0 / 5.0) + 32.0;
                }
                temperatureText = temperatureInDisplayUnits.format("%.0f") + "°";
            }
        }

        var x = faceWidth * 0.51;
        var y = faceHeight * 0.63;

        var font = Graphics.FONT_TINY;
        if (Toybox.Graphics has :getVectorFont) {
            var vectorFont = Graphics.getVectorFont({:face => "RobotoCondensedBold", :size => faceHeight * 0.09});
            if (vectorFont != null) {
                font = vectorFont;
                y = faceHeight * 0.64;
            }
        }

        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x, y, font, temperatureText, Graphics.TEXT_JUSTIFY_CENTER);
    }

    private function drawDate(dc as Dc) as Void {
        var dateInfo = Time.Gregorian.info(Time.now(), Time.FORMAT_MEDIUM);
        var dayOfWeek = dateInfo.day_of_week.toLower();
        var dayOfMonth = dateInfo.day.toString();
        var font = Graphics.FONT_XTINY;
        var dayOfWeekWidth = dc.getTextDimensions(dayOfWeek, font)[0];
        var dayOfWeekX = (faceWidth / 2) - (dayOfWeekWidth / 2);
        var dayOfWeekY = faceHeight * 0.823;
        var dayOfMonthWidth = dc.getTextDimensions(dayOfMonth, font)[0];
        var dayOfMonthX = (faceWidth / 2) - (dayOfMonthWidth / 2);
        var dayOfMonthY = dayOfWeekY + (faceHeight * 0.054);

        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_TRANSPARENT);
        dc.drawText(dayOfWeekX, dayOfWeekY, font, dayOfWeek, Graphics.TEXT_JUSTIFY_LEFT);
        dc.drawText(dayOfMonthX, dayOfMonthY, font, dayOfMonth, Graphics.TEXT_JUSTIFY_LEFT);
    }

    private function drawRoundedArc(
        dc as Dc,
        centerX as Lang.Numeric,
        centerY as Lang.Numeric,
        radius as Lang.Numeric,
        startAngle as Lang.Numeric,
        endAngle as Lang.Numeric,
        color as Graphics.ColorType
    ) as Void {
        var lineWidth = 5;
        var capRadius = lineWidth / 2.0;
        var startRadians = startAngle * Math.PI / 180.0;
        var endRadians = endAngle * Math.PI / 180.0;

        dc.setPenWidth(lineWidth);
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.drawArc(centerX, centerY, radius, Graphics.ARC_COUNTER_CLOCKWISE, startAngle, endAngle);
        dc.fillCircle(centerX + radius * Math.cos(startRadians), centerY - radius * Math.sin(startRadians), capRadius);
        dc.fillCircle(centerX + radius * Math.cos(endRadians), centerY - radius * Math.sin(endRadians), capRadius);
    }

    private function drawDaylightProgress(dc as Dc) as Void {
        var conditions = Weather.getCurrentConditions();
        // if fetching conditions fails, then don't display anything
        if ((conditions == null) || (conditions.observationLocationPosition == null)) {
            return;
        }

        var now = Time.now();
        var location = conditions.observationLocationPosition;
        var sunrise = Weather.getSunrise(location, now);
        var sunset = Weather.getSunset(location, now);
        // if fetching sunrise or sunset fails, then don't display anything
        if ((sunrise == null) || (sunset == null) || (sunset.value() <= sunrise.value())) {
            return;
        }

        var progress = 0.0;
        if (now.value() >= sunset.value()) {
            progress = 1.0;
        } else if (now.value() > sunrise.value()) {
            progress = (now.value() - sunrise.value()).toFloat() /
                (sunset.value() - sunrise.value()).toFloat();
        }

        var startAngle = 245;
        var endAngle = 295;
        var offset = faceHeight * 0.02;
        var radius = (faceWidth / 2) - offset;
        var centerX = faceWidth / 2;
        var centerY = faceHeight - radius - offset;

        drawRoundedArc(dc, centerX, centerY, radius, startAngle, endAngle, Graphics.COLOR_DK_GRAY);

        if (progress > 0.0) {
            var progressEndAngle = Math.floor(startAngle + ((endAngle - startAngle) * progress));

            if (progressEndAngle > startAngle) {
                drawRoundedArc(dc, centerX, centerY, radius, startAngle, progressEndAngle, Graphics.COLOR_WHITE);
            }
        }

        var iconSize = Graphics.getFontHeight(Graphics.FONT_XTINY);
        var sunX = faceWidth * 0.22;
        var sunY = faceHeight * 0.86;
        var moonX = faceWidth * 0.7;
        var moonY = faceHeight * 0.865;

        dc.drawScaledBitmap(sunX, sunY, iconSize, iconSize, sun);
        dc.drawScaledBitmap(moonX, moonY, iconSize, iconSize, moon);
    }
}
