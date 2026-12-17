# CurseForge project text

Copy-paste material for the CurseForge project page. `logo.png` (512x512) is
the project avatar; `logo_icon.png` is the same at 64x64. Regenerate both, and
the composed screenshots, with `.\curseforge\make_images.ps1`.

## Project name

Execute Range

## Summary (short field, under 250 characters)

Know the moment your execute is ready: its button glows and an optional spell alert appears when the target is in execute range. For Retail and WoW Forever, with Bartender4, Dominos or the default action bars.

## Game versions

- WoW Retail: every 12.1.x
- WoW Forever: every 1.60.x

## Gallery

Upload the files in `screenshots\` in this order, with these titles:

1. `02-closeup.png`: "The button glows and a spell alert appears when the target is in execute range"
2. `03-default-alerts.png`: "The default spell alert of each supported class"
3. `01-hammer-of-wrath.png`: "Hammer of Wrath ready on WoW Forever"

`01-hammer-of-wrath.png` has the character name, chat and quest list blurred.
Never upload or commit a screenshot that still shows them.

# Description

**Know the moment your execute is ready.** When your target drops into execute
range, Execute Range makes the spell's button glow and shows a spell alert around
your character, so you never have to watch the health bar.

Works on **Retail** and **World of Warcraft: Forever**, with no setup: put the
spell on an action bar and fight.

## What you get

- **Button glow:** your execute lights up on your action bar with the game's own proc glow.
- **Spell alert:** a large on-screen effect in the style of Blizzard's proc alerts, with a default for each class. Turn it off if the glow is enough.
- **Make it yours:** choose from more than 70 textures and set their position, color, size and flips. A Preview button shows the result right away.
- **Your action bars:** works with Bartender4, Dominos and the default Blizzard bars.
- **No false alarms:** nothing shows while the spell is on cooldown, unless you want it to.
- **No double glow:** a button Blizzard already lights up is left alone.

## Supported spells

### Retail

- **Warrior:** Execute
- **Hunter:** Kill Shot (Marksmanship) / Black Arrow
- **Monk:** Touch of Death
- **Death Knight:** Soul Reaper
- **Warlock:** Shadowburn / Drain Soul
- **Priest:** Shadow Word: Death
- **Mage:** Scorch

### WoW Forever

- **Warrior:** Execute
- **Paladin:** Hammer of Wrath
- **Priest:** Shadow Word: Death, with the Early Demise talent
- **Warlock:** Shadow Bolt / Searing Pain, with the Decimation talent

Every rank of these spells is supported.

## Settings

Type `/exrange` to open the settings.

## Good to know

- **Some alerts appear without the fade-in and sound:** Shadow Word: Death, Drain Soul, Scorch, Shadow Bolt and Searing Pain can be cast at any health, and addons are no longer allowed to read an enemy's health. The game itself shows and hides these alerts for the addon.
- **No Paladin on Retail:** Hammer of Wrath has no execute condition there since Midnight.
