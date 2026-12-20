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

function getSelectedDataType(propertyKey as String) as Number {
    var setting = Application.Properties.getValue(propertyKey);
    if ((setting == null) || !(setting instanceof Lang.Number)) {
        if (propertyKey.equals("TopLeftDataType")) {
            return 4;
        } else if (propertyKey.equals("TopMiddleDataType")) {
            return 7;
        } else if (propertyKey.equals("TopRightDataType")) {
            return 3;
        }

        return 0;
    }

    return setting as Lang.Number;
}

function getSelectedTemperature() as Number {
    var setting = Application.Properties.getValue("Temperature");
    if ((setting == null) || !(setting instanceof Lang.Number)) {
        return 1;
    }

    return setting as Lang.Number;
}

function getTemperatureLabel(temperature as Number) {
    if (temperature == 0) {
        return Rez.Strings.ActualTemperature;
    } else if (temperature == 1) {
        return Rez.Strings.FeelsLike;
    } else if (temperature == 2) {
        return Rez.Strings.None;
    }

    return Rez.Strings.FeelsLike;
}

function isDataTypeProperty(propertyKey as String) as Boolean {
    return propertyKey.equals("TopLeftDataType") ||
        propertyKey.equals("TopMiddleDataType") ||
        propertyKey.equals("TopRightDataType");
}

function getDataTypeLabel(dataType as Number) {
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
        return Rez.Strings.None;
    } else if (dataType == 6) {
        return Rez.Strings.NotificationCount;
    } else if (dataType == 7) {
        return Rez.Strings.Steps;
    }

    return Rez.Strings.BatteryPercentage;
}

class InfoCatSettingsMenu extends WatchUi.Menu2 {
    private var temperatureItem as WatchUi.MenuItem;
    private var topLeftDataTypeItem as WatchUi.MenuItem;
    private var topMiddleDataTypeItem as WatchUi.MenuItem;
    private var topRightDataTypeItem as WatchUi.MenuItem;

    function initialize() {
        Menu2.initialize({:title => Rez.Strings.AppName});
        topLeftDataTypeItem = new MenuItem(
            Rez.Strings.TopLeftDataType,
            getDataTypeLabel(getSelectedDataType("TopLeftDataType")),
            "TopLeftDataType",
            {}
        );
        addItem(topLeftDataTypeItem);
        topMiddleDataTypeItem = new MenuItem(
            Rez.Strings.TopMiddleDataType,
            getDataTypeLabel(getSelectedDataType("TopMiddleDataType")),
            "TopMiddleDataType",
            {}
        );
        addItem(topMiddleDataTypeItem);
        topRightDataTypeItem = new MenuItem(
            Rez.Strings.TopRightDataType,
            getDataTypeLabel(getSelectedDataType("TopRightDataType")),
            "TopRightDataType",
            {}
        );
        addItem(topRightDataTypeItem);
        temperatureItem = new MenuItem(
            Rez.Strings.Temperature,
            getTemperatureLabel(getSelectedTemperature()),
            "Temperature",
            {}
        );
        addItem(temperatureItem);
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

    function setTemperatureLabel(temperature as Number) as Void {
        temperatureItem.setSubLabel(getTemperatureLabel(temperature));
    }

    function setDataTypeLabel(propertyKey as String, dataType as Number) as Void {
        var label = getDataTypeLabel(dataType);
        if (propertyKey.equals("TopLeftDataType")) {
            topLeftDataTypeItem.setSubLabel(label);
        } else if (propertyKey.equals("TopMiddleDataType")) {
            topMiddleDataTypeItem.setSubLabel(label);
        } else if (propertyKey.equals("TopRightDataType")) {
            topRightDataTypeItem.setSubLabel(label);
        }
    }

    private function getToggleLabel(propertyKey as String) {
        return isSettingEnabled(propertyKey) ? Rez.Strings.On : Rez.Strings.Off;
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
        if (isDataTypeProperty(propertyKey)) {
            var menu = new DataTypeMenu(getSelectedDataType(propertyKey));
            WatchUi.pushView(
                menu,
                new DataTypeMenuDelegate(settingsMenu, propertyKey),
                WatchUi.SLIDE_UP
            );
            return;
        } else if (propertyKey.equals("Temperature")) {
            var menu = new TemperatureMenu(getSelectedTemperature());
            WatchUi.pushView(
                menu,
                new TemperatureMenuDelegate(settingsMenu),
                WatchUi.SLIDE_UP
            );
            return;
        }

        var newValue = !isSettingEnabled(propertyKey);

        Application.Properties.setValue(propertyKey, newValue);
        item.setSubLabel(newValue ? Rez.Strings.On : Rez.Strings.Off);
    }
}

class DataTypeMenu extends WatchUi.Menu2 {
    function initialize(dataType as Number) {
        Menu2.initialize({:title => Rez.Strings.SelectMetric});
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
            Rez.Strings.None,
            dataType == 5 ? Rez.Strings.Selected : null,
            5,
            {}
        ));
        addItem(new MenuItem(
            Rez.Strings.NotificationCount,
            dataType == 6 ? Rez.Strings.Selected : null,
            6,
            {}
        ));
        addItem(new MenuItem(
            Rez.Strings.Steps,
            dataType == 7 ? Rez.Strings.Selected : null,
            7,
            {}
        ));
    }
}

class DataTypeMenuDelegate extends WatchUi.Menu2InputDelegate {
    private var settingsMenu as InfoCatSettingsMenu;
    private var propertyKey as String;

    function initialize(menu as InfoCatSettingsMenu, key as String) {
        settingsMenu = menu;
        propertyKey = key;
        Menu2InputDelegate.initialize();
    }

    function onSelect(item) {
        var dataType = item.getId() as Number;

        Application.Properties.setValue(propertyKey, dataType);
        WatchUi.requestUpdate();
        settingsMenu.setDataTypeLabel(propertyKey, dataType);
        WatchUi.popView(WatchUi.SLIDE_DOWN);
    }

    function onBack() as Void {
        WatchUi.popView(WatchUi.SLIDE_DOWN);
    }
}

class TemperatureMenu extends WatchUi.Menu2 {
    function initialize(temperature as Number) {
        Menu2.initialize({:title => Rez.Strings.Temperature});
        addItem(new MenuItem(
            Rez.Strings.ActualTemperature,
            temperature == 0 ? Rez.Strings.Selected : null,
            0,
            {}
        ));
        addItem(new MenuItem(
            Rez.Strings.FeelsLike,
            temperature == 1 ? Rez.Strings.Selected : null,
            1,
            {}
        ));
        addItem(new MenuItem(
            Rez.Strings.None,
            temperature == 2 ? Rez.Strings.Selected : null,
            2,
            {}
        ));
    }
}

class TemperatureMenuDelegate extends WatchUi.Menu2InputDelegate {
    private var settingsMenu as InfoCatSettingsMenu;

    function initialize(menu as InfoCatSettingsMenu) {
        settingsMenu = menu;
        Menu2InputDelegate.initialize();
    }

    function onSelect(item) {
        var temperature = item.getId() as Number;

        Application.Properties.setValue("Temperature", temperature);
        WatchUi.requestUpdate();
        settingsMenu.setTemperatureLabel(temperature);
        WatchUi.popView(WatchUi.SLIDE_DOWN);
    }

    function onBack() as Void {
        WatchUi.popView(WatchUi.SLIDE_DOWN);
    }
}
