# CurseForge project text

Copy-paste material for the CurseForge project page. `logo.png` (512x512) is
the project avatar; `logo_icon.png` is the same at 64x64.

## Project name

Execute Range

## Summary (short field, under 250 characters)

Displays a button glow and an optional, configurable spell alert when the target is within "Execute" range. Supports Bartender4, Dominos and the default Blizzard bars.

## Game versions

- WoW Retail: every 12.1.x

# Description

Your execute spell's button glows when the target is in execute range, and an
optional spell alert is shown on screen.

## Supported spells

- **Warrior:** Execute
- **Hunter:** Kill Shot (Marksmanship) / Black Arrow
- **Monk:** Touch of Death
- **Death Knight:** Soul Reaper
- **Warlock:** Shadowburn / Drain Soul
- **Priest:** Shadow Word: Death
- **Mage:** Scorch

## Features

- Works with Bartender4, Dominos and the default Blizzard action bars.
- The spell alert is configurable: texture, position, color, scale and flips, with a preview.
- Optionally shows the alert while the spell is on cooldown.
- Buttons Blizzard already glows are left alone, so the glow is never doubled.

## Commands

- `/exrange`: open the settings.

## Known limitations

- Since Midnight, addons cannot read an enemy's health. Alerts for Shadow Word: Death, Drain Soul and Scorch are therefore shown by the game client itself, without the fade-in and sound.
- Paladin is not supported: since Midnight, Hammer of Wrath is an empowered Judgment during Avenging Wrath and has no execute condition.
