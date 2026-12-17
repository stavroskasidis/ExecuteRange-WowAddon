# Changelog

Release notes shown on CurseForge and the GitHub release. When the version
in `addon.json` is bumped, add a `## <version>` section here in the same
commit; a version without a section here gets the list of its commit
messages instead (see `publish.ps1`).

## 4.0.0

- Rewritten for Midnight (12.1), where addons can no longer read an enemy's
  health: the glow and the spell alert work again within the new rules.
- Hunter: Black Arrow is supported, and Kill Shot is Marksmanship only, as
  in the game.
- Paladin is no longer supported: Hammer of Wrath has no execute condition
  since Midnight.
- Shadow Word: Death, Drain Soul and Scorch alerts appear without the fade-in
  and sound, a limit of the new rules.
