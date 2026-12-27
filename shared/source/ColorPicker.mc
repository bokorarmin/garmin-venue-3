import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

// The settings screen: the real watch face, drawn in the color being tried.
class ColorPicker extends WatchUi.View {
    private var _face as FaceView;
    private var _index as Number;

    function initialize() {
        View.initialize();
        _face = new FaceView();
        _index = Theme.index();
    }

    function onLayout(dc as Dc) as Void {
        _face.onLayout(dc);
    }

    function onUpdate(dc as Dc) as Void {
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();
        dc.setAntiAlias(true);
        _face.drawActive(dc, Theme.ACCENTS[_index]);

        // Name of the color, between dots in the previous and next ones.
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_TRANSPARENT);
        dc.fillRoundedRectangle(_face.px(127), _face.px(374), _face.px(200), _face.px(58), _face.px(29));
        dc.setColor(0x59636F, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(_face.px(2));
        dc.drawRoundedRectangle(_face.px(127), _face.px(374), _face.px(200), _face.px(58), _face.px(29));
        _face.disc(dc, 153, 403, 9, Theme.ACCENTS[neighbor(-1)]);
        _face.disc(dc, 301, 403, 9, Theme.ACCENTS[neighbor(1)]);
        _face.label(dc, 393, 24, Theme.NAMES[_index], Graphics.COLOR_WHITE);
        _face.label(dc, 416, 17, "Tap to save", 0x9AA5B1);
    }

    function turn(step as Number) as Void {
        _index = neighbor(step);
        WatchUi.requestUpdate();
    }

    function save() as Void {
        Theme.save(_index);
    }

    private function neighbor(step as Number) as Number {
        var count = Theme.ACCENTS.size();
        return (_index + step + count) % count;
    }
}

// Swipe up or down to try colors, tap to keep one, go back to cancel.
class ColorPickerDelegate extends WatchUi.BehaviorDelegate {
    private var _picker as ColorPicker;

    function initialize(picker as ColorPicker) {
        BehaviorDelegate.initialize();
        _picker = picker;
    }

    function onNextPage() as Boolean {
        _picker.turn(1);
        return true;
    }

    function onPreviousPage() as Boolean {
        _picker.turn(-1);
        return true;
    }

    function onSelect() as Boolean {
        _picker.save();
        WatchUi.popView(WatchUi.SLIDE_IMMEDIATE);
        return true;
    }
}
