# Marbell Ember for Tern

[Tern](https://stencil.so/tern) gets the same look as Ghostty: the glass plate, the
palette, Space Mono and the xonsh prompt. Tern has no shader hook, so the effects of
`ember-glass.glsl` are rebuilt in the theme's CSS.

## Install

Run the main `./install.sh` first. It sets up xonsh, Space Mono and omp's theme. Then:

```bash
./tern/install.sh
```

Then run **Reload settings** from Tern's palette (Ctrl+Shift+F5), or open a new window.
The theme loads by itself.

The installer does four things:

- copies `marbell-ember-glass.css` into Tern's `themes` folder
- installs the glass plate as a small plugin, `marbell-ember-plate`
- makes new shell panes start xonsh through `xonsh-launch`, if xonsh is installed
- merges `settings.json` into Tern's own settings

It keeps a numbered backup of each file it replaces. Settings it does not name stay as
they are. Run it again after a pull to update.

The theme builds on omp's Ember theme. Tern reads it from omp's themes folder. Without
omp, the installer puts a copy in Tern's `themes` folder.

## What the theme does

- **Halo.** The cursor glows coral and breathes slowly in place of a blink. The focused
  split glows faintly under its top edge.
- **Cursor trail.** A coral trail follows the cursor when it jumps. This is Tern's own
  `comet` trail.
- **Banked embers.** A window without focus cools and dims at once. It warms back in
  half a second.
- **Ignition.** A line of coral light sweeps down the window when it gets focus back.
- **Working.** The progress line, the pane glow and the tab's state breathe amber.
- **Blocked.** The waiting badges, the waiting card and the tab's state give two pink
  beats and rest.
- **Still when away.** Working and blocked hold steady while the window has no focus.
- **Menus.** Solid navy with a thin border and a deep shadow. Submenu arrows are coral.

## Settings

`settings.json` holds every key the installer sets. Edit it before you install to
change one. It sets:

- the theme, the Rail layout and the solid material
- Space Mono at 17 with 8% taller lines, and padding of 26 by 20
- no scrollbar
- a steady block cursor with the comet trail
- unfocused splits dimmed by 40
- `snap_text`
- a notification when an agent finishes its turn

## Limits

- Tern draws terminal text itself, so coral characters in the grid do not glow.
- Tern dims unfocused splits by 40 at most. Ghostty's Ember dims them a little more.
- Ghostty's `ctrl+shift+d`, `ctrl+shift+o` and `ctrl+shift+enter` keys are not carried
  over. They clash with Tern's own shortcuts.
- The theme styles Tern's own interface. A Tern release that renames its parts may need
  the theme updated. Built on Tern 0.9.58 on Linux.

## Undo

Each replaced file has a numbered backup beside it, such as `settings.json.~1~`. To
drop the look, pick another theme in Settings › Appearance and run
`tern plugin remove marbell-ember-plate`.
