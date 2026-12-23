# rectangle

Shortcuts and settings for [Rectangle](https://rectangleapp.com/). Copy this file, do not stow it:
Rectangle imports it once at launch and then renames it, and newer versions refuse symlinks.

## Install

```sh
mkdir -p ~/Library/Application\ Support/Rectangle
cp ~/.dotfiles/rectangle/RectangleConfig.json ~/Library/Application\ Support/Rectangle/
```

Then restart Rectangle. Importing replaces all existing Rectangle shortcuts.

To save changes back: Rectangle Settings, export, and overwrite `RectangleConfig.json` here.
