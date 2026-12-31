# HexMenu

A seven-hexagon command menu for the Omarchy shell. Every action is two keys
away on the right-hand home row, and a fuzzy search reaches all of them at once.
*System > Click* opens a grid for clicking anywhere on the screen without a mouse.

![HexMenu's root layer beside a search for "vol"](preview.png)

## Install

```bash
omarchy plugin add https://github.com/RandintN/omarchy-hexmenu.git --enable
```

Then bind a key in `~/.config/hypr/bindings.lua`. The plugin never edits your
bindings itself. To open it by tapping `Super` alone:

```lua
o.rebind("SUPER + Super_L", "HexMenu", "omarchy-shell shell toggle robson.hexmenu", { release = true })
```

## Keys

The seven tiles sit where their keys do: `K` in the center, and `I` `O` `L`
`.` `,` `J` around it.

| Key | Action |
|---|---|
| `K` `I` `O` `L` `.` `,` `J` | Run the tile, or open its submenu |
| `/` or `Space` | Search every submenu |
| `BackSpace` | Back one layer |
| `Esc` or `Super` | Close |

While searching:

| Key | Action |
|---|---|
| Type | Narrow the matches; accents are ignored and letters may be skipped |
| `Tab`, `Shift+Tab`, arrows | Choose a match |
| `Enter` | Run it |
| `Esc` | Back to the menu |

With the mouse, left click runs a tile, right click goes back, and a click
beside the tiles closes the menu. Volume, brightness, media and next/previous
actions keep the menu open so they can be repeated.

## Clicking without a mouse

*Click*, under *System*, covers the screen with a grid of four quarters. Each
key keeps one quarter and moves the pointer to its middle; the labels show two
keys ahead. After six keys, or sooner on a small screen, the area is small
enough and it clicks by itself. The grid turns to the theme's urgent color when
the next quarter will click.

| Key | Action |
|---|---|
| `H` `J` `K` `L` | Top left, top right, bottom left, bottom right |
| `Shift` or `Ctrl` + quarter | Right or left click there at once |
| Arrows | Adjust by 10 px, or 2 px with `Shift`; hold to repeat |
| `Space` | Left click |
| `Enter`, `M` | Right click, middle click |
| `V` | Mark where a drag starts; then pick where it ends and press `V` or `Space` |
| `Tab` | Leave the pointer there without clicking |
| `BackSpace`, `R` | Undo one quarter, start over |
| `Esc` or `Super` | Cancel and put the pointer back |

To open the grid with a key of its own:

```lua
o.bind("SUPER + SEMICOLON", "Click without a mouse", [[omarchy-shell shell toggle robson.hexmenu '{"mode":"grid"}']])
```

![The grid at its first step](grid.png)

It works on the focused monitor. Dragging uses Omarchy's own
`omarchy agent computer drag`.

## Your own actions

Put them in `~/.config/omarchy/hexmenu.json`, which the plugin only reads. Each
entry replaces one slot, and whatever it leaves out (label, icon, repeat) stays
as it was. The file is applied as soon as it is saved.

```json
{
  "menu": {
    "root": {
      "J": { "label": "Work", "icon": "󰃖", "open": "work" }
    },
    "work": {
      "K": { "label": "Mail", "icon": "󰇮", "run": ["omarchy-launch-webapp", "https://mail.example.com"] },
      "I": { "label": "Center", "icon": "󰘖", "hypr": "hl.dsp.window.center()" }
    },
    "media": { "J": null }
  },
  "grid": { "nudge": 5 }
}
```

| Field | Meaning |
|---|---|
| `run` | Program and arguments, as a list. No shell is involved |
| `hypr` | A Hyprland dispatch expression |
| `open` | The layer to show; any new name makes a new layer |
| `search` | `true` starts the search |
| `grid` | `true` starts the pointer grid |
| `label`, `icon` | Text and Nerd Font glyph; a new slot needs a label |
| `repeat` | `true` keeps the menu open and lets a held key repeat |
| `words` | Extra search terms |

The built-in layers are `root`, `windows`, `workspaces`, `apps`, `system`,
`capture` and `media`. `null` empties a slot. Entries with mistakes are skipped
and reported in the shell's log, and a file over 256 KiB is ignored. The file can start any program you name in it,
so treat it like your Hyprland bindings.

The optional `grid` object adjusts the pointer grid:

| Field | Default | Meaning |
|---|---|---|
| `cells` | `"HJKL"` | Keys for the four quarters; `M`, `V` and `R` are taken |
| `nudge` | `10` | Pixels per arrow key |
| `autoClick` | `24` | Click by itself once the area is this many pixels high or wide; `0` turns it off |
| `maxDepth` | `6` | Click by itself after this many quarters; `0` turns it off |

## Dependencies

Everything the default menu uses comes with Omarchy, except `playerctl` for the
play, next and previous actions. Tiles whose program is not installed are
dimmed and left out of the search. *Split* works in the dwindle layout only and
is dimmed in others.

The plugin makes no network requests and stores nothing.

## Remove

```bash
omarchy plugin remove robson.hexmenu
```

Then delete the binding from `~/.config/hypr/bindings.lua`, and
`~/.config/omarchy/hexmenu.json` if you made one.

## Development

```bash
node tests/menu.test.cjs
node tests/grid.test.cjs
tests/lint.sh
tests/load.sh
omarchy plugin validate .
```

`lint.sh` runs Qt's `qmllint`; `load.sh` opens the whole plugin off screen, in a
Quickshell of its own. Both need Omarchy.

The interface is in English and Brazilian Portuguese; add a language with one
more file in `i18n/`.

## License

[MIT](LICENSE). Made by [Robson Cassiano](https://eu.robsoncassiano.software/).
