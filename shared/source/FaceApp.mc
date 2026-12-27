import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;

// Entry point for every face that uses shared/. Each face supplies FaceView.
class FaceApp extends Application.AppBase {
    function initialize() {
        AppBase.initialize();
    }

    function getInitialView() as [Views] or [Views, InputDelegates] {
        return [new FaceView()];
    }

    function getSettingsView() as [Views] or [Views, InputDelegates] or Null {
        var picker = new ColorPicker();
        return [picker, new ColorPickerDelegate(picker)];
    }
}
