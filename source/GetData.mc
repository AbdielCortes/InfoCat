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

    function getBatteryPercentage() as String {
        var systemStats = System.getSystemStats();
        if (!(systemStats has :battery) || (systemStats.battery == null)) {
            return "--";
        }

        return systemStats.battery.format("%.0f") + "%";
    }

    function getCaloriesBurned(activityInfo as ActivityMonitor.Info) as String {
        var caloriesText = "--";

        if ((activityInfo has :calories) && (activityInfo.calories != null)) {
            caloriesText = formatActivityCount(activityInfo.calories);
        }

        return caloriesText;
    }

    function getDistanceTraveled(activityInfo as ActivityMonitor.Info) as String {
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

    function getFloorsClimbed(activityInfo as ActivityMonitor.Info) as String {
        var floorsText = "--";

        if ((activityInfo has :floorsClimbed) && (activityInfo.floorsClimbed != null)) {
            floorsText = formatActivityCount(activityInfo.floorsClimbed);
        }

        return floorsText;
    }

    function getHeartRate() as String {
        var activityInfo = Activity.getActivityInfo();
        var heartRateText = "--";

        if ((activityInfo has :currentHeartRate) && (activityInfo.currentHeartRate != null)) {
            heartRateText = activityInfo.currentHeartRate.toString();
        }

        return heartRateText;
    }

    function getNotificationCount() as String {
        var settings = System.getDeviceSettings();
        if (!(settings has :notificationCount) || (settings.notificationCount == null)) {
            return "--";
        }

        return settings.notificationCount.toString();
    }

    function getSteps(activityInfo as ActivityMonitor.Info) as String {
        var stepsText = "--";

        if ((activityInfo has :steps) && (activityInfo.steps != null)) {
            stepsText = formatActivityCount(activityInfo.steps);
        }

        return stepsText;
    }

    function getData(dataType as Number, activityInfo as ActivityMonitor.Info) as String {
        if (dataType == 0) {
            return getBatteryPercentage();
        } else if (dataType == 1) {
            return getCaloriesBurned(activityInfo);
        } else if (dataType == 2) {
            return getDistanceTraveled(activityInfo);
        } else if (dataType == 3) {
            return getFloorsClimbed(activityInfo);
        } else if (dataType == 4) {
            return getHeartRate();
        } else if (dataType == 5) {
            return ""; // data field off 
        }
        else if (dataType == 6) {
            return getNotificationCount();
        } else if (dataType == 7) {
            return getSteps(activityInfo);
        }

        return "--";
    }
}
