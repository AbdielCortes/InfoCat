import Toybox.Activity;
import Toybox.ActivityMonitor;
import Toybox.Lang;
import Toybox.Math;
import Toybox.System;

module GetData {
    function formatActivityCount(count as Number) as String {
        var countText = count.toString();
        if (count >= 100000) {
            countText = (count.toFloat() / 1000.0).format("%.0f") + "k";
        } else if (count >= 10000) {
            var tenthsOfThousands = Math.floor(count.toFloat() / 100.0);
            countText = (tenthsOfThousands / 10.0).format("%.1f") + "k";
        }

        return countText;
    }

    function getHeartRate() as String {
        var activityInfo = Activity.getActivityInfo();
        var heartRateText = "--";

        if ((activityInfo has :currentHeartRate) && (activityInfo.currentHeartRate != null)) {
            heartRateText = activityInfo.currentHeartRate.toString();
        }

        return heartRateText;
    }

    function getFloorsClimbed() as String {
        var activityInfo = ActivityMonitor.getInfo();
        var floorsText = "--";

        if ((activityInfo has :floorsClimbed) && (activityInfo.floorsClimbed != null)) {
            floorsText = formatActivityCount(activityInfo.floorsClimbed);
        }

        return floorsText;
    }

    function getSteps() as String {
        var activityInfo = ActivityMonitor.getInfo();
        var stepsText = "--";

        if ((activityInfo has :steps) && (activityInfo.steps != null)) {
            stepsText = formatActivityCount(activityInfo.steps);
        }

        return stepsText;
    }

    function getCaloriesBurned() as String {
        var activityInfo = ActivityMonitor.getInfo();
        var caloriesText = "--";

        if ((activityInfo has :calories) && (activityInfo.calories != null)) {
            caloriesText = formatActivityCount(activityInfo.calories);
        }

        return caloriesText;
    }

    function getDistanceTraveled() as String {
        var activityInfo = ActivityMonitor.getInfo();
        if (!(activityInfo has :distance) || (activityInfo.distance == null)) {
            return "--";
        }

        var settings = System.getDeviceSettings();
        var distance = activityInfo.distance.toFloat();
        if (settings.distanceUnits == System.UNIT_STATUTE) {
            return (distance / 160934.4).format("%.1f"); // Miles
        }

        return (distance / 100000.0).format("%.1f"); // Kilometers
    }

    function getBatteryPercentage() as String {
        return System.getSystemStats().battery.format("%.0f") + "%";
    }

    function getNotificationCount() as String {
        return System.getDeviceSettings().notificationCount.toString();
    }
}
