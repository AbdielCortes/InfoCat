import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;

class InfoCatSettingsMenu extends WatchUi.Menu2 {
    private var temperatureTypeItem;

    function initialize() {
        Menu2.initialize({:title => Rez.Strings.AppName});
        addItem(new MenuItem(
            Rez.Strings.TopLeftData,
            getToggleLabel("TopLeftData"),
            "TopLeftData",
            {}
        ));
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

    private function getToggleLabel(propertyKey as String) {
        return isEnabled(propertyKey) ? Rez.Strings.On : Rez.Strings.Off;
    }

    private function getTemperatureTypeLabel() {
        return isEnabled("FeelsLike") ? Rez.Strings.FeelsLike : Rez.Strings.ActualTemperature;
    }

    private function isEnabled(propertyKey as String) as Boolean {
        var setting = Application.Properties.getValue(propertyKey);
        if ((setting == null) || !(setting instanceof Lang.Boolean)) {
            return true;
        }

        return setting as Lang.Boolean;
    }
}

class InfoCatSettingsMenuDelegate extends WatchUi.Menu2InputDelegate {
    private var settingsMenu as InfoCatSettingsMenu;

    function initialize(menu as InfoCatSettingsMenu) {
        settingsMenu = menu;
        Menu2InputDelegate.initialize();
    }

    private function isEnabled(propertyKey as String) as Boolean {
        var setting = Application.Properties.getValue(propertyKey);
        if ((setting == null) || !(setting instanceof Lang.Boolean)) {
            return true;
        }

        return setting as Lang.Boolean;
    }

    function onSelect(item) {
        var propertyKey = item.getId() as String;
        if (propertyKey.equals("FeelsLike")) {
            var menu = new TemperatureTypeMenu(isEnabled("FeelsLike"));
            WatchUi.pushView(
                menu,
                new TemperatureTypeMenuDelegate(settingsMenu),
                WatchUi.SLIDE_UP
            );
            return;
        }

        var setting = Application.Properties.getValue(propertyKey);
        var enabled = (setting == null) || !(setting instanceof Lang.Boolean) ||
            (setting as Lang.Boolean);
        var newValue = !enabled;

        Application.Properties.setValue(propertyKey, newValue);
        item.setSubLabel(newValue ? Rez.Strings.On : Rez.Strings.Off);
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
        settingsMenu.setTemperatureTypeLabel(feelsLike);
        WatchUi.popView(WatchUi.SLIDE_DOWN);
    }

    function onBack() as Void {
        WatchUi.popView(WatchUi.SLIDE_DOWN);
    }
}
