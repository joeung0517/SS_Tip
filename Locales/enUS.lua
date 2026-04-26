local addonName, addonTable = ...
addonTable.L = addonTable.L or {}
local L = addonTable.L

-- 🏢 [Main] 본부
L["MAIN_TITLE"] = addonName or "SS Tip"
L["MAIN_DESCRIPTION"] = "Tooltip enhancement project."
L["RESET_ALL"] = "Reset All"
L["SHOW_ICON"] = "Display Icons" -- 🎯 통합 아이콘 이름표 (Unit, Item, Spell 등 공용)

-- 👤 [Unit] 유닛 섹션
L["UNIT_SETTINGS"] = "Unit"
L["ICON_SIZE"] = "Icon Size"
L["SHOW_UNIT_SERVER"] = "Player Server"
L["SHOW_GUILD_SERVER"] = "Guild Server"
L["SHOW_GUILD_RANK"] = "Guild Rank"
L["SHOW_PLAYER_TITLE"] = "Player Title"
L["SHOW_ITEM_LEVEL"] = "Item Level"
L["SHOW_CLASS_COLOR_BORDER"] = "Class Color Border"

-- 🛠️ [Bar] 체력바 섹션
L["BAR_SETTINGS"] = "Health Bar"
L["BAR_POSITION"] = "Position"
L["BAR_POS_INSIDE"] = "Inside"
L["BAR_POS_BOTTOM"] = "Outside (Bottom)"
L["BAR_POS_TOP"] = "Outside (Top)"
L["VIEW_ABBREVIATE"] = "Abbreviated Numbers"
L["PRECISION_HIGH"] = "High Precision (99.99%)"
L["DISPLAY_STYLE"] = "Display Style"

-- ⚔️ [Others] 기타 모듈 섹션 (간판 이름표들)
L["ELITE_SETTINGS"] = "Elite"
L["RAID_SETTINGS"] = "Raid Icon"
L["ITEM_SETTINGS"] = "Item"
L["SPELL_SETTINGS"] = "Spell"
L["AURA_SETTINGS"] = "Aura"
L["MOUNT_SETTINGS"] = "Mount"
L["HIDE_IN_INSTANCE"] = "Hide in Instances"
L["COLOR_BLIND_CORRECTION"] = "Color Blind Mode"
L["DEBUG_SETTINGS"] = "Debug"

-- [[ enUS.lua ]] ㅡㅡ;; 툭!!

-- ⚓ [Anchor] 앵커 섹션 (제머니 양의 럭셔리 번역! 🧼)
L["ANCHOR_SETTINGS"] = "Anchor"
L["ANCHOR_TYPE"] = "Tooltip Position"
L["ANCHOR_TYPE_DEFAULT"] = "Default (Edit Mode)"
L["ANCHOR_TYPE_STICKY"] = "Sticky Mouse"
L["ANCHOR_TYPE_SMART"] = "Smart (Unit: Fixed / Object: Mouse)"
L["ANCHOR_COMBAT_MOVE"] = "Move to Fixed Position in Combat"
L["ANCHOR_COMBAT_DESC"] = "Forces the tooltip to the fixed position during combat to keep your view clear! ⚔️"

-- ⚔️ [Aura] 섹션 보강 (enUS.lua) ㅡㅡ;; 툭!!
L["SHOW_AURA_ICON"] = "Display Aura Icons"
L["AURA_ONLY_MINE"] = "Only Mine" -- 내 것만 보기
L["AURA_CAN_STEAL"] = "Dispels/Stealable Only" -- 해제 가능만 보기
L["AURA_COMBAT_SIZE"] = "Emergency Width"
