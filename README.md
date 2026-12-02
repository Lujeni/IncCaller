<p align="center">
  <img src="docs/avatar.png" alt="IncCaller" width="180">
</p>

<h1 align="center">IncCaller</h1>

<p align="center">
  <b>One-click INC calls for Arathi Basin and Darkspear Islands in WoW: Forever.</b><br>
  <i>Stop typing "inc gm 2" while you're getting hit.</i>
</p>

<p align="center">
  <img alt="WoW Forever" src="https://img.shields.io/badge/WoW-Forever%201.60-c41e3a">
  <img alt="Interface" src="https://img.shields.io/badge/interface-16001-informational">
  <img alt="Version" src="https://img.shields.io/badge/version-1.3.0-success">
  <img alt="Languages" src="https://img.shields.io/badge/calls-EN%20%7C%20FR-blueviolet">
  <img alt="License" src="https://img.shields.io/badge/license-MIT-lightgrey">
</p>

---

## What it does

IncCaller gives you a small window with **one line per base** and five buttons:

```
 [icon] GM     [ INC ] [ 2 ] [ 3+ ] [ URGENT ] [ SAFE ]
```

One click posts the call in battleground chat:

| Button | Message sent |
|---|---|
| **INC** | `[IncCaller] {skull} INC GM {skull}` |
| **2** | `[IncCaller] {skull} INC GM 2 {skull}` |
| **3+** | `[IncCaller] {skull} INC GM 3+ {skull}` |
| **URGENT** | `[IncCaller] {cross}{skull} URGENT GM !!! COME COME {cross}{skull}` |
| **SAFE** | `[IncCaller] {triangle} GM SAFE, all good {triangle}` |

After your call, the line lights up (orange → red → purple for urgent, green for safe) with a timer, so you remember what you called and when.

## Supported battlegrounds

| Battleground | Bases |
|---|---|
| **Arathi Basin** | ST (Stables) · GM (Gold Mine) · BS (Blacksmith) · LM (Lumber Mill) · FARM |
| **Darkspear Islands** | Cove · Tower · Camp · Ruins + a flag line (*we have it* / *they have it*) |

The window opens by itself when you enter one of these battlegrounds.

## Languages

Calls are in **English by default**. Click the **EN / FR** button in the window, or type `/inc lang fr`:

| English | Français |
|---|---|
| `INC GM 2` | `INC MINE 2` |
| `URGENT ST !!! COME COME` | `URGENT ECURIES !!! VENEZ VENEZ` |
| `LM SAFE, all good` | `SCIERIE SAFE, c'est bon` |

English abbreviations (ST, GM, BS, LM) can be turned off with `/inc abbr`.

## Installation

**CurseForge**: install *IncCaller* with the CurseForge app.

**By hand**: download the latest zip from [Releases](https://github.com/Lujeni/IncCaller/releases) and extract the `IncCaller` folder into:

```
World of Warcraft\_forever_\Interface\AddOns\
```

## Commands

| Command | Effect |
|---|---|
| `/inc` | Show / hide the window |
| `/inc lang en` · `/inc lang fr` | Call language |
| `/inc abbr` | Toggle English abbreviations |
| `/inc rw` | Post as raid warning (leader / assist only) |
| `/inc icons` | Toggle raid markers around calls |
| `/inc tag` | Toggle the `[IncCaller]` prefix |
| `/inc scale 1.2` | Window size |
| `/inc lock` | Lock the window |
| `/inc minimap` | Show / hide the minimap button |
| `/inc reset` | Reset position and size |
| `/inc test ab` · `/inc test di` · `/inc test off` | Show the window outside a battleground |

## How it works (and why buttons, not keybinds)

WoW: Forever uses the **Midnight addon restrictions**: during a PvP match, Blizzard blocks every chat message sent by addon code, even through the chat box.

IncCaller works around this the legit way: each button is a **secure action button** that runs a `/i …` macro. The game sends the message because *you* clicked, exactly like a macro you wrote yourself.

What this means in game:

- ✅ Buttons work in combat
- ⛔ The window can't open, close or move **during combat** (Blizzard rule for secure buttons); language or option changes apply when combat ends
- ⛔ Addons can't read battleground chat, so lines only light up for **your own** calls

## Project layout

```
IncCaller.toc          addon manifest
Data.lua               battlegrounds, bases, icons, EN/FR texts
Core.lua               zone detection, messages, slash commands
UI.lua                 window, secure buttons, minimap button
CHANGELOG.md
.pkgmeta               BigWigs packager config
.github/workflows/     CI: builds the zip, releases on tags
docs/                  avatar, CurseForge description
```

### Adding a battleground

Everything lives in `Data.lua`. Add an entry to `ns.BGS` with:

- `title` – display name per language
- `match` – words found in the instance name (lowercase)
- `mapIDs` – instance IDs, if known
- `nodes` – up to 5 bases: `key`, `en`, `fr`, optional `abbr`, `words` (used to recognise the base), `iconItem` (an item ID whose icon is shown), `x` / `y`
- `flag` – optional, adds the flag line

## Building & releasing

The zip is **never committed**: GitHub Actions builds it with the [BigWigs packager](https://github.com/BigWigsMods/packager), the same setup as *Details! Damage Meter*.

| Event | What CI does |
|---|---|
| Push on `main` | Builds the zip, available in the run's **Artifacts** (and uploaded to CurseForge as *alpha* once configured) |
| Tag `v1.2.1` | Builds the zip, creates a **GitHub Release** with it attached (and uploads to CurseForge as *release*) |
| Pull request | Builds only, uploads nothing |

To release a new version:

1. Bump `## Version` in `IncCaller.toc` and add a section to `CHANGELOG.md`.
2. Commit, then tag and push: `git tag v1.2.1 && git push --tags`.

CurseForge upload needs `## X-Curse-Project-ID: <id>` in `IncCaller.toc` and a repository secret named `CF_API_KEY`.

## Feedback

Darkspear Islands is brand new: if a base name or the battleground detection is wrong in your language, please [open an issue](https://github.com/Lujeni/IncCaller/issues).

## License

[MIT](LICENSE) © Lujeni
