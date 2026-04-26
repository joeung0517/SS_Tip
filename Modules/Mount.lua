local addonName, addonTable = ...
addonTable.func = addonTable.func or {}
addonTable.L = addonTable.L or {} -- 🚀
local L = addonTable.L
local func = addonTable.func
local SS_Tip = addonTable.SS_Tip
if not SS_Tip then return end

-- 🚀 [CPU 가속용 로컬 캐싱] ㅡㅡ;; 툭!! 🥩
local C_MountJournal_GetMountFromSpell = C_MountJournal.GetMountFromSpell
local C_MountJournal_GetMountInfoByID = C_MountJournal.GetMountInfoByID
local UnitAura = UnitAura -- 버프 수색용
--local UnitExists = UnitExists
local UnitIsPlayer = UnitIsPlayer
local pcall = pcall
local type = type
local _G = _G

-- 🎯 [Mount 전용 DB 초기화]
local function InitMountDB()
    if not SS_TipDB then
        SS_TipDB = {
            isMount = true, -- 탈것 보기 아이콘과 함게 여기서 아이콘 크기는 폰트에 비례 그래야 이쁨
         }
    else
        if SS_TipDB.isMount == nil then SS_TipDB.isMount = true end
    end
end

func.InsertInit(function()
    InitMountDB()
    InitMountDB = nil

    -- 1️⃣ [콜백 수사관] 버프 하나하나가 탈것인지 검문! 🔍
    local function SS_CheckAuraIsMount(tooltip, auraData)
        -- 🛡️ 데이터 기초 검문 (방탄 🧼)
        if not auraData or not auraData.spellId then return false end

        do
            -- 🐎 [pcall 1] 주문 ID로 탈것 ID 낚시
            local mountID = func.SafeCall(C_MountJournal.GetMountFromSpell, auraData.spellId)
            
            if mountID then
                -- 🐎 [pcall 2] 탈것 ID로 상세 정보(이름, 아이콘) 획득
                local mName, _, mIcon, _, _, _, _, _, _, _, isCollected = func.SafeCall(C_MountJournal.GetMountInfoByID, mountID)
                if mName then
                    -- 🎯 검거 완료! 툴팁에 기록 (영문 글로벌 대응 🌐)
                        local mountLabel = MOUNTS or "Mount"
                        -- 🎨 [보유 여부 판결문 준비] ㅡㅡ;; 툭!!
                        -- 수집함(COLLECTED) / 미수집(NOT_COLLECTED) 변수 활용!
                        local ownershipText = isCollected and ("|cff00ff00" .. COLLECTED .. "|r") or ("|cffff0000" .. NOT_COLLECTED .. "|r")

                        local leftLine = func.GetTooltipLine(tooltip, MOUNTS)

                        if leftLine then
                            -- 기존 라인이 있으면 업데이트 (이름 뒤에 보유 여부 쩍!! 낚시)
                            leftLine:SetText(string.format("|T%s:16:16:0:0|t |cff00ccff%s|r: %s (%s)", mIcon or "", mountLabel, mName, ownershipText))
                        else
                            -- 없으면 새로 추가!
                            tooltip:AddLine(string.format("|T%s:16:16:0:0|t |cff00ccff%s|r: %s (%s)", mIcon or "", mountLabel, mName, ownershipText))
                        end
                        
                        -- 폭 조절 기강 잡고 보여주기!
                        if pcall(func.AutoSetWidth, tooltip) then
                            tooltip:Show() 
                        end
                    return true -- 전체 수사 종료! 쩍쩍!!
                end
            end
        end
        return false
    end    -- 2️⃣ [메인 수사 엔진] AuraUtil을 이용한 전체 수색
    
    local function SS_SearchMount(tooltip, unit)
        -- 🛡️ 기초 방어 (툴팁 닫혔으면 퇴근 🧼)
        if not tooltip or not tooltip:IsShown() or tooltip:IsForbidden() then return end

        do
            local found = false

            -- 🆕 최신 엔진 (AuraUtil.ForEachAura) 사용
            if AuraUtil and AuraUtil.ForEachAura then
                AuraUtil.ForEachAura(unit, "HELPFUL", 40, function(auraData)
                    found = SS_CheckAuraIsMount(tooltip, auraData)
                    return found -- true 반환 시 루프 즉시 중단! ㅍㅍ;;
                end, true) -- PackedAura 사용
            else
                -- 📜 구형 엔진 백업 루프 (방탄 버전)
                for i = 1, 40 do
                    local aura = C_UnitAuras.GetAuraDataByIndex(unit, i, "HELPFUL")
                    if not aura then break end
                    found = SS_CheckAuraIsMount(tooltip, aura)
                    if found then break end
                end
            end
        end
    end

    -- 🎯 3. 최종 실행부 (Unit 툴팁 포스트 콜)
    TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Unit, function(self, data)
        -- 🚨 1. 기초 방어
        if not self or self:IsForbidden() or not data then return end
        if not (SS_TipDB and SS_TipDB.isMount) then return end

        do
            local unit = func.GetSafeUnit(self)
            if not unit then 
                return 
            end
            unit = "mouseover"
            -- 플레이어이면서 실제로 존재할 때만 수사 개시! 쩍쩍!!
            if UnitIsPlayer(unit) then
                SS_SearchMount(self, unit)
            end
        end
    end)
end)

func.InsertReset(function()
    SS_TipDB = SS_TipDB or {}
    SS_TipDB.isMount = true
end)

-- 🕵️ 짝지님의 탈것 수사대 '삼총사' 입점! (지방 0% 다이어트 버전 🧼)
func.InsertOptions(L["MOUNT_SETTINGS"] or "Mount Settings", 
    -- 🎨 1. [Create] 그리기 (딱 한 번! 🏗️)
    function(parent)
        -- 🛠️ 공용 체크박스 제조기(func.CreateCB) 출동! 0.1초 컷!!
        -- (부모, 고유ID, 이름표, DB키)
        local cb = func.CreateCB(parent, "Mount_ShowIcon", L["SHOW_MOUNT_INFO"] or "Display Mount Information", "isMount")
        cb:SetPoint("TOPLEFT", 16, -16)
        
        -- 💡 팁: 나중에 '아이콘 크기 자동 조절' 기능을 넣고 싶다면 
        -- 아래에 CreateCB 한 줄만 더 슥~ 그어주면 끝입니다! ㅡㅡ;; 툭!!
    end,

    -- 🔄 2. [Refresh] 새로고침 수사관 (전원 동기화! 🕵️)
    function()
        -- 본부 접두사 "SS_Tip_CB_" 뒤에 우리가 정한 ID 낚시! 🎣
        local cb = _G["SS_Tip_CB_Mount_ShowIcon"]
        if cb then
            cb:SetChecked(SS_TipDB.isMount)
        end
    end
)