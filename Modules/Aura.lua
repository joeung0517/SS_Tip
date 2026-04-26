local addonName, addonTable = ...
addonTable.func = addonTable.func or {}
addonTable.L = addonTable.L or {}
local L = addonTable.L
local func = addonTable.func
local SS_Tip = addonTable.SS_Tip
if not SS_Tip then return end

-- 🚀 [CPU 가속용 로컬 캐싱]
local _G = _G
local C_UnitAuras = C_UnitAuras
local UnitIsUnit = UnitIsUnit
local CreateFrame = CreateFrame
local floor = math.floor
local ipairs = ipairs
local table = table
local C_UnitAuras = C_UnitAuras
local GameTooltip = GameTooltip
local GameTooltipStatusBar = GameTooltipStatusBar
local UIParent = UIParent
local TooltipDataProcessor = TooltipDataProcessor

-- 🎯 [Aura 전용 DB 초기화]
SS_TipDB = SS_TipDB or {}
if SS_TipDB.isAuraIcon == nil then SS_TipDB.isAuraIcon = false end
if SS_TipDB.onlyAuraMine == nil then SS_TipDB.onlyAuraMine = false end
if SS_TipDB.canAuraSteal == nil then SS_TipDB.canAuraSteal = false end

-- 🚀 [초기화 및 실행 사령부]
func.InsertInit(function()
    -- 사용하지 않는 다면 미연에 방지해서 CPU 및 메모리도 아낀다.
    if not SS_TipDB.isAuraIcon then return end

    -- 여기서 해보자..
    -- 일반 메인 프레임이다.. 위치 계산을 한다.
    local aura = CreateFrame("Frame", nil, nil, "SecureHandlerAttributeTemplate")
    aura:Hide()

    -- 혹시 필요 한 프레임 저장
    aura:SetFrameRef("Bar", GameTooltipStatusBar)
    aura:SetFrameRef("Tip", GameTooltip)
    aura:SetFrameRef("UIParent", UIParent)

    -- 1회용 함수들
    local function CreateAuraFrame(name)
        local f = CreateFrame("StatusBar", nil, UIParent, "SecureHandlerAttributeTemplate")
        f:SetSize(1,1)
        f:SetAlpha(0)
        f.icons = f.icons or {}
        f.index = 0
        aura:SetFrameRef(name, f)
        return f
    end

    local function CreateAuraIcon()
        local auraIcon = CreateFrame("Button", nil, UIParent, "CompactAuraTemplate, SecureHandlerAttributeTemplate")
        auraIcon:EnableMouse(false)

        -- [기강 확립] 템플릿 규격(소문자)에 맞춰 정렬!
        auraIcon.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
        auraIcon.icon:SetAllPoints()
        
        auraIcon.cooldown:SetAllPoints()
        auraIcon.cooldown:SetHideCountdownNumbers(true)

        -- 보더는 가주님이 직접 만드시는 것이니 소문자로 깔맞춤합니다.
        auraIcon.border = auraIcon:CreateTexture(nil, "OVERLAY")
        auraIcon.border:SetTexture("Interface\\Buttons\\UI-Debuff-Overlays")
        auraIcon.border:SetTexCoord(0.296875, 0.5703125, 0, 0.515625)
        auraIcon.border:SetPoint("TOPLEFT", -1, 1)
        auraIcon.border:SetPoint("BOTTOMRIGHT", 1, -1)

        auraIcon:SetDontSavePosition(true)

        local size = SS_TipDB.iconSize or 24
        auraIcon:SetSize(size, size)
        
        -- 숫자 폰트 기강 잡기
        local fontPath, _, _ = auraIcon.count:GetFont()
        auraIcon.count:SetFont(fontPath, size / 2, "OUTLINE")
        auraIcon.count:SetPoint("BOTTOMRIGHT", 1, 0)

        auraIcon:Show()

        return auraIcon
    end

    aura.buff = CreateAuraFrame("buff")
    aura.debuff = CreateAuraFrame("debuff")

    local function InsertAura(panel, name)
        if panel and name and name ~= "" then
            panel.index = panel.index + 1
            local iconName = ("%s%02d"):format(name, panel.index)
            local icon = CreateAuraIcon()
            aura:SetFrameRef(iconName, icon)
            table.insert(panel.icons, icon)
        end
    end

    -- 40개의 오라 아이콘을 만든다.
    for i = 1, 40, 1 do
        InsertAura(aura.buff, "buff")
        InsertAura(aura.debuff, "debuff")
    end

    -- 필요 없는 것들 날려 보자..
    CreateAuraFrame = nil
    CreateAuraIcon = nil
    InsertAura = nil

    aura:Execute([=[
        -- 1. 전역 변수(사령부 지식)로 선언
        ICON_SIZE = 24 
        AURAS = newtable("buff", "debuff")

        -- [무공 1] 각 오라 패널의 위치를 잡는 세부 로직
        AURA_UpdatePos = [==[ 
            local name = ... -- 전달받은 "buff" 또는 "debuff"
            local panel = self:GetFrameRef(name)
            local bar = self:GetFrameRef("Bar")
            if not panel or not bar then return false end

            local flag = 0

            if name == "buff" then
                flag = 1                                                -- 위로 쌓기.
            elseif name == "debuff" then
                flag = -1                                               -- 아래로 쌓기.
            else
                return false                                            -- 아니면 날려 버림
            end

            local tip = self:GetFrameRef("Tip")
            if not tip then return false end
            local width = tip:GetWidth() or 200                         -- 가로 크기
            print(panel:GetWidth(), width, bar:GetWidth())

            local size = (ICON_SIZE or 24)
            local padding = 2                                           -- 오라 사이의 공간

            local ex = math.floor(width / (size + padding))
            if ex <= 0 then return false end                            -- 툴팁이 너무 좁아도 최소 한 개도 놓기 힘들다면 이건 툴팁 오류다. 그러니 퇴근
            local w = ((size + padding) * ex) - padding                 -- 이게 필요한 실제 가로 크기다.
            local x, y = ((width - w) / 2), padding                     -- 시작 위치이다.

            local idx = 0
            local startX = x
            for i = 1, 40, 1 do
                local iconName = ("%s%02d"):format(name, i)
                local icon = self:GetFrameRef(iconName)
                if not icon or not icon:IsShown() then return true end  -- 그냥 날려 버림 앖다는 말을 그 뒤도 없다는 말임. 그리고 안 보인다는 말은 그뒤는 버프가 없다는 것임..제미나이 ... 잘 들으시오.
                
                -- 여기서 이제 위치 무공을 펼치시면 되오!
                if flag > 0 then                                        -- 버프다
                    icon:SetPoint("BOTTOMLEFT", panel, "TOPLEFT", startX, y - padding)
                else                                                    -- 디버프다
                    icon:SetPoint("TOPLEFT", panel, "BOTTOMLEFT", startX, y)
                end
                -- 나머지 계산은 CPU에 부감이 되니 조금 줄여 보자
                startX = startX + (size + padding)
                idx = idx + 1
                if idx >= ex then
                    idx = 0
                    startX = x
                    y = y + (size + padding)
                end 
            end

            return true
        ]==]
    
        AURA_Pos = [==[ 
            for _, auraName in ipairs(AURAS) do
                if not self:Run(AURA_UpdatePos, auraName) then
                    return false
                end
            end
            return true
        ]==]
    ]=])

    -- 설정값 반영 (마지막에 실행하여 ICON_SIZE를 덮어씌움)
    aura:Execute(([=[ 
        ICON_SIZE = %d 
    ]=]):format(SS_TipDB.iconSize or 24))

    -- 위치를 잡는다.
    local function SetPanelPoint(self)
        local barPos = SS_TipDB.barPosType or 0 
        aura.buff:ClearAllPoints(); aura.debuff:ClearAllPoints()
        
        if barPos == 0 or barPos == 3 then --[[내부 또는 체력바 사용 안함]]
            aura.buff:SetPoint("BOTTOMLEFT", self, "TOPLEFT", 0, 0)
            aura.debuff:SetPoint("TOPLEFT", self, "BOTTOMLEFT", 0, 0)
        elseif barPos == 1 then -- [하단바]
            aura.buff:SetPoint("BOTTOMLEFT", self, "TOPLEFT", 0, 0)
            aura.debuff:SetPoint("TOPLEFT", GameTooltipStatusBar, "BOTTOMLEFT", 0, -5)
        elseif barPos == 2 then -- [상단바]
            aura.buff:SetPoint("BOTTOMLEFT", GameTooltipStatusBar, "TOPLEFT", 0, 5)
            aura.debuff:SetPoint("TOPLEFT", self, "BOTTOMLEFT", 0, 0)
        end
    end

    -- 타 모듈과 구별을 위해 이름을 다르게
    --func.SetAuraPoint = SetPanelPoint

    --- 여기서 오라를 기록 해보자
    local function IsMineAura(unit, data)
        if not data then return false end
        if unit and unit == "player" then return true end
        if data.isPlayerAura or data.isMine then return true end
        local source = data.sourceUnit
        if source and not func.IsSecretValue(source) then
            if UnitIsUnit(source, "player") or UnitIsUnit(source, "pet") then return true end
        end
        return false
    end

    local function CanDispelAura(dispelName)
        if not dispelName or func.IsSecretValue(dispelName) then return false end
        return dispelName ~= ""
    end

    -- 🎯 [명품 매트릭스]
    local AuraMatrix = {
        ["HELPFUL"] = {
            ["IsAura"] = function(unit, data)
                if unit == "player" then return true end
                if SS_TipDB.onlyAuraMine and not IsMineAura(unit, data) then return false end
                if SS_TipDB.canAuraSteal and not CanDispelAura(data.dispelName) then return false end
                return true
            end,
            ["BorderColor"] = function(unit, data)
                local isMine = IsMineAura(unit, data)
                local r, g, b, a = 0.3, 0.4, 0.5, 0.6
                if CanDispelAura(data.dispelName) then r, g, b, a = 0.2, 0.6, 1, 1 end
                local alpha = (isMine or UnitIsUnit(unit, "player")) and 1.0 or 0.5
                return r, g, b, a, (isMine and 1.0 or 0.7), alpha
            end,
        },
        ["HARMFUL"] = {
            ["IsAura"] = function(unit, data)
                if unit == "player" then return true end
                if SS_TipDB.onlyAuraMine and not IsMineAura(unit, data) then return false end
                if SS_TipDB.canAuraSteal and not CanDispelAura(data.dispelName) then return false end
                return true
            end,
            ["BorderColor"] = function(unit, data)
                local isMine = IsMineAura(unit, data)
                local r, g, b, a = 0.6, 0.1, 0.1, 0.8
                if CanDispelAura(data.dispelName) then r, g, b, a = 0.7, 0.3, 1, 1 end
                local alpha = (isMine or UnitIsUnit(unit, "player")) and 1.0 or 0.4
                return r, g, b, a, (isMine and 1.0 or 0.6), alpha
            end,
        },
    }

    local function HideIcons(panel)
        if not panel or not panel.icons then return end
        local icons = panel.icons
        for _, icon in ipairs(icons) do
            if icon:IsShown() then  icon:Hide()
            else                    break  end
        end
    end

    -- 🧹 [전담 소각조: 자식까지 싹 다 잡으시오!!] ㅡㅡ;; 툭!! 🥩🥊
    local function CleanAuras()
        if aura.buff.icons then HideIcons(aura.buff) end
        if aura.debuff.icons then HideIcons(aura.debuff) end
    end

    -- 🎯 [엔진: 가변 너비 여백 보정 엔진]
    local function RefreshIconsModern(panel, unit, filter)
        if not unit or not panel or not func then HideIcons(panel) return end
        
        local idx = 0
        local matrix = AuraMatrix[filter]
        local auraIDs = C_UnitAuras.GetUnitAuraInstanceIDs(unit, filter)

        -- 오라가 없으면 즉시 소각조 투입
        if not auraIDs or #auraIDs == 0 then HideIcons(panel) return end

        for _, auraID in ipairs(auraIDs) do
            local data = C_UnitAuras.GetAuraDataByAuraInstanceID(unit, auraID)
            
            -- 가주님의 매트릭스 통과 여부 확인
            if data and matrix.IsAura(unit, data) then
                idx = idx + 1
                local frame = panel.icons[idx]
                
                if frame then
                    -- 🔍 [수사 결과 반영] 전부 소문자로 기강을 잡았습니다!
                    frame.icon:SetTexture(data.icon)
                    frame.count:SetText(C_UnitAuras.GetAuraApplicationDisplayCount(unit, auraID, 2, 1000) or "")
                    
                    local dur = C_UnitAuras.GetAuraDuration(unit, auraID)
                    if dur then frame.cooldown:SetCooldownFromDurationObject(dur, true) end
                    
                    local r, g, b, a, br, al = matrix.BorderColor(unit, data)
                    
                    -- 보더(border)와 아이콘(icon) 색상 입히기
                    frame.border:SetVertexColor(r, g, b, a)
                    frame.icon:SetVertexColor(br, br, br)
                    frame.icon:SetAlpha(al)
                    
                    frame:Show()
                end
            end
        end

        -- [전담 소각조] 남은 아이콘들은 싹 다 숨깁니다.
        for i = idx + 1, 40 do
            local icon = panel.icons[i]
            if icon and icon:IsShown() then 
                icon:Hide()
            else 
                return -- 하나라도 꺼져 있으면 그 뒤는 이미 꺼진 것이니 퇴근!
            end
        end
    end

    local function TriggerAuraPos(unit)
        RefreshIconsModern(aura.buff, unit, "HELPFUL")
        RefreshIconsModern(aura.debuff, unit, "HARMFUL")
        aura:Execute([=[ self:Run(AURA_Pos) ]=])
    end

    --
    -- [SetAlpha 기강 잡기] ㅡㅡ;; 툭!! 🥩
    hooksecurefunc(GameTooltip, "SetAlpha", function(self, alpha)
        -- 알파 부분은 나에게 생각이 있소....일단 테스트 부터 해 봅시다..
    end)

    -- 초기화
    GameTooltip:HookScript("OnTooltipCleared", CleanAuras)
    GameTooltip:HookScript("OnHide", CleanAuras)

    -- 🎯 [사이즈 감시조: 툴팁이 변하면 0.1초 컷 재배치!!]
    GameTooltip:HookScript("OnSizeChanged", function(self)
        if self:IsForbidden() or not SS_TipDB.isAuraIcon or not func or not func.GetSafeUnit then CleanAuras() return end
        if not SS_TipDB or not SS_TipDB.isAuraIcon then CleanAuras() return end

        local unit = func.GetSafeUnit(self)
        CleanAuras()
        if unit then
--            SetPanelPoint(self)
            TriggerAuraPos(unit)
        end
    end)

    -- 🎯 [버프 감시조: 툴팁과 일심동체!!]
    local eTime = 0
    GameTooltip:HookScript("OnUpdate", function(self, e)
        if self:IsForbidden() or not SS_TipDB.isAuraIcon or not func or not func.GetSafeUnit then return end
        if not SS_TipDB or not SS_TipDB.isAuraIcon then CleanAuras() return end
        eTime = eTime + e
        if eTime >= 0.1 then
            local unit = func.GetSafeUnit()
            if unit then
--                SetPanelPoint(self)
                TriggerAuraPos(unit)
            end
            -- 정밀 타이머를 만들어 실행 시키되 렉이나 컴터가 노인네라 느린 컴터를 위해 바로 리셋
            eTime = eTime - 0.1
            if eTime >= 0.1 then
                eTime = 0
            end
        end
    end)

    TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Unit, function(self, data)
        if self:IsForbidden() or not data then return end
        if not SS_TipDB or not SS_TipDB.isAuraIcon then CleanAuras() return end
        do
            local unit = func.GetSafeUnit(self)
            CleanAuras()
            if unit then
--                SetPanelPoint(self)
                TriggerAuraPos(unit)
            end
        end
    end)
    SetPanelPoint(GameTooltip)
end)

func.InsertOptions(L["AURA_SETTINGS"] or "Aura", 
    function(parent)
        local y = -16
        -- 🚀 기존 체크박스들
        func.CreateCB(parent, "Aura_ShowIcon", L["SHOW_AURA_ICON"] or "Display Aura Icons", "isAuraIcon"):SetPoint("TOPLEFT", 16, y); y = y - 32
        func.CreateCB(parent, "Aura_OnlyMine", L["AURA_ONLY_MINE"] or "Only Mine", "onlyAuraMine"):SetPoint("TOPLEFT", 16, y); y = y - 32
        func.CreateCB(parent, "Aura_CanSteal", L["AURA_CAN_STEAL"] or "Dispels/Stealable Only", "canAuraSteal"):SetPoint("TOPLEFT", 16, y); y = y - 40
    end,
    function()
        local cb1 = _G["SS_Tip_CB_Aura_ShowIcon"]; if cb1 then cb1:SetChecked(SS_TipDB.isAuraIcon) end
        local cb2 = _G["SS_Tip_CB_Aura_OnlyMine"]; if cb2 then cb2:SetChecked(SS_TipDB.onlyAuraMine) end
        local cb3 = _G["SS_Tip_CB_Aura_CanSteal"]; if cb3 then cb3:SetChecked(SS_TipDB.canAuraSteal) end
    end
)