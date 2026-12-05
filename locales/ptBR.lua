local AddOnName, _ = ...

local AceLocale = LibStub:GetLibrary("AceLocale-3.0")
---@class XIV_DatabarLocale : table<string, boolean|string>
local L ---@type XIV_DatabarLocale
L = AceLocale:NewLocale(AddOnName, "ptBR", false, false)
if not L then return end

-- Reference:
-- Some strings below are sourced from BlizzardInterfaceResources.
-- Source: https://github.com/Ketho/BlizzardInterfaceResources/blob/live/Resources/GlobalStrings/ptBR.lua
-- @Translation Team: If you find a false positive (a string that should stay identical),
-- add `-- @no-translate` at the end of the line so the locale sync script ignores it.

L["MODULES"] = "Módulos"
L["LEFT_CLICK"] = "Clique Esquerdo"
L["RIGHT_CLICK"] = "Clique Direito"
-- TODO: L["k"] = true -- short for 1000
-- TODO: L["M"] = true -- short for 1000000
-- TODO: L["B"] = true -- short for 1000000000
-- TODO: L["L"] = true -- For the local ping
-- TODO: L["W"] = true -- For the world ping

-- General
L["POSITIONING"] = "Posicionamento"
L["BAR_POSITION"] = "Posição da Barra"
L["TOP"] = "Topo"
L["BOTTOM"] = "Inferior"
L["BAR_COLOR"] = "Cor da Barra"
L["USE_CLASS_COLOR"] = "Cor da classe na barra"
L["MISCELLANEOUS"] = "Outros"
L["HIDE_IN_COMBAT"] = "Ocultar barra em combate"
L["HIDE_IN_FLIGHT"] = "Ocultar durante voo"
-- TODO: L["SHOW_ON_MOUSEOVER"] = "Show on mouseover"
-- TODO: L["SHOW_ON_MOUSEOVER_DESC"] = "Show the bar only when you mouseover it"
L["BAR_PADDING"] = "Preenchimento da Barra"
L["MODULE_SPACING"] = "Espaçamento entre Módulos"
L["BAR_MARGIN"] = "Margem da Barra"
L["BAR_MARGIN_DESC"] = "Margem esquerda e direita dos módulos da barra"
L["HIDE_ORDER_HALL_BAR"] = "Ocultar barra dos Salões de Classe"
L["USE_ELVUI_FOR_TOOLTIPS"] = "Usar ElvUI para dicas"
L["LOCK_BAR"] = "Travar Barra"
L["LOCK_BAR_DESC"] = "Impedir movimentação"
L["BAR_FULLSCREEN_DESC"] = "Ocupar toda a largura da tela"
L["BAR_POSITION_DESC"] = "Posicionar a barra no topo ou embaixo da tela"
L["X_OFFSET"] = "Deslocamento X"
L["Y_OFFSET"] = "Deslocamento Y"
L["HORIZONTAL_POSITION"] = "Posição horizontal da barra"
L["VERTICAL_POSITION"] = "Posição vertical da barra"
L["BEHAVIOR"] = "Comportamento"
L["SPACING"] = "Espaçamento"

-- Modules Positioning
-- TODO: L["MODULES_POSITIONING"] = "Modules Positioning"
-- TODO: L["ENABLE_FREE_PLACEMENT"] = "Enable free placement"
-- TODO: L["ENABLE_FREE_PLACEMENT_DESC"] = "Enable independent X positioning for each module and disable inter-module anchors"
-- TODO: L["RESET_ALL_POSITIONS"] = "Reset All Positions"
-- TODO: L["RESET_ALL_POSITIONS_DESC"] = "Reset all modules to their initial free placement positions"
-- TODO: L["ANCHOR_POINT"] = "Anchor Point"
-- TODO: L["X_POSITION"] = "X Position"
-- TODO: L["RESET_POSITION"] = "Reset Position"
-- TODO: L["RESET_POSITION_DESC"] = "Reset to the anchored position"
-- TODO: L["RECAPTURE_INITIAL_POSITIONS"] = "Re-capture initial positions"
-- TODO: L["RECAPTURE_INITIAL_POSITIONS_DESC"] = "Capture the current anchored positions as the new initial free placement positions"

-- Positioning Options
L["BAR_WIDTH"] = "Largura da Barra"
L["LEFT"] = "Esquerda"
L["CENTER"] = "Centro"
L["RIGHT"] = "Direita"

-- Media
L["FONT"] = "Fonte"
L["SMALL_FONT_SIZE"] = "Tamanho da Fonte Pequena"
L["TEXT_STYLE"] = "Estilo do Texto"

-- Text Colors
L["COLORS"] = "Cores"
L["TEXT_COLORS"] = "Cores do Texto"
-- TODO: L["NORMAL"] = "Normal"
L["INACTIVE"] = "Inativo"
L["USE_CLASS_COLOR_TEXT"] = "Usar cor da classe para o texto"
L["USE_CLASS_COLOR_TEXT_DESC"] = "Transparência apenas no seletor de cores"
L["USE_CLASS_COLORS_FOR_HOVER"] = "Usar cor da classe no mouse sobre"
L["HOVER"] = "Mouse sobre"

-------------------- MODULES ---------------------------

-- TODO: L["MICROMENU"] = "Micromenu"
L["SHOW_SOCIAL_TOOLTIPS"] = "Mostrar informações da lista de amigos"
L["SHOW_ACCESSIBILITY_TOOLTIPS"] = "Mostrar informações de acessibilidade"
-- TODO: L["BLIZZARD_MICROMENU"] = "Blizzard Micromenu"
-- TODO: L["DISABLE_BLIZZARD_MICROMENU"] = "Disable Blizzard Micromenu"
-- TODO: L["KEEP_QUEUE_STATUS_ICON"] = "Keep Queue Status Icon"
-- TODO: L["BLIZZARD_MICROMENU_DISCLAIMER"] = 'This option is disabled because an external bar manager was detected: %s.'
-- TODO: L["BLIZZARD_BAGS_BAR"] = "Blizzard Bags Bar"
-- TODO: L["DISABLE_BLIZZARD_BAGS_BAR"] = "Disable Blizzard Bags Bar"
-- TODO: L["BLIZZARD_BAGS_BAR_DISCLAIMER"] = 'This option is disabled because an external bar manager was detected: %s.'
L["MAIN_MENU_ICON_RIGHT_SPACING"] = "Espaçamento à Direita do Ícone do Menu Principal"
L["ICON_SPACING"] = "Espaçamento dos Ícones"
L["HIDE_BNET_APP_FRIENDS"] = "Ocultar Amigos da BNet"
L["OPEN_GUILD_PAGE"] = "Abrir Página da Guilda"
-- TODO: L["NO_TAG"] = "No Tag"
L["WHISPER_BNET"] = "Sussurrar via BNet"
L["WHISPER_CHARACTER"] = "Sussurrar para o Personagem"
L["HIDE_SOCIAL_TEXT"] = "Ocultar Texto Social"
L["SOCIAL_TEXT_OFFSET"] = "Deslocamento do Texto Social"
L["GMOTD_IN_TOOLTIP"] = "Mensagem do Dia na Dica de Tela"
L["FRIEND_INVITE_MODIFIER"] = "Modificador para Convite de Amigo"
L["SHOW_HIDE_BUTTONS"] = "Mostrar/Ocultar Botões"
L["SHOW_MENU_BUTTON"] = "Mostrar Botão de Menu"
L["SHOW_CHAT_BUTTON"] = "Mostrar Botão de Chat"
L["SHOW_GUILD_BUTTON"] = "Mostrar Botão da Guilda"
L["SHOW_SOCIAL_BUTTON"] = "Mostrar Botão Social"
L["SHOW_CHARACTER_BUTTON"] = "Mostrar Botão do Personagem"
L["SHOW_SPELLBOOK_BUTTON"] = "Mostrar Botão de Magias"
-- TODO: L["SHOW_PROFESSIONS_BUTTON"] = "Show Professions Button"
L["SHOW_TALENTS_BUTTON"] = "Mostrar Botão de Talentos"
-- TODO: L["SHOW_LEGACY_BUTTON"] = "Show Legacy Button"
L["SHOW_ACHIEVEMENTS_BUTTON"] = "Mostrar Botão de Conquistas"
L["SHOW_QUESTS_BUTTON"] = "Mostrar Botão de Missões"
L["SHOW_LFG_BUTTON"] = "Mostrar Botão de LFG"
L["SHOW_JOURNAL_BUTTON"] = "Mostrar Botão do Diário"
L["SHOW_PVP_BUTTON"] = "Mostrar Botão de PVP"
L["SHOW_PETS_BUTTON"] = "Mostrar Botão de Mascotes"
L["SHOW_SHOP_BUTTON"] = "Mostrar Botão da Loja"
L["SHOW_HELP_BUTTON"] = "Mostrar Botão de Ajuda"
-- TODO: L["SHOW_HOUSING_BUTTON"] = "Show Housing Button"
L["NO_INFO"] = "Sem Informação"
-- TODO: L["Alliance"] = FACTION_ALLIANCE
-- TODO: L["Horde"] = FACTION_HORDE
-- TODO: L["DISABLE_TOOLTIPS_IN_COMBAT"] = "Hide Tooltips in Combat"

L["DURABILITY_WARNING_THRESHOLD"] = "Aviso de Durabilidade"
L["SHOW_ITEM_LEVEL"] = "Mostrar item level"
L["SHOW_COORDINATES"] = "Mostrar coordenadas"
-- TODO: L["SET_EQUIPMENT_SET"] = "Set Equipment"
-- TODO: L["NO_EQUIPMENT_SETS"] = "No Equipment Sets"
-- TODO: L["CURRENT_EQUIPMENT_SET"] = "Current Set"

-- Master Volume
L["MASTER_VOLUME"] = "Volume geral"
-- TODO: L["VOLUME_STEP"] = "Volume step"
-- TODO: L["ENABLE_MOUSE_WHEEL"] = "Enable Mouse Wheel"
-- TODO: L["CURRENT_AUDIO_OUTPUT"] = "Current Output"
-- TODO: L["SET_AUDIO_OUTPUT"] = "Set Audio Output"
-- TODO: L["NO_AUDIO_OUTPUT_DEVICES"] = "No Audio Output Devices"

-- DataBrokers
-- TODO: L["DATABROKERS"] = "DataBrokers"
-- TODO: L["DATABROKERS_PLUGINS"] = "DataBroker Plugins"
-- TODO: L["DATABROKERS_NONE_AVAILABLE"] = "No DataBroker plugins detected. Enable a LibDataBroker plugin addon to list it here."
-- TODO: L["DATABROKERS_SHOW_ICON"] = "Show Icon"
-- TODO: L["DATABROKERS_ICON_SIZE"] = "Icon Size"
-- TODO: L["DATABROKERS_SHOW_TEXT"] = "Show Text"
-- TODO: L["DATABROKERS_SHOW_DATA_SOURCES"] = "Show Data Sources"
-- TODO: L["DATABROKERS_SHOW_LAUNCHERS"] = "Show Launchers"
-- TODO: L["DATABROKERS_OTHER"] = "Other"

-- Clock
L["TIME_FORMAT"] = "Formato da Hora"
L["USE_SERVER_TIME"] = "Usar hora do Servidor"
L["NEW_EVENT"] = "Novo Evento!"
L["LOCAL_TIME"] = "Horário Local"
L["REALM_TIME"] = "Horário do Servidor"
L["OPEN_CALENDAR"] = "Abrir Calendário"
L["OPEN_CLOCK"] = "Abrir Relógio"
L["HIDE_EVENT_TEXT"] = "Ocultar texto do evento"
-- TODO: L["CLOCK_SHOW_LOCKOUTS"] = "Show Lockouts in Tooltip"
-- TODO: L["CLOCK_SHOW_BOSSES_KILLED"] = "Show Bosses Defeated"
-- TODO: L["CLOCK_LOCKOUTS_HEADER"] = "Lockouts"
-- TODO: L["REST_ICON"] = "Rest Icon"
-- TODO: L["SHOW_REST_ICON"] = "Show Rest Icon"
-- TODO: L["TEXTURE"] = "Texture"
-- TODO: L["ANIMATE_REST_ICON"] = "Animate Rest Icon"
-- TODO: L["REST_ICON_OUTLINE"] = "Outline Rest Icon"
-- TODO: L["DEFAULT"] = "Default"
-- TODO: L["CRESCENT_ICON"] = "Crescent"
-- TODO: L["BLIZZARD_ICON"] = "Blizzard Icon"
-- TODO: L["CUSTOM"] = "Custom"
-- TODO: L["CUSTOM_TEXTURE"] = "Custom Texture"
-- TODO: L["HIDE_REST_ICON_MAX_LEVEL"] = "Hide at Max Level"
-- TODO: L["TEXTURE_SIZE"] = "Texture Size"
-- TODO: L["POSITION"] = "Position"
-- TODO: L["RESET_DEFAULT_OFFSETS"] = "Reset Default Offsets"
-- TODO: L["CUSTOM_TEXTURE_COLOR"] = "Custom Color"
-- TODO: L["COLOR"] = "Color"

-- TODO: L["TRAVEL"] = "Travel"
L["PORT_OPTIONS"] = "Opções de Teleporte"
L["READY"] = "Pronto"
L["TRAVEL_COOLDOWNS"] = "Recargas de Teleporte"
L["CHANGE_PORT_OPTION"] = "Alterar Opção de Teleporte"

-- Gold
L["REGISTERED_CHARACTERS"] = "Personagens registrados"
L["SHOW_FREE_BAG_SPACE"] = "Mostrar espaço livre na bolsa"
L["SHOW_OTHER_REALMS"] = "Mostrar Outros Servidores"
L["ALWAYS_SHOW_SILVER_COPPER"] = "Sempre mostrar Prata e Bronze"
L["SHORTEN_GOLD"] = "Encurtar Ouro"
-- TODO: L["THOUSANDS_SEPARATOR"] = "Thousands Separator"
-- TODO: L["THOUSANDS_SEPARATOR_AUTO"] = "Automatic"
-- TODO: L["THOUSANDS_SEPARATOR_SPACE"] = "Space (1 234 567)"
-- TODO: L["THOUSANDS_SEPARATOR_COMMA"] = "Comma (1,234,567)"
-- TODO: L["THOUSANDS_SEPARATOR_PERIOD"] = "Period (1.234.567)"
-- TODO: L["THOUSANDS_SEPARATOR_NONE"] = "None (1234567)"
L["TOGGLE_BAGS"] = "Mostrar bolsa"
L["SESSION_TOTAL"] = "Total da Sessão"
L["DAILY_TOTAL"] = "Total do Dia"
-- TODO: L["SHOW_TOKEN_PRICE"] = "Show Token Price"
-- TODO: L["SHOW_WARBAND_BANK_GOLD"] = "Show Bank Gold"
L["GOLD_ROUNDED_VALUES"] = "Valores arredondados de ouro"
-- TODO: L["HIDE_CHAR_UNDER_THRESHOLD"] = "Hide Characters Under Threshold"
-- TODO: L["HIDE_CHAR_UNDER_THRESHOLD_AMOUNT"] = "Threshold"

-- Currency
L["SHOW_XP_BAR_BELOW_MAX_LEVEL"] = "Mostrar barra de XP abaixo do nível máximo"
L["CLASS_COLORS_XP_BAR"] = "Usar cores de classe para a barra de XP"
L["SHOW_TOOLTIPS"] = "Mostrar informações"
L["TEXT_ON_RIGHT"] = "Texto à Direita"
-- TODO: L["BAR_CURRENCY_SELECT"] = "Currencies displayed on the bar"
L["FIRST_CURRENCY"] = "Moeda #1"
L["SECOND_CURRENCY"] = "Moeda #2"
L["THIRD_CURRENCY"] = "Moeda #3"
L["RESTED"] = "Descansado"
-- TODO: L["SHOW_MORE_CURRENCIES"] = "Show More Currencies on Shift+Hover"
-- TODO: L["MAX_CURRENCIES_SHOWN"] = "Max currencies shown when holding Shift"
-- TODO: L["ONLY_SHOW_MODULE_ICON"] = "Only Show Module Icon"
-- TODO: L["CURRENCY_NUMBER"] = "Number of Currencies on Bar"
-- TODO: L["CURRENCY_SELECTION"] = "Currency Selection"
-- TODO: L["SELECT_ALL"] = "Select All"
-- TODO: L["UNSELECT_ALL"] = "Unselect All"
-- TODO: L["OPEN_XIV_CURRENCY_OPTIONS"] = "Open XIV's Currency Options"

-- System
L["WORLD_PING"] = "Mostrar Ping Global"
L["ADDONS_NUMBER_TO_SHOW"] = "Número de Addons a Mostrar"
L["ADDONS_IN_TOOLTIP"] = "Addons a Mostrar no Tooltip"
L["SHOW_ALL_ADDONS"] = "Mostrar todos os addons no tooltip com Shift"
L["MEMORY_USAGE"] = "Uso de Memória"
L["GARBAGE_COLLECT"] = "Limpeza de Memória"
L["CLEANED"] = "Limpo"

-- Reputation
-- TODO: L["OPEN_REPUTATION"] = "Open " .. REPUTATION
-- TODO: L["PARAGON_REWARD_AVAILABLE"] = "Paragon Reward available"
-- TODO: L["CLASS_COLORS_REPUTATION"] = "Use Class Colors for Reputation Bar"
-- TODO: L["REPUTATION_COLORS_REPUTATION"] = "Use Reputation Colors for Reputation Bar"
-- TODO: L["SHOW_LAST_REPUTATION_GAINED"] = "Show last gained reputation"
-- TODO: L["FLASH_PARAGON_REWARD"] = "Flash on Paragon Reward"
-- TODO: L["PROGRESS"] = "Progress"
-- TODO: L["RANK"] = "Rank"
-- TODO: L["PARAGON"] = "Paragon"

-- Weapon skills
-- TODO: L["WEAPON_SKILLS"] = "Weapon Skills"
-- TODO: L["EQUIPPED_WEAPON"] = "Equipped Weapon"
-- TODO: L["SHOW_LAST_WEAPON_SKILL"] = "Show Last Increased Weapon Skill"
-- TODO: L["TRACKED_WEAPON_SKILL"] = "Tracked Weapon Skill"
-- TODO: L["CLASS_COLOR_WEAPON_SKILLS"] = "Use Class Color for Weapon Skills Bar"

-- Tradeskills
L["USE_CLASS_COLORS"] = "Usar Cores de Classe"
-- TODO: L["USE_INTERACTIVE_TOOLTIP"] = "Use Interactive Tooltip"
L["COOLDOWNS"] = "Tempo de Recarga"
L["TOGGLE_PROFESSION_FRAME"] = "Profissões"
L["TOGGLE_PROFESSION_SPELLBOOK"] = "Magias de Profissão"
-- TODO: L["SHOW_SECONDARY_PROFESSIONS"] = "Show Secondary Professions"
-- TODO: L["SHOW_PROFESSION_NAMES"] = "Show Profession Names"

L["SET_SPECIALIZATION"] = "Trocar Especialização"
L["SET_LOADOUT"] = "Trocar Loadout"
L["SET_LOOT_SPECIALIZATION"] = "Trocar Especialização de Saque"
L["CURRENT_SPECIALIZATION"] = "Especialização Atual"
L["CURRENT_LOOT_SPECIALIZATION"] = "Especialização de Saque Atual"
-- TODO: L["ENABLE_LOADOUT_SWITCHER"] = "Enable Loadout Switcher"
L["TALENT_MINIMUM_WIDTH"] = "Largura Mínima dos Talentos"
L["OPEN_ARTIFACT"] = "Abrir Artefato"
L["REMAINING"] = "Restante"
-- TODO: L["KILLS_TO_LEVEL"] = "Kills to level"
-- TODO: L["LAST_XP_GAIN"] = "Last xp gain"
L["AVAILABLE_RANKS"] = "Ranks Disponíveis"
L["ARTIFACT_KNOWLEDGE"] = "Conhecimento de Artefato"

-- TODO: L["SHOW_BUTTON_TEXT"] = "Show Button Text"

-- Travel
L["HEARTHSTONE"] = "Pedra de Regresso"
L["M_PLUS_TELEPORTS"] =  "Teleportes de M+"
L["ONLY_SHOW_CURRENT_SEASON"] = "Mostrar Temporada Atual"
L["MYTHIC_PLUS_TELEPORTS"] = "Teleportes de Mitica+"
-- TODO: L["HIDE_M_PLUS_TELEPORTS_TEXT"] = "Hide M+ Teleports text"
-- TODO: L["SHOW_SEASON_DATES"] = "Show season dates"
-- TODO: L["SEASON_DATE_RANGE"] = "From %s to %s"
-- TODO: L["SEASON_DATE_FROM"] = "From %s"
L["SHOW_MYTHIC_PLUS_TELEPORTS"] = "Mostrar Teleportes de Mitica+"
-- TODO: L["MYTHIC_TELEPORT_SHARED_CD"] = "Shared 8-hour cooldown (resets after completing a Mythic+ dungeon)"
-- TODO: L["SHOW_MYTHIC_TELEPORT_POPUP"] = "Show Teleport Popup"
L["USE_RANDOM_HEARTHSTONE"] = "Usar Pedra de Regresso aleatória"
local retrievingData = "Retrieving data..."
-- TODO: L["RETRIEVING_DATA"] = retrievingData
L["EMPTY_HEARTHSTONES_LIST"] = "Se você vir '" .. retrievingData .. "' na lista abaixo, basta mudar de aba ou reabrir este menu para atualizar os dados."
L["HEARTHSTONES_SELECT"] = "Selecionar Pedra de Regresso"
L["HEARTHSTONES_SELECT_DESC"] = "Selecionar a Pedra de Regresso"
-- TODO: L["HIDE_HEARTHSTONE_BUTTON"] = "Hide Hearthstone Button"
-- TODO: L["HIDE_PORT_BUTTON"] = "Hide Port Button"
-- TODO: L["HIDE_HOME_BUTTON"] = "Hide Home Button"
-- TODO: L["HIDE_HEARTHSTONE_TEXT"] = "Hide Hearthstone Text"
-- TODO: L["HIDE_PORT_TEXT"] = "Hide Port Text"
-- TODO: L["HIDE_MAGE_PORT_BUTTON"] = "Hide Mage Portals Button"
-- TODO: L["HIDE_MAGE_PORT_TEXT"] = "Hide Mage Portals Text"
-- TODO: L["MAGE_PORTALS"] = "Mage Portals"
-- TODO: L["MAGE_TELEPORTS"] = "Teleports"
-- TODO: L["MAGE_PORTAL_SPELLS"] = "Portals"
-- TODO: L["CHANGE_MAGE_PORT_OPTION"] = "Change Mage Portal"
-- TODO: L["HIDE_ADDITIONAL_TOOLTIP_TEXT"] = "Hide Additional Tooltip Text"
-- TODO: L["HIDE_ADDITIONAL_TOOLTIP_TEXT_DESC"] = "Hide the hearthstone bind location and the select port button in the tooltip."
-- TODO: L["NOT_LEARNED"] = "Not learned"
-- TODO: L["SHOW_UNLEARNED_TELEPORTS"] = "Show unlearned teleports"
-- TODO: L["HIDE_BUTTON_DURING_OFF_SEASON"] = "Hide button during off-season"

-- House/Home Selection
-- TODO: L["HOME"] = "Home"
-- TODO: L["UNKNOWN_HOUSE"] = "Unknown House"
-- TODO: L["HOUSE"] = "House"
-- TODO: L["PLOT"] = NEIGHBORHOOD_ROSTER_COLUMN_TITLE_PLOT
-- TODO: L["SELECTED"] = "Selected"
-- TODO: L["CHANGE_HOME"] = "Change Home"
-- TODO: L["NO_HOUSES_OWNED"] = "No Houses Owned"
-- TODO: L["VISIT_SELECTED_HOME"] = "Visit Selected Home"

-- TODO: L["CLASSIC"] = "Classic"
L["Burning Crusade"] = true
L["Wrath of the Lich King"] = true
L["Cataclysm"] = true
L["Mists of Pandaria"] = true
L["Warlords of Draenor"] = true
L["Legion"] = true
L["Battle for Azeroth"] = true
L["Shadowlands"] = true
L["Dragonflight"] = true
L["The War Within"] = true
L["Midnight"] = true
L["CURRENT_SEASON"] = "Temporada Atual"
-- TODO: L["NEXT_SEASON"] = "Next season"

-- Profile Import/Export
L["PROFILE_SHARING"] = "Compartilhamento de perfis"

L["INVALID_IMPORT_STRING"] = "String de importação inválida"
L["FAILED_DECODE_IMPORT_STRING"] = "Falha ao decodificar a string de importação"
L["FAILED_DECOMPRESS_IMPORT_STRING"] = "Falha ao descomprimir a string de importação"
L["FAILED_DESERIALIZE_IMPORT_STRING"] = "Falha ao desserializar a string de importação"
L["INVALID_PROFILE_FORMAT"] = "Formato de perfil inválido"
L["PROFILE_IMPORTED_SUCCESSFULLY_AS"] = "Perfil importado com sucesso como"

L["COPY_EXPORT_STRING"] = "Copie a string de exportação abaixo:"
L["PASTE_IMPORT_STRING"] = "Cole a string de importação abaixo:"
L["IMPORT_EXPORT_PROFILES_DESC"] = "Importe ou exporte seus perfis para compartilhá-los com outros jogadores."
L["PROFILE_IMPORT_EXPORT"] = "Importar/Exportar Perfil"
L["EXPORT_PROFILE"] = "Exportar Perfil"
L["EXPORT_PROFILE_DESC"] = "Exportar as configurações do seu perfil atual"
L["IMPORT_PROFILE"] = "Importar Perfil"
L["IMPORT_PROFILE_DESC"] = "Importar perfil de outro jogador"

-- TODO: L["PROFILE_SETUP_HEADER"] = "XIV_Databar Continued"
-- TODO: L["PROFILE_SETUP_TEXT"] = "The profile system has been migrated: this character is still using the legacy shared Default profile.\n\nChoose how this character should continue:\n- |cffffd100Keep current profile:|r stay on the shared Default profile (recommended)\n- |cffffd100Copy shared profile:|r personal profile based on your current shared settings\n- |cffffd100Create blank profile:|r personal profile with default settings (resets this character)\n\nYou can also manage profiles later in the Profiles settings."
-- TODO: L["PROFILE_SETUP_CURRENT"] = "Current profile: %s"
-- TODO: L["PROFILE_SETUP_NEW_BLANK"] = "Create blank profile"
-- TODO: L["PROFILE_SETUP_NEW_FROM_SHARED"] = "Copy shared profile"
-- TODO: L["PROFILE_SETUP_KEEP_CURRENT"] = "Keep current profile"
-- TODO: L["PROFILE_NEWCHAR_TEXT"] = "This character starts with a blank personal profile.\n\n- |cffffd100Keep current profile:|r keep this character's blank personal profile\n- |cffffd100Use shared profile:|r join the shared Default profile (settings stay in sync)\n\nYou can change this later in the Profiles settings."
-- TODO: L["PROFILE_NEWCHAR_USE_SHARED"] = "Use shared profile"

-- TODO: L["DISABLE_LOGIN_MESSAGE"] = "Disable login message"
-- TODO: L["ADDON_LOADED_MSG"] = "loaded, type /xivc to open settings."
-- TODO: L["UPDATE_ANNOUNCE"] = "got updated to %s,"
-- TODO: L["OPEN_CHANGELOG"] = "Open Changelog"
-- TODO: L["CHANGELOG_AFTER_COMBAT"] = "Changelog will open after combat ends"

-- Changelog
L["IMPORTANT"] = "Importante"
L["NEW"] = "Novo"
L["IMPROVEMENT"] = "Melhorias"
L["BUGFIX"] = "Correções de bugs"
-- TODO: L["CHANGELOG"] = "Changelog"

-- Vault Module
-- TODO: L["GREAT_VAULT_DISABLED"] = "The Great Vault is currently disabled until the next season starts."
-- TODO: L["MAX_LEVEL_DISCLAIMER"] = "This module will only show when you reach max level."
-- TODO: L["VAULT_ALERT_COLOR"] = "Alert Color"
-- TODO: L["VAULT_ENABLE_REWARD_ALERT"] = "Enable available reward alert"
-- TODO: L["VAULT_FLASH_ALERT"] = "Flash pending reward"
-- TODO: L["VAULT_FLASH_INTERVAL"] = "Flash interval"
-- TODO: L["VAULT_REWARD_ALERTS"] = "Reward Alert"
-- TODO: L["VAULT_SNOOZE_CHAT"] = "Show snooze chat message"
-- TODO: L["VAULT_SNOOZE_CHAT_MESSAGE"] = "Vault alert flash snoozed for %s."
-- TODO: L["VAULT_SNOOZE_FLASH"] = "Snooze alert flash"
-- TODO: L["VAULT_SNOOZE_MINUTES"] = "Flash snooze duration (minutes)"
