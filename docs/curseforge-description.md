# IncCaller

**One-click INC calls for Arathi Basin and Darkspear Islands in WoW: Forever.**

Stop typing "inc gm 2" while you're being hit. IncCaller gives you one line per base with five buttons:

`INC` · `2` · `3+` · `URGENT` · `SAFE`

One click posts the call in battleground chat:

```
[IncCaller] {skull} INC GM 2 {skull}
[IncCaller] {cross}{skull} URGENT ST !!! COME COME {cross}{skull}
[IncCaller] {triangle} LM SAFE, all good {triangle}
```

## Features

- **Arathi Basin**: ST, GM, BS, LM, FARM (English abbreviations, can be turned off)
- **Darkspear Islands** (new Forever battleground): Cove, Tower, Camp, Ruins + a flag line ("We have the flag" / "They have the flag")
- **English by default, French supported**: EN/FR button in the window or `/inc lang fr`
- Each line lights up with a color and a timer after your call
- Opens automatically when you enter a supported battleground
- Minimap button, movable and scalable window

## Why buttons and not keybinds?

WoW: Forever uses the Midnight addon restrictions: **addons can't send chat messages during a PvP match**. IncCaller uses secure buttons that run a `/i` macro, so the game sends the message for you, just like a macro you wrote yourself.

Because of this Blizzard rule:
- the window can't open, close or move **during combat** (the buttons still work)
- addons can't read battleground chat, so lines only light up for **your own** calls

## Commands

| Command | Effect |
|---|---|
| `/inc` | Show / hide the window |
| `/inc lang en` / `/inc lang fr` | Call language |
| `/inc abbr` | Toggle English abbreviations (ST, GM, BS, LM) |
| `/inc rw` | Post in raid warning (leader / assist only) |
| `/inc icons` | Toggle raid markers around calls |
| `/inc tag` | Toggle the `[IncCaller]` prefix |
| `/inc scale 1.2` | Window size |
| `/inc lock` | Lock the window |
| `/inc minimap` | Show / hide the minimap button |
| `/inc reset` | Reset position and size |
| `/inc test ab` / `/inc test di` / `/inc test off` | Show the window outside a battleground |

## Feedback

Darkspear Islands is brand new: if a base name or the battleground detection is wrong in your language, please open an issue or leave a comment.

---

# IncCaller (Français)

**Les annonces INC en un clic pour le Bassin Arathi et les Îles Sombrelance dans WoW : Forever.**

Une ligne par base, cinq boutons : `INC` · `2` · `3+` · `URGENT` · `SAFE`. Un clic envoie l'annonce dans le chat du BG, en anglais par défaut ou en français (`/inc lang fr` ou bouton EN/FR).

- **Bassin Arathi** : ST, GM, BS, LM, FARM en anglais, ou ECURIES, MINE, FORGE, SCIERIE, FERME en français
- **Îles Sombrelance** : les 4 bases + une ligne pour le drapeau
- La ligne se colore avec un chrono après ton annonce

Comme Forever applique les restrictions de Midnight, les addons ne peuvent pas envoyer de messages pendant un match PvP. IncCaller passe donc par des boutons sécurisés qui jouent une macro `/i` : c'est le jeu qui envoie. La fenêtre ne peut pas s'ouvrir, se fermer ni bouger en combat, mais les boutons marchent.
