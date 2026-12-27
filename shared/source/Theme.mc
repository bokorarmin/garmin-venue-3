import Toybox.Application;
import Toybox.Lang;

// Add a color: put it in both arrays, at the same position. The setting stores
// the color itself, so the order can change without affecting saved choices.
module Theme {
    const NAMES = [
        "Red", "Coral", "Ember", "Gold", "Sand", "Lime", "Forest", "Mint",
        "Ice", "Sky", "Royal", "Violet", "Lilac", "Magenta", "Rose", "Silver"
    ] as Array<String>;
    const ACCENTS = [
        0xFF3B30, 0xFF8A75, 0xFF7A1A, 0xFFC53D, 0xE3C9A0, 0xA6F03C, 0x2FA84F, 0x4DE8B0,
        0x19D3F3, 0x5AB0FF, 0x3D6BFF, 0xA98BFF, 0xD3A6FF, 0xFF3DCB, 0xFF5C8A, 0xC4CCD6
    ] as Array<Number>;

    function accent() as Number {
        var value = Application.Properties.getValue("Accent");
        return value instanceof Number ? value : ACCENTS[0];
    }

    function index() as Number {
        var position = ACCENTS.indexOf(accent());
        return position < 0 ? 0 : position;
    }

    function save(index as Number) as Void {
        Application.Properties.setValue("Accent", ACCENTS[index]);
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
