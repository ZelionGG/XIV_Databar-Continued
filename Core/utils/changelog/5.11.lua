---@class XIVBar
local XIVBar = select(2, ...);

XIVBar.Changelog["5.11"] = {
    version_string = "5.11",
    release_date = "2026/12/17",
    header = {
        ["zhCN"] = {},
        ["zhTW"] = {},
        ["enUS"] = {
            title = "Version 5.11",
            text = "This update moves the XP bar out of [Currency] into its own [Experience] module, so it stays available on Classic Era, TBC, and Forever. Profiles that had [Currency] enabled and the XP bar option left on keep the bar.\n"
                .. "It also fixes item use after a click on [Gold], the hearth cooldown on [Travel] when the default stone is not in your bags, the [Travel] tooltip anchor, and a Classic [Micromenu] refresh that could show or hide Blizzard buttons."
        },
        ["frFR"] = {
            title = "Version 5.11",
            text = "Cette mise à jour sort la barre d'XP des [Monnaies] pour en faire le module [Expérience], afin qu'elle reste disponible sur Classic Era, TBC et Forever. Les profils qui avaient [Monnaies] activé et l'option de barre d'XP laissée cochée gardent la barre.\n"
                .. "Elle corrige aussi l'utilisation d'un objet après un clic sur [Or], le temps de recharge du foyer sur [Voyage] quand la pierre par défaut n'est pas dans les sacs, l'ancrage de l'infobulle de [Voyage], et un rafraîchissement du [Micro menu] sur Classic qui pouvait afficher ou masquer les boutons Blizzard."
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
            "[Global] The XP bar, its class color, and its tooltip are now the [Experience] module. [Currency] no longer shows experience. Existing profiles keep the bar when [Currency] was enabled and the XP bar option was left on.",
        },
        ["frFR"] = {
            "[Global] La barre d'XP, sa couleur de classe et son infobulle sont maintenant le module [Expérience]. [Monnaies] n'affiche plus l'expérience. Les profils existants gardent la barre quand [Monnaies] était activé et que l'option de barre d'XP était laissée cochée.",
        },
        ["koKR"] = {},
        ["ruRU"] = {}
    },
    improvment = {
        ["zhCN"] = {},
        ["zhTW"] = {},
        ["enUS"] = {},
        ["frFR"] = {},
        ["koKR"] = {},
        ["ruRU"] = {}
    },
    bugfix = {
        ["zhCN"] = {},
        ["zhTW"] = {},
        ["enUS"] = {
            "[Global] Clicking [Gold] uses the backpack button. A later right-click can use an item in a bag again. The click no longer opens every bag, and an item on the cursor goes into the backpack.",
            "[Classic] The [Travel] tooltip shows the hearth cooldown on Classic Era, TBC, and MoP when the default hearthstone is not in your bags.",
            "[Global] The [Travel] cooldown tooltip anchors on the button under the cursor.",
            "[Classic] The [Micromenu] no longer refreshes Blizzard micro buttons when reading the store or talent lock state.",
        },
        ["frFR"] = {
            "[Global] Un clic sur [Or] utilise le bouton du sac à dos. Un clic droit suivant peut à nouveau utiliser un objet dans un sac. Le clic n'ouvre plus tous les sacs, et un objet sur le curseur va dans le sac à dos.",
            "[Classic] L'infobulle de [Voyage] affiche le temps de recharge du foyer sur Classic Era, TBC et MoP quand la pierre de foyer par défaut n'est pas dans les sacs.",
            "[Global] L'infobulle des temps de recharge de [Voyage] s'ancre sur le bouton sous le curseur.",
            "[Classic] Le [Micro menu] ne rafraîchit plus les boutons Blizzard en lisant l'état de verrouillage de la boutique ou des talents.",
        },
        ["koKR"] = {},
        ["ruRU"] = {}
    }
}
