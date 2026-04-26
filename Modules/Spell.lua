local addonName, addonTable = ...
addonTable.func = addonTable.func or {}
addonTable.L = addonTable.L or {} -- 🚀
local L = addonTable.L
local func = addonTable.func
local SS_Tip = addonTable.SS_Tip
if not SS_Tip then return end

-- 🚀 [CPU 가속용 로컬 캐싱] ㅡㅡ;; 툭!! 🥩
local GetSpellInfo = GetSpellInfo or C_Spell.GetSpellInfo -- 버전 대응 기강 잡기!
local GetActionTexture = GetActionTexture
local GetMacroInfo = GetMacroInfo
local GetMouseFoci = GetMouseFoci
local TooltipDataProcessor = TooltipDataProcessor
local _G = _G
local MACRO = _G.MACRO
local ipairs = ipairs
local type = type

-- 🎯 [SS_Tip] 주문 전용 DB 초기화
SS_TipDB = SS_TipDB or {}
if SS_TipDB.isSpellIcon == nil then SS_TipDB.isSpellIcon = true end

func.InsertInit(function()
    -- 🕵️ [Action Slot Detective] 마우스 아래 액션바 슬롯 검거! 🎣
    local function GetActionSlotFromMouse()
        if not (func and func.SafeCall) then return nil end
        -- GetMouseFoci는 최신 API이므로 SafeCall로 보호! 🧼
        local foci = func.SafeCall(GetMouseFoci)
        if not foci then return nil end
        
        for _, focus in ipairs(foci) do
            if focus and focus.action then
                return focus.action 
            end
        end
        return nil
    end

    -- 🕵️ [Texture Thief] 액션바에서 아이콘 텍스처 강탈!
    local function GetTextureFromActionSlot()
        if not (func and func.SafeCall) then return nil end
        local slot = GetActionSlotFromMouse()
        if slot then
            return func.SafeCall(GetActionTexture, slot)
        end
        return nil
    end

    local function SetIcon(tooltip, texture)
        if tooltip and texture then
            local lineL = func.GetFirstValidLine(tooltip)
            local size = SS_TipDB.iconSize or 24
            if lineL then
                pcall(function()
                    local originalName = lineL:GetText() or ""
                    lineL:SetFormattedText("|T%s:%d:%d:0:0|t %s", texture, size, size, originalName)
                end)
            end
        end
    end

    TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Spell, function(self, data)
        if self:IsForbidden() or not data or not data.id then return end
        local texture = C_Spell.GetSpellTexture(data.id)
        SetIcon(self, texture)
    end)

    TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Macro, function(self, data)
        if not self or self:IsForbidden() or not data then return end
        local texture, mName, mBody

        if #data.lines > 1 then -- 주문형
            texture = C_Spell.GetSpellTexture(data.lines[1].tooltipID)  -- 블자를 믿어 보자
            SetIcon(self, texture)
            -- Add 시리즈는 보안 오염이 없다.
            mName = data.lines[2].leftText
            self:AddLine(" ")
            local namePart = mName and (": |r|cffffffff" .. mName .. "|r") or "|r"
            self:AddLine("|cff00ff00" .. (MACRO or "Macro") .. namePart)
        else                    -- 일반 1 줄 짜리다.
            local slot = GetActionSlotFromMouse()
            if slot then
                local aType, aID = GetActionInfo(slot)
                if aType == "macro" then
                    mName, texture, mBody = GetMacroInfo(aID)
                    SetIcon(self, texture)

                    if mBody and mBody ~= "" then
                        self:AddLine(" ")
                        self:AddLine(mBody, 1, 1, 1, true)
                    end
                end
            end
        end
    end)
    
    -- 플라이아웃(화살표로 열리는 메뉴) 수사
    TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Flyout, function(self, data)
        if not self or self:IsForbidden() or not (SS_TipDB and SS_TipDB.isSpellIcon) then return end
        
        do
            local texture = GetTextureFromActionSlot()
            if not texture and data then
                -- 장비 세트(Equipment Set) 아이콘 낚시 🎣
                local setInfo = func.SafeCall(C_EquipmentSet.GetEquipmentSetInfo, data.id)
                if setInfo then texture = setInfo.iconFileID end
            end

            SetIcon(self, texture)
        end
    end)
end)

func.InsertReset(function()
    SS_TipDB = SS_TipDB or {}
    SS_TipDB.isSpellIcon = true
end)

-- [Modules/Spell.lua] 하단부

-- 🏗️ 2. [설정창] - 하나뿐인 소중한 옵션 입점!
func.InsertOptions(L["SPELL_SETTINGS"], 
    -- 🎨 1. [Create] 그리기 수사관 (딱 하나라도 꼼꼼하게! 🏗️)
    function(parent)
        -- 🛠️ 딱 하나! 주문 아이콘 보기 스위치 0.1초 컷!!
        -- 💡 짝지님의 다이어트 철학: 이름표는 'SHOW_ICON'으로 통합! 쩍쩍!! 🧼
        func.CreateCB(parent, "Spell_Icon", L["SHOW_ICON"], "isSpellIcon"):SetPoint("TOPLEFT", 16, -16)
    end,

    -- 🔄 2. [Refresh] 새로고침 수사관 (외롭지 않게 기강 잡기! 🕵️)
    function()
        -- 🛡️ 공용 접두사 "SS_Tip_CB_" 뒤에 ID 낚시! 🎣
        local cb = _G["SS_Tip_CB_Spell_Icon"]
        if cb then 
            -- DB 저장 칸은 'isSpellIcon'으로 독립 수사! 🥩
            cb:SetChecked(SS_TipDB.isSpellIcon) 
        end
    end
)