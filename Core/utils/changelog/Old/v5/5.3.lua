---@class XIVBar
local XIVBar = select(2, ...);

XIVBar.Changelog["5.3"] = {
    version_string = "5.3",
    release_date = "2026/03/18",
    header = {
        ["zhCN"] = {},
        ["zhTW"] = {},
        ["enUS"] = {
            title = "Version 5.3 - Spellbook & Talent Button Changes",
            text = "To prevent persistent UI taint issues on Retail, the automatic Spellbook/Talents tab switching behavior has been removed.\n"
                .. "Because of this change, the dedicated [Spellbook] button was retired, the [Talents] entry now uses the default [Talents & Spellbook] button behavior, and a new [Profession] button takes its place."
        },
        ["frFR"] = {
            title = "Version 5.3 - Changements des boutons Livre de sorts et Talents",
            text = "Pour éviter les problèmes persistants de taint de l'interface utilisateur sur Retail, le comportement automatique de basculement d'onglet du Livre de sorts/Talents a été supprimé.\n"
                .. "En raison de ce changement, le bouton dédié [Livre de sorts] a été retiré, le bouton [Talents] utilise maintenant le comportement standard du bouton [Talents & Livre de sorts], et un nouveau bouton [Profession] remplace le [Livre de sorts]."
        },
        ["koKR"] = {},
        ["ruRU"] = {}
    },
    important = {
        ["zhCN"] = {},
        ["zhTW"] = {},
        ["enUS"] = {
            "[Retail] Replaced [Spellbook] button with [Profession] button and updated the [Talent] accessibility tooltip in the [Micromenu] module to reflect the standard Blizzard's [Micromenu] tooltip."
        },
        ["frFR"] = {
            "[Retail] Remplacement du bouton [Livre de sorts] par le bouton [Profession] et mise à jour de l'infobulle d'accessibilité [Talent] dans le module [Micromenu] pour refléter le comportement du bouton du [Micro menu] standard de Blizzard."
        },
        ["koKR"] = {},
        ["ruRU"] = {}
    },
    new = {
        ["zhCN"] = {},
        ["zhTW"] = {},
        ["enUS"] = {},
        ["frFR"] = {},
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
            "[Retail] Fixed an issue where the [Vault] module tooltip was not showing."
        },
        ["frFR"] = {
            "[Retail] Correction d'un problème où l'infobulle du module [La grande chambre forte] ne s'affichait pas."
        },
        ["koKR"] = {},
        ["ruRU"] = {}
    }
}