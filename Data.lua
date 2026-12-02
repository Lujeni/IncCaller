-- IncCaller - données des champs de bataille et textes
local ADDON, ns = ...

-- x / y = position sur la carte du BG (0..1), sert à placer les boutons
-- et à trouver la base la plus proche si la sous-zone n'est pas reconnue.
-- iconItem = objet du jeu dont on reprend l'icône (les chemins de fichiers ne marchent pas dans Forever).
-- abbr = abréviation anglaise utilisée dans les annonces (option /inc abbr).
-- words = mots-clés reconnus dans la sous-zone ou dans le chat des autres joueurs.
ns.BGS = {
  AB = {
    title = { fr = "Bassin Arathi", en = "Arathi Basin" },
    match = { "arathi" },
    mapIDs = { [529] = true },
    nodes = {
      { iconItem = 2411, key = "ST", fr = "ECURIES", en = "STABLES",     abbr = "ST",   words = { "écurie", "ecurie", "ecu", "stable", "st" }, x = 0.37, y = 0.29 },
      { iconItem = 2776, key = "MI", fr = "MINE",    en = "GOLD MINE",   abbr = "GM",   words = { "mine", "gm", "gold" },                              x = 0.57, y = 0.31 },
      { iconItem = 5956, key = "BS", fr = "FORGE",   en = "BLACKSMITH",  abbr = "BS", words = { "forge", "blacksmith", "bs" },               x = 0.46, y = 0.45 },
      { iconItem = 4470, key = "LM", fr = "SCIERIE", en = "LUMBER MILL", abbr = "LM", words = { "scierie", "lumber", "lm" },                 x = 0.40, y = 0.56 },
      { iconItem = 4540, key = "FA", fr = "FERME",   en = "FARM",        abbr = "FARM", words = { "ferme", "farm" },                           x = 0.56, y = 0.60 },
    },
  },
  DI = {
    title = { fr = "Îles Sombrelance", en = "Darkspear Islands" },
    match = { "darkspear", "sombrelance" },
    mapIDs = {},
    flag = { x = 0.511, y = 0.524, iconItem = 2589 },
    nodes = {
      { iconItem = 6256, key = "SC", fr = "CRIQUE", en = "COVE",  words = { "crique", "shipwreck", "cove", "naufrag" }, x = 0.415, y = 0.434 },
      { iconItem = 4371, key = "AT", fr = "TOUR",   en = "TOWER", words = { "tour", "tower" },                          x = 0.616, y = 0.452 },
      { iconItem = 4471, key = "CA", fr = "CAMP",   en = "CAMP",  words = { "camp" },                                   x = 0.421, y = 0.624 },
      { iconItem = 2836, key = "RU", fr = "RUINES", en = "RUINS", words = { "ruine", "ruin" },                          x = 0.612, y = 0.621 },
    },
  },
}

ns.L = {
  fr = {
    inc1    = "INC %s",
    inc2    = "INC %s 2",
    inc3    = "INC %s 3+",
    urgent  = "URGENT %s !!! VENEZ VENEZ",
    clear   = "%s SAFE, c'est bon",
    flagUs  = "On a le DRAPEAU ! Escortez le porteur",
    flagThem= "Ils ont le DRAPEAU ! Tuez le porteur",
    menuInc = "INC", menuUrg = "URGENT", menuOk = "SAFE",
    flagBtn = "DRAPEAU", flagUsBtn = "Nous", flagThemBtn = "Eux",
    noNode  = "Aucune base détectée à proximité.",
    unknownBG = "BG non reconnu : %s (id %s). Utilise /inc test ab ou /inc test di.",
    afterCombat = "Changement appliqué à la sortie du combat (Blizzard bloque ces boutons en combat).",
    pressEnter = "En BG, Blizzard bloque l'envoi automatique : le message est prêt dans la barre de chat, appuie sur |cffffff00Entrée|r pour l'envoyer.",
    tipNode = "INC / 2 / 3+ / URGENT / SAFE : envoie l'annonce dans le chat du BG.\nLa fenêtre ne peut pas s'ouvrir, se fermer ni bouger pendant un combat.",
    notInBG = "Pas dans un BG géré. Pour voir la fenêtre : /inc test ab ou /inc test di",
    tipMini = "IncCaller\nClic : afficher / cacher\nGlisser : déplacer",
  },
  en = {
    inc1    = "INC %s",
    inc2    = "INC %s 2",
    inc3    = "INC %s 3+",
    urgent  = "URGENT %s !!! COME COME",
    clear   = "%s SAFE, all good",
    flagUs  = "We have the FLAG! Escort our carrier",
    flagThem= "They have the FLAG! Kill their carrier",
    menuInc = "INC", menuUrg = "URGENT", menuOk = "SAFE",
    flagBtn = "FLAG", flagUsBtn = "Us", flagThemBtn = "Them",
    noNode  = "No base detected nearby.",
    unknownBG = "Unknown BG: %s (id %s). Use /inc test ab or /inc test di.",
    afterCombat = "Change will apply when you leave combat (Blizzard locks these buttons in combat).",
    pressEnter = "In battlegrounds Blizzard blocks automatic sending: the message is ready in your chat box, press |cffffff00Enter|r to send it.",
    tipNode = "INC / 2 / 3+ / URGENT / SAFE: posts the call in battleground chat.\nThe window can't open, close or move during combat.",
    notInBG = "Not in a supported battleground. To see the window: /inc test ab or /inc test di",
    tipMini = "IncCaller\nClick: show / hide\nDrag: move",
  },
}

