import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;

function isSettingEnabled(propertyKey as String) as Boolean {
    var setting = Application.Properties.getValue(propertyKey);
    if ((setting == null) || !(setting instanceof Lang.Boolean)) {
        return true;
    }

    return setting as Lang.Boolean;
}

function getTopLeftDataType() as Number {
    var setting = Application.Properties.getValue("TopLeftDataType");
    if ((setting == null) || !(setting instanceof Lang.Number)) {
        return 0;
    }

    return setting as Lang.Number;
}

function getTopLeftDataTypeLabel(dataType as Number) {
    if (dataType == 0) {
        return Rez.Strings.BatteryPercentage;
    } else if (dataType == 1) {
        return Rez.Strings.CaloriesBurned;
    } else if (dataType == 2) {
        return Rez.Strings.DistanceTraveled;
    } else if (dataType == 3) {
        return Rez.Strings.FloorsClimbed;
    } else if (dataType == 4) {
        return Rez.Strings.HeartRate;
    } else if (dataType == 5) {
        return Rez.Strings.NotificationCount;
    } else if (dataType == 6) {
        return Rez.Strings.Steps;
    }

    return Rez.Strings.BatteryPercentage;
}

class InfoCatSettingsMenu extends WatchUi.Menu2 {
    private var temperatureTypeItem as WatchUi.MenuItem;
    private var topLeftDataTypeItem as WatchUi.MenuItem;

    function initialize() {
        Menu2.initialize({:title => Rez.Strings.AppName});
        addItem(new MenuItem(
            Rez.Strings.TopLeftData,
            getToggleLabel("TopLeftData"),
            "TopLeftData",
            {}
        ));
        topLeftDataTypeItem = new MenuItem(
            Rez.Strings.TopLeftDataType,
            getTopLeftDataTypeLabel(getTopLeftDataType()),
            "TopLeftDataType",
            {}
        );
        addItem(topLeftDataTypeItem);
        addItem(new MenuItem(
            Rez.Strings.TopMiddleData,
            getToggleLabel("TopMiddleData"),
            "TopMiddleData",
            {}
        ));
        addItem(new MenuItem(
            Rez.Strings.TopRightData,
            getToggleLabel("TopRightData"),
            "TopRightData",
            {}
        ));
        addItem(new MenuItem(
            Rez.Strings.Temperature,
            getToggleLabel("Temperature"),
            "Temperature",
            {}
        ));
        temperatureTypeItem = new MenuItem(
            Rez.Strings.TemperatureType,
            getTemperatureTypeLabel(),
            "FeelsLike",
            {}
        );
        addItem(temperatureTypeItem);
        addItem(new MenuItem(
            Rez.Strings.Date,
            getToggleLabel("Date"),
            "Date",
            {}
        ));
        addItem(new MenuItem(
            Rez.Strings.ProgressBar,
            getToggleLabel("ProgressBar"),
            "ProgressBar",
            {}
        ));
    }

    function setTemperatureTypeLabel(feelsLike as Boolean) as Void {
        temperatureTypeItem.setSubLabel(
            feelsLike ? Rez.Strings.FeelsLike : Rez.Strings.ActualTemperature
        );
    }

    function setTopLeftDataTypeLabel(dataType as Number) as Void {
        topLeftDataTypeItem.setSubLabel(getTopLeftDataTypeLabel(dataType));
    }

    private function getToggleLabel(propertyKey as String) {
        return isSettingEnabled(propertyKey) ? Rez.Strings.On : Rez.Strings.Off;
    }

    private function getTemperatureTypeLabel() {
        return isSettingEnabled("FeelsLike") ? Rez.Strings.FeelsLike : Rez.Strings.ActualTemperature;
    }
}

class InfoCatSettingsMenuDelegate extends WatchUi.Menu2InputDelegate {
    private var settingsMenu as InfoCatSettingsMenu;

    function initialize(menu as InfoCatSettingsMenu) {
        settingsMenu = menu;
        Menu2InputDelegate.initialize();
    }

    function onSelect(item) {
        var propertyKey = item.getId() as String;
        if (propertyKey.equals("TopLeftDataType")) {
            var menu = new TopLeftDataTypeMenu(getTopLeftDataType());
            WatchUi.pushView(
                menu,
                new TopLeftDataTypeMenuDelegate(settingsMenu),
                WatchUi.SLIDE_UP
            );
            return;
        } else if (propertyKey.equals("FeelsLike")) {
            var menu = new TemperatureTypeMenu(isSettingEnabled("FeelsLike"));
            WatchUi.pushView(
                menu,
                new TemperatureTypeMenuDelegate(settingsMenu),
                WatchUi.SLIDE_UP
            );
            return;
        }

        var newValue = !isSettingEnabled(propertyKey);

        Application.Properties.setValue(propertyKey, newValue);
        item.setSubLabel(newValue ? Rez.Strings.On : Rez.Strings.Off);
    }
}

class TopLeftDataTypeMenu extends WatchUi.Menu2 {
    function initialize(dataType as Number) {
        Menu2.initialize({:title => Rez.Strings.TopLeftDataType});
        addItem(new MenuItem(
            Rez.Strings.BatteryPercentage,
            dataType == 0 ? Rez.Strings.Selected : null,
            0,
            {}
        ));
        addItem(new MenuItem(
            Rez.Strings.CaloriesBurned,
            dataType == 1 ? Rez.Strings.Selected : null,
            1,
            {}
        ));
        addItem(new MenuItem(
            Rez.Strings.DistanceTraveled,
            dataType == 2 ? Rez.Strings.Selected : null,
            2,
            {}
        ));
        addItem(new MenuItem(
            Rez.Strings.FloorsClimbed,
            dataType == 3 ? Rez.Strings.Selected : null,
            3,
            {}
        ));
        addItem(new MenuItem(
            Rez.Strings.HeartRate,
            dataType == 4 ? Rez.Strings.Selected : null,
            4,
            {}
        ));
        addItem(new MenuItem(
            Rez.Strings.NotificationCount,
            dataType == 5 ? Rez.Strings.Selected : null,
            5,
            {}
        ));
        addItem(new MenuItem(
            Rez.Strings.Steps,
            dataType == 6 ? Rez.Strings.Selected : null,
            6,
            {}
        ));
    }
}

class TopLeftDataTypeMenuDelegate extends WatchUi.Menu2InputDelegate {
    private var settingsMenu as InfoCatSettingsMenu;

    function initialize(menu as InfoCatSettingsMenu) {
        settingsMenu = menu;
        Menu2InputDelegate.initialize();
    }

    function onSelect(item) {
        var dataType = item.getId() as Number;

        Application.Properties.setValue("TopLeftDataType", dataType);
        WatchUi.requestUpdate();
        settingsMenu.setTopLeftDataTypeLabel(dataType);
        WatchUi.popView(WatchUi.SLIDE_DOWN);
    }

    function onBack() as Void {
        WatchUi.popView(WatchUi.SLIDE_DOWN);
    }
}

class TemperatureTypeMenu extends WatchUi.Menu2 {
    function initialize(feelsLike as Boolean) {
        Menu2.initialize({:title => Rez.Strings.TemperatureType});
        addItem(new MenuItem(
            Rez.Strings.FeelsLike,
            feelsLike ? Rez.Strings.Selected : null,
            "FeelsLike",
            {}
        ));
        addItem(new MenuItem(
            Rez.Strings.ActualTemperature,
            feelsLike ? null : Rez.Strings.Selected,
            "ActualTemperature",
            {}
        ));
    }
}

class TemperatureTypeMenuDelegate extends WatchUi.Menu2InputDelegate {
    private var settingsMenu as InfoCatSettingsMenu;

    function initialize(menu as InfoCatSettingsMenu) {
        settingsMenu = menu;
        Menu2InputDelegate.initialize();
    }

    function onSelect(item) {
        var choice = item.getId() as String;
        var feelsLike = choice.equals("FeelsLike");

        Application.Properties.setValue("FeelsLike", feelsLike);
        WatchUi.requestUpdate();
        settingsMenu.setTemperatureTypeLabel(feelsLike);
        WatchUi.popView(WatchUi.SLIDE_DOWN);
    }

    function onBack() as Void {
        WatchUi.popView(WatchUi.SLIDE_DOWN);
    }
}
