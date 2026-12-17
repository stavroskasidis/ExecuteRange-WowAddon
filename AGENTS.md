# AGENTS.md

Guidance for AI coding agents working in this repository.

## What this is

ExecuteRange is a World of Warcraft addon (retail and WoW Forever) written in Lua on the Ace3 framework. It glows the action-bar button of the player's class "execute" spell (Warrior Execute, Hunter Kill Shot/Black Arrow, Priest Shadow Word: Death, Warlock Drain Soul/Shadowburn, DK Soul Reaper, Monk Touch of Death, Mage Scorch; on Forever Warrior Execute, Paladin Hammer of Wrath and, with the right talent, Priest Shadow Word: Death and Warlock Shadow Bolt/Searing Pain) when the target is in execute range, and optionally shows a configurable full-screen spell-alert overlay. Supports Bartender4, Dominos and the default Blizzard bars. Published on CurseForge: https://www.curseforge.com/wow/addons/execute-range

Targets the live retail client (Midnight, 12.1) and WoW Forever (1.60, see "WoW Forever" below) with one build. Since 12.0 combat data is subject to **secret values** (see below); every design decision in `SpellAlertsHandler.lua` follows from that. Paladin is deliberately unsupported on retail since 4.0: Hammer of Wrath became a Judgment override during Avenging Wrath in 12.0.0 with no execute condition. Kill Shot is Marksmanship-only since 12.0.0.

## Development workflow

There is no automated test suite; the addon is plain Lua/XML loaded by the game client. The repo is set up like its sibling ForevermoreClassicUI:

```
src/                the addon folder (what ships, minus the editor files build.ps1 drops)
  README.md         user-facing description of the addon
addon.json          addon name, version (single source), the CurseForge project id ("curseforge") and the flavors
                    with the game folder(s) each deploys to ("gameDir", a name or a list): Retail -> _retail_, Forever -> _forever_
build.ps1           copies src\ into build\ExecuteRange\ (dropping .vscode, *.wowproj, *.wowsln, *.user),
                    replaces @project-version@ with the version and zips it as build\ExecuteRange-<version>.zip
                    (CurseForge layout: the addon folder is the zip's root entry); also runs on Linux in CI
build/              build output (git-ignored); what deploy.ps1 copies into the game and what gets uploaded
deploy.ps1          runs build.ps1 and mirrors build\ExecuteRange\ into <WoW>\<gameDir>\Interface\AddOns\ExecuteRange\
                    of every installed flavor (-Flavor X for one)
deploy.config.json  machine-specific WoW install path, asked for on first run (git-ignored, never commit; -Reset to change)
publish.ps1         build + changelog (build\CHANGELOG.md) + CurseForge upload (API token from CURSEFORGE_API_TOKEN;
                    -DryRun uploads nothing); run by CI
CHANGELOG.md        release notes, a "## <version>" section per release (else commit subjects)
.github/workflows/build.yml  CI, master only: Lua 5.1 syntax + .toc file list + build on every push; a push that
                    changes addon.json's version runs publish.ps1 and creates the GitHub release v<version>
curseforge/         project page material: description.md, logo.png, logo_icon.png, screenshots/ (names, chat and quest
                    list blurred, never add one that shows them); make_images.ps1 renders the logos and the composed
                    screenshots from image-src/*.html (headless Chrome / Edge); redo them when the spells or defaults change
```

- **Edit** files under `src/` only. `build/` and the copy inside the game folder are outputs; never edit them directly and never touch anything else in the game install.
- **Run:** `.\deploy.ps1` (PowerShell), then `/reload` in-game after each change. The addon cannot be tested outside the game client; check the Lua syntax before handing over, in-game verification is done by the user.
- **Docs:** keep every user-facing description in sync with the behaviour: `src/README.md`, the `## Notes` line of the `.toc` and `curseforge/description.md` (summary under 250 characters).
- **Debug:** `/exrange debug` toggles debug output (`ExecuteRange_Console:Debug`) to chat; `/exrange status` prints what `Evaluate()` sees for the current target (buttons, usable/known/overlayed per spell, whether health is secret). `/exrange` opens the settings panel. `ExecuteRange_Console:PrintTalentNodes()` dumps the current talent tree (node/entry/spell IDs).
- **API reference:** Blizzard's generated API docs (`Blizzard_APIDocumentationGenerated` in https://github.com/Gethe/wow-ui-source, branch `live`) are the source of truth for which functions exist and which return secrets (`SecretReturns`, `SecretWhen*`, `SecretArguments`). Check there before using a global; many pre-11.0 globals (`IsUsableSpell`, `GetSpellCooldown`, `GetSpellInfo`, `UnitBuff`, `IsAddOnLoaded`, `ActionButton_ShowOverlayGlow`, `InterfaceOptionsFrame_OpenToCategory`) are gone without compat shims.
- **Version:** lives only in `addon.json`, and a version bump pushed to `master` is a public release (see "Releasing to CurseForge"): only bump it when the user asks for a release. Never write a literal version into the `.toc` — it contains `## Version: @project-version@`, which `build.ps1` replaces (in `.toc`, `.lua` and `.md` files). For a new game patch update `## Interface` in `src/ExecuteRange.toc` (one entry per flavor: `120107, 16001`).
- `src/.vscode/settings.json` lists WoW globals for the Lua language server; add to it when using a new Blizzard global.
- `*.wowproj` / `*.wowsln` are legacy Visual Studio "WoW AddonStudio" project files; the real load order is the `.toc`. They are excluded from the build.
- Root `textures/` (gitignored) holds PNG previews of Blizzard's overlay textures for reference only; it is not shipped.
- Do not commit unless asked. Never commit `deploy.config.json`.

## Releasing to CurseForge

"Deploy" on its own means `.\deploy.ps1` (copy into the local game). When the user asks to *release*, *publish*, or *deploy to CurseForge* (or to "ship" / "push a new version"), the release is done by CI (details in the root `README.md`): a push to `master` that changes `"version"` in `addon.json` uploads the zip to CurseForge and creates the GitHub release `v<version>`. If it is unclear which of the two the user means, ask. A release request authorizes the commit and push below (and only those); it is public and cannot be taken back, so follow the steps in order:

1. **Check the tree.** `git fetch --tags origin`, then `git status`: be on `master`, not behind `origin/master`. Uncommitted changes: ask whether they belong in the release (commit them first, as their own commit) or stay out. Run a Lua 5.1 syntax check on every file under `src/` (some start with a UTF-8 BOM, which `luac5.1` rejects: strip it for the check, as CI does) and `.\publish.ps1 -DryRun`; stop and report on any failure.
2. **Pick the version.** The previous release is the newest `v*` tag (or, before the first tag, the version in `addon.json` of `origin/master`). Use the version the user named; otherwise bump the minor version for a feature and the patch version for fixes only. "beta" / "alpha" releases get `-beta1` / `-alpha1`. State the version you chose in the reply.
3. **Write the changelog.** Read the commits since the previous release and add a `## <version>` section at the top of the version list in `CHANGELOG.md`: one short bullet per player-visible change, in players' words, no internal refactors, file names or commit hashes.
4. **Commit and push.** Change `"version"` in `addon.json` and add the `CHANGELOG.md` section in one commit, message `Release <version>`, nothing else in it. `git push origin master`. Never create or push the `v<version>` tag yourself: the workflow skips a version that is already tagged, and the GitHub release creates the tag.
5. **Follow the run.** `gh run list --workflow build.yml --branch master --limit 1`, then `gh run watch <id> --exit-status`. Report the outcome: the CurseForge file and the GitHub release on success, the failing step's log on failure.
6. **If it failed:** fix the cause (never by bumping the version again) and re-run it on the user's go-ahead with `gh workflow run build.yml --ref master`, which releases the current version while it has no `v<version>` tag. If the CurseForge upload succeeded but the GitHub release step failed, do not re-run (it would upload a second time): create the release by hand (`gh release create v<version> build/ExecuteRange-<version>.zip --target <release commit> --notes-file build/CHANGELOG.md`, plus `--prerelease` for a beta / alpha, after a local `.\publish.ps1 -DryRun` on that commit).

The CI needs `curseforge.projectId` in `addon.json` and the repository secret `CURSEFORGE_API_TOKEN`; when either is missing the user has to provide it (never ask for the token in chat or put it in a file).

## Architecture

### Load order and globals

`ExecuteRange.toc` defines load order: `embeds.xml` (Ace3 libs) → `Init.lua` → `SpellActivationOverlay` → `Console` → `Constants` → `Settings` → `ButtonsResolver` → `SpellAlertsHandler` → `Core`.

`Init.lua` creates the AceAddon (`ExecuteRange_Core`, with AceConsole/AceEvent/AceTimer mixins) and declares every module as an empty global table (`ExecuteRange_Settings`, `ExecuteRange_ButtonsResolver`, …). Each file then fills in its own table and captures the others as `local` at the top ("dependencies" block). To add a module: declare its global in `Init.lua`, add the file to the `.toc` after everything it depends on.

Only the libs listed in `embeds.xml` are loaded; extra Ace3 libs in `Libs/` (AceHook, AceComm, …) are present but commented out.

### Runtime flow

1. `Core.lua:OnInitialize` — reads player class, creates the AceDB (`ExecuteRangeDB`, profile-scoped), seeds per-class defaults via `Settings:InitializeDb`, migrates pre-8.2 texture paths to file IDs, registers the AceConfig options table and `/exrange`. Unsupported classes get a stub options table and the addon is disabled.
2. `Core.lua:OnEnable` registers `UNIT_HEALTH` (target), `PLAYER_TARGET_CHANGED`, `SPELL_UPDATE_USABLE`, `SPELL_UPDATE_COOLDOWN` and `SPELL_ACTIVATION_OVERLAY_GLOW_SHOW/HIDE`. All funnel into `SpellAlertsHandler:ShowOrHideFlasher()`, which re-evaluates from scratch; a 0.2s AceTimer repeats it while an alert is up.
3. `SpellAlertsHandler:Evaluate` decides what to show (see below); `Show`/`Hide` apply it to the button glows and the overlay, `UpdateGates` refreshes the alpha gates.

### Secret values and the two detection modes

Since 12.0, `UnitHealth`/`UnitHealthPercent` on an enemy and cooldown data in combat return *secret values*: they can be stored and passed to a few widget APIs, but any comparison/arithmetic in addon code is an immediate Lua error. The addon therefore never inspects the target's health. `Constants.SPELLS` (keyed by spell ID) declares one of two modes per spell:

- **usable** (no `threshold`; Execute, Kill Shot/Black Arrow, Touch of Death, Soul Reaper, Shadowburn): the spell is only castable in execute range, and `C_Spell.IsSpellUsable()` is never secret, so the addon knows the answer and shows/hides outright (with the fade-in and sound). Spell overrides (Massacre, Black Arrow) are covered via `C_Spell.GetOverrideSpell`.
- **threshold** (`threshold = N`; Shadow Word: Death 20, Drain Soul 20, Scorch 30): the alert is shown (silently) whenever an attackable target exists, and its visibility is a *display* concern: `UnitHealthPercent("target", true, curve)` evaluates a step-like `C_CurveUtil` curve (1 at/below the threshold, else 0) and the result, possibly secret, goes straight into `Frame:SetAlpha`, which accepts secrets from addon code.

`C_SpellActivationOverlay.IsSpellOverlayed(spellId)` (Blizzard's own button glow, never secret) counts as "in range" for either mode (unless the spell is flagged `procGlow`), and buttons Blizzard already glows get no addon glow.

The cooldown check (`showOnCooldown` off) uses the same trick: `C_Spell.GetSpellCooldownDuration(id, true):EvaluateRemainingDuration(curve)` gives the alpha. The gates are nested frames so the alphas multiply: `ExecuteRangeAlertGateFrame` (health) > `.CooldownGate` (cooldown) > `ExecuteRangeSpellActivationOverlayFrame`; each button gets the same pair (`button.ExecuteRangeGlow` > `.Alert`, an `ActionButtonSpellAlertTemplate`). Never read alpha/health/cooldown values back and never branch on them; `Duration:HasSecretValues()` is the one safe way to ask "can I look at this".

### WoW Forever

Forever (Interface 16001, client 1.60.1, product `wowf`) runs the mainline client code with vanilla's spells: the APIs, secret-value rules, action buttons and overlay textures are retail's, only the spells differ. Blizzard's source is the `forever` branch of wow-ui-source; spell data is on wago.tools (`https://wago.tools/db2/<Table>/csv?build=1.60.1.<build>`). `Constants.IS_FOREVER` (from the Interface version) is the only flavor check and picks one of the two spell tables. They must stay separate because spell IDs overlap: 2948 (Scorch) and 17877 (Shadowburn) have no execute condition on Forever.

- Every rank is its own spell ID and an action button can hold any of them, so list all ranks (`AddRanks`).
- Spells only castable in execute range have `TargetAuraState` 2 (20% health) in the `SpellAuraRestrictions` table: Execute and Hammer of Wrath.
- `talent` names the talent that gives a spell its threshold (Early Demise, Decimation); without it there is no alert.
- `procGlow` marks a spell Blizzard may glow for an unrelated proc (Shadow Bolt with Nightfall), so that glow is not taken as "in execute range".

### Button discovery (`ButtonsResolver.lua`)

`GetAllButtons()` picks a strategy by loaded addon: Bartender4 → `LibActionButton-1.0:GetAllButtons()`; Dominos → `DominosActionButtonN` plus Blizzard bars; otherwise Blizzard bar globals (`ActionButtonN`, `MultiBar*ButtonN`). The result is cached in `ExecuteRange_ButtonsResolver.Buttons` on first use and never refreshed (the first use is delayed 1s after enable so bar addons have built their buttons). `GetButtonSpellId` also differs: Bartender buttons expose `:GetSpellId()`, others go through `GetActionInfo(button.action)` (spells, and macros that cast a spell). Buttons are matched against `Constants.SPELLS`.

### Spell alert overlay

`SpellActivationOverlay.lua/.xml` is a forked copy of Blizzard's `SpellActivationOverlay` (`Blizzard_FrameXML/SpellActivationOverlay.lua`), kept because Blizzard's version spammed hide-events since 9.0.1 and because ours takes string positions plus flips. `ExecuteRange_SpellActivationOverlay` is the mixin of two frames: `ExecuteRangeSpellActivationOverlayFrame` (live alert, under the gate frames) and `ExecuteRangeSpellActivationOverlayPreviewFrame` (settings "Preview": `FULLSCREEN_DIALOG` strata, never gated, auto-hidden by an AceTimer after 8s). Each frame has its own overlay pool. Overlays are keyed by a fake spell ID: `Constants.OVERLAY_ID` / `OVERLAY_PREVIEW_ID`.

### Settings model (`Settings.lua`)

Profile shape: `enabled`, `showSpellAlert`, `showOnCooldown`, and `alerts` — a list of `{texture, position, scale, red, green, blue, verticalFlip, horizontalFlip}` with at most one entry per position (`TOP/RIGHT/LEFT/BOTTOM/CENTER`). `GetOptionsTable()` builds one AceConfig group per position dynamically (`textureOptions<POSITION>`). `texture` is a Blizzard file data ID; `Constants.TEXTURE_FILE_IDS` maps the old path names to IDs and `Constants.TEXTURES` maps IDs to display names for the dropdown.

### Adding a spell/class

Touch, in order: `RETAIL_SPELLS` or `FOREVER_SPELLS` in `Constants.lua` (an entry per spell ID; give it a `threshold` only if the spell is castable at any health — check the current tooltip on Wowhead, "Only usable on enemies below X%" means no threshold) and that flavor's `VALID_SPELLS_NAMES_PER_CLASS`; a default alert in `Settings:InitializeDb` for a new class (`SUPPORTED_CLASSES` is derived from `SPELLS`); the `## Notes` line in the `.toc`, `src/README.md` and `curseforge/description.md`.
