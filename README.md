# garmin-venue-3

Watch faces and apps for the Garmin Venu 3 and 3S, written in Monkey C.

| Project | What it is |
|---|---|
| [apps/chelsea](apps/chelsea) | Chelsea's next games, last five results and the Premier League table |
| [watchfaces/peaks](watchfaces/peaks) | Mountains with the sun crossing by day and the moon by night |
| [watchfaces/waves](watchfaces/waves) | Three layers of sea that shift every minute |
| [watchfaces/sunset](watchfaces/sunset) | A striped retro sun |
| [watchfaces/moon](watchfaces/moon) | The current moon phase among stars |
| [watchfaces/bloom](watchfaces/bloom) | Twelve petals with the current hour lit |
| [watchfaces/dress](watchfaces/dress) | A classic analog dial |
| [watchfaces/pines](watchfaces/pines) | Pine trees under a small moon |
| [watchfaces/dunes](watchfaces/dunes) | Desert dunes with a low sun |
| [watchfaces/quiet](watchfaces/quiet) | Serif time with the date in color |
| [watchfaces/words](watchfaces/words) | The time spelled out |
| [watchfaces/fill](watchfaces/fill) | Digits that fill with color through the hour |
| [watchfaces/sentence](watchfaces/sentence) | The time and day as a sentence |
| [watchfaces/half](watchfaces/half) | A dial running off the left, digital time on the right |
| [watchfaces/caption](watchfaces/caption) | A clean dial with small digital time |
| [watchfaces/hour](watchfaces/hour) | Hands, with only the current hour as a number |
| [watchfaces/shadow](watchfaces/shadow) | Hands over large, dim digits |

`shared/` holds what every watch face uses: colors, on-watch settings, always-on mode, time and date.

## Setup

```bash
brew install libmtp openjdk
brew install --cask connectiq-sdk-manager
```

Open SDK Manager, sign in, then download the latest SDK and the **Venu 3** (or **Venu 3S**) device.

## Use

```bash
scripts/ciq build watchfaces/peaks    # compile into bin/
scripts/ciq run watchfaces/peaks      # open in the simulator
scripts/ciq install watchfaces/peaks  # copy to the watch over USB
```

Prefix with `DEVICE=venu3s` for the Venu 3S.

To install, plug the watch straight into the Mac, wait about 10 seconds and accept file transfer if it asks. Close other apps that use the watch, such as Garmin Express. If it isn't found, replug it and try again.

The first build creates `developer_key.der`, which signs your apps. Git ignores it. Back it up and keep it private.

## Customize a watch face

- On the watch: open the face's settings from the watch face list. Swipe to preview each color on the real face, tap to keep it.
- In code: colors are in `shared/source/Theme.mc`; each drawing is in the face's `source/FaceView.mc`.

## Chelsea app

Swipe up and down for the pages, tap to update. It needs the phone nearby with Garmin Connect running, and shows the last saved data without it.

The data comes from the service behind premierleague.com. It is not a documented public API, so it could change without notice. The watch rejects large replies (error -402), so games are fetched 15 at a time.

## Add a project

For a watch face, copy `watchfaces/sunset` (the simplest), then:

1. Give it a new `id` in `manifest.xml` (`uuidgen | tr -d - | tr A-F a-f`).
2. Change the name and default color in `resources/resources.xml`.
3. Draw it in `drawActive` in `source/FaceView.mc`.

For an app, copy `apps/chelsea` and give it a new `id`.
