import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;

class InfoCatApp extends Application.AppBase {

    function initialize() {
        AppBase.initialize();
    }

    // onStart() is called on application start up
    function onStart(state as Dictionary?) as Void {
    }

    // onStop() is called when your application is exiting
    function onStop(state as Dictionary?) as Void {
    }

    function onSettingsChanged() as Void {
        WatchUi.requestUpdate();
    }

    function getSettingsView() {
        var settingsMenu = new InfoCatSettingsMenu();
        return [settingsMenu, new InfoCatSettingsMenuDelegate(settingsMenu)];
    }

    // Return the initial view of your application here
    function getInitialView() as [Views] or [Views, InputDelegates] {
        return [ new InfoCatView() ];
    }

}

function getApp() as InfoCatApp {
    return Application.getApp() as InfoCatApp;
}