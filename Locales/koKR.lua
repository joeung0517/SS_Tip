local addonName, addonTable = ...
addonTable.L = addonTable.L or {} -- 🚀
local L = addonTable.L

-- ㅡㅡ;;
if GetLocale() ~= "koKR" then return end

-- 🏢 [Main] 본부
L["MAIN_DESCRIPTION"] = "툴팁 개선 프로젝트."
L["RESET_ALL"] = "설정 초기화"
L["SHOW_ICON"] = "아이콘 표시" -- 🎯 통합 아이콘 이름표 (Unit, Item, Spell 등 공용)

-- 👤 [Unit] 유닛 섹션
L["UNIT_SETTINGS"] = "유닛 설정"
L["ICON_SIZE"] = "아이콘 크기"
L["SHOW_UNIT_SERVER"] = "플레이어 서버 표시"
L["SHOW_GUILD_SERVER"] = "길드 서버 표시"
L["SHOW_GUILD_RANK"] = "길드 계급 표시"
L["SHOW_PLAYER_TITLE"] = "플레이어 칭호 표시"
L["SHOW_ITEM_LEVEL"] = "아이템 레벨 표시"
L["SHOW_CLASS_COLOR_BORDER"] = "직업 색상 테두리 적용"

-- 🛠️ [Bar] 체력바 섹션
L["BAR_SETTINGS"] = "체력바 설정"
L["BAR_POSITION"] = "체력바 위치"
L["BAR_POS_INSIDE"] = "툴팁 내부"
L["BAR_POS_BOTTOM"] = "툴팁 하단 (외부)"
L["BAR_POS_TOP"] = "툴팁 상단 (외부)"
L["VIEW_ABBREVIATE"] = "숫자 줄여보기 (k, m)"
L["PRECISION_HIGH"] = "소수점 정밀도 표시 (99.99%)"
L["DISPLAY_STYLE"] = "체력 표기 설정"

-- ⚔️ [Others] 기타 모듈 섹션
L["ELITE_SETTINGS"] = "정예 아이콘"
L["RAID_SETTINGS"] = "공격대 징표"
L["ITEM_SETTINGS"] = "아이템"
L["SPELL_SETTINGS"] = "주문"
L["AURA_SETTINGS"] = "오라(버프/디버프)"
L["MOUNT_SETTINGS"] = "탈것"
L["HIDE_IN_INSTANCE"] = "인스턴스(던전)에서 숨기기"
L["COLOR_BLIND_CORRECTION"] = "색약 보정"
L["DEBUG_SETTINGS"] = "디버그 설정"

-- ⚓ [Anchor] 앵커 섹션
L["ANCHOR_SETTINGS"] = "툴팁 위치(앵커)"
L["ANCHOR_TYPE"] = "앵커 방식"
L["ANCHOR_TYPE_DEFAULT"] = "기본 위치"
L["ANCHOR_TYPE_MOUSE"] = "마우스 위치"
L["ANCHOR_TYPE_SMART"] = "스마트 (유닛=고정 / 그외=마우스)"
L["ANCHOR_COMBAT_MOVE"] = "전투 중 위치 이동"

L["SHOW_AURA_ICON"] = "오라 (버프/디버프) 보기"
L["AURA_ONLY_MINE"] = "내 것만 보기"
L["AURA_CAN_STEAL"] = "해제/훔치기 가능만 보기"
L["AURA_COMBAT_SIZE"] = "전투 시 고정 너비"

-- 🚨 [Messages] 메시지
L["CONFIRM_RESET"] = "모든 설정을 초기화하시겠습니까?"