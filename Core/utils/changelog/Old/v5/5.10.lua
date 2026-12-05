---@class XIVBar
local XIVBar = select(2, ...);

XIVBar.Changelog["5.10"] = {
    version_string = "5.10",
    release_date = "2026/11/29",
    header = {
        ["zhCN"] = {},
        ["zhTW"] = {},
        ["enUS"] = {
            title = "Version 5.10",
            text = "Sorry this one took a while, I was tied up. This update adds a weapon skills bar beside [Armor] on Classic Era, TBC, and Forever, a class teleport to [Travel] on Classic Era and Forever, built-in rest icons to the [Clock] module, and a thousands separator choice to the [Gold] module.\n"
                .. "It also fixes [Talents] and right-click professions on Forever, the hearth cooldown on the [Travel] module, class colors and levels on the [Micromenu] tooltip, and bar positioning."
        },
        ["frFR"] = {
            title = "Version 5.10",
            text = "Désolé pour le délai, j'ai été pas mal occupé. Cette mise à jour ajoute une barre de compétences d'armes à côté de l'[Armure] sur Classic Era, TBC et Forever, une téléportation de classe au module [Voyage] sur Classic Era et Forever, des icônes de repos intégrées à l'[Horloge], et un choix de séparateur de milliers au module [Or].\n"
                .. "Elle corrige aussi les [Talents] et le clic droit des [Métiers] sur Forever, le temps de recharge du foyer sur [Voyage], les couleurs de classe et les niveaux dans l'infobulle du [Micro menu], et le positionnement de la barre."
        },
        ["koKR"] = {},
        ["ruRU"] = {}
    },
    important = {
        ["zhCN"] = {},
        ["zhTW"] = {},
        ["enUS"] = {},
        ["frFR"] = {},
        ["koKR"] = {},
        ["ruRU"] = {}
    },
    new = {
        ["zhCN"] = {},
        ["zhTW"] = {},
        ["enUS"] = {
            "[Classic] Added a weapon skills bar beside armor on Classic Era, TBC, and Forever.",
            "[Classic] Added a class teleport on Classic Era and Forever: Moonglade for druids, Astral Recall for shamans.",
            "[Global] Added built-in rest icons (ZZZ, crescent, and the Blizzard icon) and a button to reset their offsets.",
            "[Global] The gold module can use a space, a comma, a period, or no thousands separator.",
        },
        ["frFR"] = {
            "[Classic] Ajout d'une barre de compétences d'armes à côté de l'armure sur Classic Era, TBC et Forever.",
            "[Classic] Ajout d'une téléportation de classe sur Classic Era et Forever : Reflet-de-lune pour le druide, Rappel astral pour le chaman.",
            "[Global] Ajout d'icônes de repos intégrées (ZZZ, croissant et l'icône Blizzard) et d'un bouton pour remettre leurs décalages par défaut.",
            "[Global] Le module Or peut utiliser une espace, une virgule, un point, ou aucun séparateur de milliers.",
        },
        ["koKR"] = {},
        ["ruRU"] = {}
    },
    improvment = {
        ["zhCN"] = {},
        ["zhTW"] = {},
        ["enUS"] = {
            "[Global] Moving the bar no longer refreshes every module on each slider step.",
            "[Global] The social tooltip uses class colors, shows friend and guild levels in difficulty color, and on Forever shows the realm suffix and playstyle (PvE, PvP, RP).",
        },
        ["frFR"] = {
            "[Global] Déplacer la barre ne recharge plus tous les modules à chaque cran du curseur.",
            "[Global] L'infobulle sociale utilise les couleurs de classe, affiche les niveaux d'amis et de guilde en couleur de difficulté, et sur Forever affiche le suffixe du royaume et le style de jeu (JcE, JcJ, RP).",
        },
        ["koKR"] = {},
        ["ruRU"] = {}
    },
    bugfix = {
        ["zhCN"] = {},
        ["zhTW"] = {},
        ["enUS"] = {
            "[Forever] Fixed the [Talents] module.",
            "[Forever] Right-click on [Tradeskill] opens the profession list.",
            "[Classic] The hearth button shows its cooldown on Classic Era and Forever.",
            "[Global] A negative X position no longer drifts when the options slider reloads.",
        },
        ["frFR"] = {
            "[Forever] Correction du module [Talents].",
            "[Forever] Le clic droit sur [Métiers] ouvre la liste des professions.",
            "[Classic] Le bouton du foyer affiche son temps de recharge sur Classic Era et Forever.",
            "[Global] Une position X négative ne dérive plus quand le curseur des options se recharge.",
        },
        ["koKR"] = {},
        ["ruRU"] = {}
    }
}
