# HexMenu

A seven-hexagon command menu for the Omarchy shell. Every action is two keys
away on the right-hand home row, and a fuzzy search reaches all of them at once.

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
  }
}
```

| Field | Meaning |
|---|---|
| `run` | Program and arguments, as a list. No shell is involved |
| `hypr` | A Hyprland dispatch expression |
| `open` | The layer to show; any new name makes a new layer |
| `search` | `true` starts the search |
| `label`, `icon` | Text and Nerd Font glyph; a new slot needs a label |
| `repeat` | `true` keeps the menu open and lets a held key repeat |
| `words` | Extra search terms |

The built-in layers are `root`, `windows`, `workspaces`, `apps`, `system`,
`capture` and `media`. `null` empties a slot. Entries with mistakes are skipped
and reported in the shell's log. The file can start any program you name in it,
so treat it like your Hyprland bindings.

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
omarchy plugin validate .
```

The interface is in English and Brazilian Portuguese; add a language with one
more file in `i18n/`.

## License

[MIT](LICENSE)
