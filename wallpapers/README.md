# wallpapers

Drop wallpaper images here. `install.sh` on macOS will set the **first file alphabetically** as the desktop wallpaper across every screen.

Supported extensions: `.jpg`, `.jpeg`, `.png`, `.heic`, `.tiff`.

To name-order which one wins on a multi-image dir:

```
01-default.jpg
02-alt.jpg
```

## Setting manually

```bash
./macos/wallpaper.sh                    # picks first file in this dir
./macos/wallpaper.sh /path/to/img.jpg   # uses an explicit path
```

The script uses AppleScript via `osascript` and applies the wallpaper to every desktop, so it works on multi-monitor setups.

## Privacy

If you don't want to commit a wallpaper to the repo (e.g. it's a personal photo), `.gitignore` could be updated to ignore image files in this dir while keeping the README tracked. Default behaviour is to track whatever you drop in.
