# Gleam

**Personal resource display for World of Warcraft 3.3.5a (WotLK).**
Compact, glossy health and resource bars on your character, proc icons, combo points and Death Knight runes, all configured in one window with a live preview.

*English · [Русский](README.ru.md)*

<!--
  Screenshots: add images to a docs/ folder and reference them here, e.g.
  ![Gleam in game](docs/in-game.png)
  ![Settings window](docs/settings.png)
-->

## Features

- **Bars** – health, resource and a second resource bar (a druid's mana while shapeshifted). 20+ textures, borders, gloss and spark effects, text formats, "resource full" glint, display modes: always / only in combat / in combat or with a target.
- **Ready-made styles** – *Glass* (default) and *Carbon*, or build your own; every option stays available.
- **Procs** – up to 8 tracked buffs, shown as icons or bars, with timers, stack counters and a flash when a proc appears. Square, rounded or rectangular icons.
- **Combo points** – five animated styles (WoW Forever, WoW Retail, WoW Retail claws, WoW Rogue Blue, WoW Chi).
- **Death Knight runes** – six runes with spend and recharge animations; the recharge can sweep clockwise (arc with a spark) or fill from the bottom up. Two rune styles: Retail (skulls) or Classic (emblem icons for blood / frost / unholy); death runes are always the purple skull.
- **Everything on screen** – drag the bars where you want them, or fine-tune X / Y.
- **Share your style** – export / import a style as a short code.
- **English and Russian** interface, minimap button (can be hidden).

## Installation

1. Download the latest `Gleam-x.y.z.zip` from the [Releases](../../releases) page.
2. Extract the **`Gleam`** folder into `World of Warcraft\Interface\AddOns\`.
3. **Fully restart the game.** Image files added by an install or update are not picked up by `/reload`.
4. In game, type `/gleam` (or click the minimap button) to open the settings.

To update, replace the whole `Gleam` folder; your settings are kept.

## Usage

| Command | What it does |
| --- | --- |
| `/gleam` | Open / close the settings window. |

In the preview box, **Move on screen** lets you drag the bars to a new place. The settings are saved automatically per account (`WTF\Account\<ACCOUNT>\SavedVariables\Gleam.lua`).

A short welcome line is printed in chat at login; it can be turned off in **Profiles**.

## Compatibility

- Built for the **3.3.5a** client (interface `30300`).
- Optionally uses [LibSharedMedia-3.0](https://www.curseforge.com/wow/addons/libsharedmedia-3-0) if another addon provides it, to offer extra fonts and textures. No libraries are bundled.

## Support the project

Gleam is free. If you enjoy it, you can [buy the author a coffee](https://ko-fi.com/razered). There is also a button in the settings window. Thank you!

## Credits and licence

- Code: © 2026 Razered, released under the [MIT License](LICENSE).
- **Artwork note.** The Death Knight rune sprites, the smoke animation, the combo point animations and rune icons, the Devourer / Stagger bar textures and the "Retail" bar textures are derived from *World of Warcraft* game art © Blizzard Entertainment. They are **not** covered by the MIT licence and are included only for use inside the game client; they may be replaced with original artwork in a future release. *World of Warcraft* is a trademark of Blizzard Entertainment; this project is not affiliated with or endorsed by Blizzard.
- The remaining textures (Glass, Carbon, Marble, Bevel, Cloud, logo) were created for this addon.

## Contributing

Bug reports and ideas are welcome in [Issues](../../issues). Please include your Gleam version, what you expected and what happened; for visual problems a screenshot of the settings window helps.
