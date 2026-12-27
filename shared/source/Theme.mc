import Toybox.Application;
import Toybox.Lang;

// Add a color: append to both arrays, in the same order.
module Theme {
    const NAMES = ["Ice", "Ember", "Lime", "Violet", "Rose"] as Array<String>;
    const ACCENTS = [0x19D3F3, 0xFF7A1A, 0xA6F03C, 0xA98BFF, 0xFF5C8A] as Array<Number>;

    function index() as Number {
        var value = Application.Properties.getValue("Theme");
        if (value instanceof Number && value >= 0 && value < ACCENTS.size()) {
            return value;
        }
        return 0;
    }

    function accent() as Number {
        return ACCENTS[index()];
    }

    // Blend two 0xRRGGBB colors; t = 0 gives a, t = 1 gives b.
    function mix(a as Number, b as Number, t as Float) as Number {
        var color = 0;
        for (var shift = 16; shift >= 0; shift -= 8) {
            var from = (a >> shift) & 0xFF;
            var to = (b >> shift) & 0xFF;
            color |= (from + ((to - from) * t).toNumber()) << shift;
        }
        return color;
    }
}
