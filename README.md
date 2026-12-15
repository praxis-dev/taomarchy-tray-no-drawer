# taomarchy-tray-no-drawer

Omarchy's tray keeps its icons in a drawer: an arrow on the bar, and the icons
slide out when the pointer is over it, pushing the other widgets aside. This
tweak replaces the tray with a copy that has no drawer.

- Every tray icon is on the bar at all times. There is no arrow and nothing
  grows or shrinks on hover.
- Only when the right side of the bar would run into the widgets around the
  clock do the icons that do not fit leave the bar. An arrow pointing down
  appears in their place; a click on it opens them in a popup under the bar.
  A right click on that arrow opens Omarchy's list for hiding and pinning
  icons.
- Widgets placed in the tray (the `tray` section of `shell.json`) stay on the
  bar too.
- On a bar at the left or right edge all icons are always shown; nothing is
  moved to a popup there.
- Without the arrow there is no way to open the hide and pin list. To hide an
  icon, add its id to `hidden` on the tray's entry in `shell.json`.

## How it works

The copy is not stored here. `rebuild` makes it from the widget packaged with
Omarchy: `patch.py` replaces a few pieces of `Tray.qml` and adds `overflow.qml`
(which icons fit) and `popup.qml` (the popup), and the result goes to
`~/.config/omarchy/plugins/<user>.tray`. A post-update hook runs `rebuild` at
the end of every `omarchy update`, so the copy always carries the current
Omarchy code.

The bar does not tell a widget how much room it has. The tray finds two
sections of the bar by itself, the one it sits in and `centerEnd`, and
measures the space between them. If it cannot find them, it hides nothing.

If an update changes one of the replaced pieces, the rebuild fails with a
desktop notification and the previous copy stays in use. Fix `patch.py` and
run `./rebuild`.

After `./rebuild` changed a copy that is already on the bar, restart the
shell: `omarchy restart shell`.

## Install

```
git clone https://github.com/praxis-dev/taomarchy-tray-no-drawer ~/.local/share/taomarchy-tray-no-drawer
cd ~/.local/share/taomarchy-tray-no-drawer
./install.sh
```

It installs the hook (`~/.config/omarchy/hooks/post-update.d/tray-no-drawer`),
builds the widget and switches `~/.config/omarchy/shell.json` from
`omarchy.tray` to the copy.

## Remove

Put `omarchy.tray` back in `shell.json`, delete the hook and the `<user>.tray`
folder in `~/.config/omarchy/plugins`.
