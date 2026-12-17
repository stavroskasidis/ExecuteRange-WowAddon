# Execute Range

Repository for the *Execute Range* World of Warcraft addon (retail and WoW
Forever):
https://www.curseforge.com/wow/addons/execute-range

```
src/             the addon folder (ExecuteRange.toc, Core, Settings, Libs, README, ...)
addon.json       addon name, version, CurseForge project id and flavors (with the game folder each deploys to)
build.ps1        copies src\ into build\ExecuteRange\ and zips it for CurseForge
deploy.ps1       builds and copies the addon into the installed game
publish.ps1      builds, writes the changelog and uploads the zip to CurseForge (run by CI)
CHANGELOG.md     release notes, one "## <version>" section per release
.github/         CI (master only): checks and builds every push, releases version bumps
build/           build output (git-ignored)
curseforge/      logo, screenshots and project-page text for CurseForge (make_images.ps1 renders the images)
```

See [src/README.md](src/README.md) for what the addon does.

## Building

```powershell
.\build.ps1
```

This produces

```
build\ExecuteRange\                    the addon folder
build\ExecuteRange-<version>.zip       the CurseForge upload
```

The zip has the addon folder as its root entry
(`ExecuteRange/ExecuteRange.toc`, ...), which is the layout CurseForge
requires. Editor files in `src/` (`.vscode`, `*.wowproj`, `*.wowsln`,
`*.user`) are left out.

## Versioning

The version is defined once, in [addon.json](addon.json). The `.toc` says
`## Version: @project-version@`, and the build replaces that placeholder
(in any `.toc`, `.lua` or `.md` file) with the version from `addon.json`,
which also names the zip.

`addon.json` also holds the addon folder name (`"name"`), the CurseForge
project id (the "Project ID" on the project's CurseForge page) and the
flavors (Retail and Forever), i.e. the game folders `deploy.ps1` copies the
build into. Every flavor gets the same build: one `.toc`, whose
`## Interface:` line lists each flavor's Interface version, and one zip.
`"gameDir"` is one folder name or a list of them; with a list, the addon is
deployed into each one that is installed.

## Releasing

Bump `"version"` in `addon.json`, add a `## <version>` section with the
release notes to [CHANGELOG.md](CHANGELOG.md) in the same commit, and push to
`master`. The CI workflow ([.github/workflows/build.yml](.github/workflows/build.yml))
then:

1. checks the Lua syntax (Lua 5.1) and that every file the `.toc` lists
   exists, and builds (this part runs on every push to `master`; the
   built addon folder is kept as the run's artifact);
2. because the push changed the version and `v<version>` is not tagged yet,
   runs `publish.ps1`, which builds the zip, writes the changelog and uploads
   the zip to CurseForge;
3. creates the GitHub release `v<version>` (which creates the tag) with the
   zip and the same notes.

Details:

- **Setup:** `curseforge.projectId` in `addon.json` and the repository secret
  `CURSEFORGE_API_TOKEN` (a CurseForge API token from
  https://authors.curseforge.com/#/settings/api-tokens). Without either,
  `publish.ps1` stops before uploading anything.
- **Changelog:** the `## <version>` section of `CHANGELOG.md`; without one,
  the commit subjects since the previous release (merges and bare "version
  bump" commits left out).
- **Game versions:** each `## Interface:` entry of the `.toc` is tagged with
  its own patch (120107 -> 12.1.7, 16001 -> 1.60.1) and with CurseForge's
  newest patch of that major.minor (CurseForge may list a patch before it is
  live). To pick them by hand, list CurseForge's version names in `addon.json`:
  `"curseforge": { "projectId": ..., "gameVersions": ["12.1.7", "1.60.1"] }`.
- **Release type:** a version whose suffix contains `alpha` or `beta`
  (`4.1.0-beta1`) goes to CurseForge as that type and is a pre-release on
  GitHub; any other version is a release.
- **Retrying:** a version is released once (its `v<version>` tag marks it).
  If a release job fails, fix the cause and use *Run workflow* on the Build
  workflow in the Actions tab: a manual run releases the current version if
  it is not tagged yet. If the CurseForge upload went through but the GitHub
  release failed, create the release by hand instead (a re-run would upload
  the file to CurseForge twice).

Locally, `.\publish.ps1 -DryRun` builds and prints the changelog (and, with
`$env:CURSEFORGE_API_TOKEN` set, the game versions it would tag) without
uploading.

## Deploying to the game

```powershell
.\deploy.ps1                 # build + deploy to every installed flavor
.\deploy.ps1 -Flavor Forever # just one
.\deploy.ps1 -Reset          # forget the stored WoW location and ask again
```

The first run asks for the WoW install folder (the one that contains
`_retail_` and `_forever_`) and stores it in `deploy.config.json`, which is
git-ignored. The script mirrors `build\ExecuteRange\` into the AddOns folder
of each installed flavor declared in `addon.json` (files
removed here are removed there too); it never touches anything outside the
addon folder. Type `/reload` in game afterwards.
