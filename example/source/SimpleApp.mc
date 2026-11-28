import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;

// The entry point named in manifest.xml. A watch face app only has to return its view.
class SimpleApp extends Application.AppBase {
    function initialize() {
        AppBase.initialize();
    }

    function getInitialView() as [WatchUi.Views] or [WatchUi.Views, WatchUi.InputDelegates] {
        return [new SimpleView()];
    }
}
