local addonName, addonTable = ...
addonTable.func = addonTable.func or {}
addonTable.L = addonTable.L or {}
local L = addonTable.L
local func = addonTable.func
local SS_Tip = addonTable.SS_Tip
if not SS_Tip then return end

-- 🚀 [CPU 가속용 로컬 캐싱] ㅡㅡ;; 툭!! 🥩
local UnitHealth = UnitHealth
local UnitHealthMax = UnitHealthMax
local GameTooltipStatusBar = GameTooltipStatusBar
local UnitHealthPercent = UnitHealthPercent
local CurveConstants = CurveConstants
local C_StringUtil = C_StringUtil
local TooltipDataProcessor = TooltipDataProcessor
local GameTooltip = GameTooltip
local floor = math.floor
local format = string.format
local _G = _G
local GHOST = _G.GHOST
local DEAD = _G.DEAD

-- 🎯 [Bar 전용 DB/변수 정리]
SS_TipDB = SS_TipDB or {}
if SS_TipDB.barPosType == nil then SS_TipDB.barPosType = 0 end
if SS_TipDB.viewType == nil then SS_TipDB.viewType = 0 end
if SS_TipDB.viewPercentType == nil then SS_TipDB.viewPercentType = 1 end

func.InsertInit(function()
    local bar = GameTooltipStatusBar

    -- 🎨 [기본 셋팅]
    bar:SetAlpha(1)
    bar:SetHeight(10)
    bar:SetStatusBarTexture("Interface\\ChatFrame\\ChatFrameBackground")
    bar:SetStatusBarColor(0.1, 0.9, 0.1) 

    if not bar.bg then
        bar.bg = bar:CreateTexture(nil, "BACKGROUND")
        bar.bg:SetAllPoints()
        bar.bg:SetColorTexture(0, 0, 0, 0.6) 
    end

    -- ⚓ [위치 고정 함수] 
    local function ResetBarPosition()
        if not (SS_TipDB or SS_TipDB.barPosType) then return end
        bar:ClearAllPoints()
        if SS_TipDB.barPosType == 0 then
            GameTooltip:SetPadding(0, 14)
            bar:SetPoint("BOTTOMLEFT", GameTooltip, "BOTTOMLEFT", 8, 8)
            bar:SetPoint("BOTTOMRIGHT", GameTooltip, "BOTTOMRIGHT", -8, 8)
            --GameTooltip:Show()
        elseif SS_TipDB.barPosType == 1 then
            bar:SetPoint("TOPLEFT", GameTooltip, "BOTTOMLEFT", 1, -5)
            bar:SetPoint("TOPRIGHT", GameTooltip, "BOTTOMRIGHT", -1, -5)
        elseif SS_TipDB.barPosType == 2 then
            bar:SetPoint("BOTTOMLEFT", GameTooltip, "TOPLEFT", 1, 5)
            bar:SetPoint("BOTTOMRIGHT", GameTooltip, "TOPRIGHT", -1, 5)
        else
            bar:SetPoint("BOTTOMLEFT", SS_Tip, "TOPLEFT", 1, 5)
            bar:SetPoint("BOTTOMRIGHT", SS_Tip, "TOPRIGHT", -1, 5)
        end
    end

    if not bar.text then
        local fontName, fontHeight, fontFlags = GameTooltipHeaderText:GetFont()
        bar.text = bar:CreateFontString(nil, "OVERLAY")
        bar.text:SetFont(fontName or "Fonts\\2002.TTF", 12, "OUTLINE")
        bar.text:SetPoint("CENTER", bar, "CENTER", 0, 1)
    end

    local function SetHealth(self, unit)
        do
            if not unit or not self.text or not SS_TipDB or not SS_TipDB.viewType or SS_TipDB.viewType == 3 then return end

            -- 1. 데이터 낚시 (연산은 블자 함수에 일임! 🥩)
            local value = UnitHealthPercent(unit, true, CurveConstants.ScaleTo100) or 100
            local vpType = (SS_TipDB and SS_TipDB.viewPercentType) or 1
            
            local precision = (vpType == 1 and 1) or (vpType == 2 and 2) or 0
            local pctStr = format("%s%%", func.SafeCall(C_StringUtil.RoundToNearestString, value, precision) or floor(value))
    
            local vType = (SS_TipDB and SS_TipDB.viewType) or 0
            local curHP = UnitHealth(unit) or 0
            local maxHP = UnitHealthMax(unit) or 1
    
            local finalText = ""

            if vType == 1 then
                finalText = pctStr
            elseif vType == 2 then
                finalText = format("%s / %s", curHP, maxHP)
            elseif vType == 3 then
                finalText = format("%s / %s (%s)", curHP, maxHP, pctStr)
            elseif vType == 4 then
                finalText = format("%s / %s", AbbreviateNumbers(curHP), AbbreviateNumbers(maxHP))
            elseif vType == 5 then
                finalText = format("%s / %s (%s)", AbbreviateNumbers(curHP), AbbreviateNumbers(maxHP), pctStr)
            else
                finalText = pctStr
            end
    
            self.text:SetText(finalText)
        end
    end


    local timer = 0
    GameTooltip:HookScript("OnUpdate", function(self, elapsed)
        do
            if self:IsForbidden() or not SS_TipDB or not SS_TipDB.viewType or SS_TipDB.viewType == 3 then return end

            -- 👮 [핵심] func.GetSafeUnit이 실존하는지 0.1초 만에 쩍!! 확인하고 부르시오!!
            if not (func and func.GetSafeUnit) then return end

            timer = timer + elapsed
            if timer >= 0.1 then 
                timer = 0
                
                local unit = func.GetSafeUnit(self)
                if not unit then return end
                        
                if UnitIsGhost(unit) then
                    return
                elseif UnitIsDead(unit) then
                    return
                end
                SetHealth(bar, unit)
            end
        end
    end)

    local function ResetPadding(self)
        if GameTooltip:IsForbidden() or not SS_TipDB or not SS_TipDB.barPosType then return end
        
        GameTooltip:SetPadding(0, 0)
    end

    bar:HookScript("OnHide", ResetPadding)
    GameTooltip:HookScript("OnShow", function(self)
        if self:IsForbidden() then return end
        if not (func and func.SafeUnitIsUnit) or not bar:IsShown() then ResetPadding() return end

        local unit = func.SafeUnitIsUnit("mouseover")
        if not unit then return end

        if UnitIsGhost(unit) then
            bar.text:SetText(string.format("|cff00ffff%s|r", GHOST or "Ghost"))
        elseif UnitIsDead(unit) then
            bar.text:SetText(string.format("|cffff0000%s|r", DEAD or "Dead"))
        else
            SetHealth(bar, unit)
        end

        ResetBarPosition()
    end)
    GameTooltip:HookScript("OnTooltipCleared", ResetPadding)
    GameTooltip:HookScript("OnHide", ResetPadding)


    -- 🎯 [Unit 툴팁 전용 처리] ㅡㅡ;; 툭!! 🧼
    TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Unit, function(self, data)
        do
            if self:IsForbidden() or not GameTooltipStatusBar:IsVisible() or not data then return end
            if not (func and func.SafeUnitIsUnit) then return end
        
            local unit = func.SafeUnitIsUnit("mouseover")
            if not unit then return end

            if UnitIsGhost(unit) then
                bar.text:SetText(string.format("|cff00ffff%s|r", GHOST or "Ghost"))
            elseif UnitIsDead(unit) then
                bar.text:SetText(string.format("|cffff0000%s|r", DEAD or "Dead"))
            else
                SetHealth(bar, unit)
            end
    
            ResetBarPosition()
        end
    end)
end)

func.InsertReset(function()
    SS_TipDB = SS_TipDB or {}
    SS_TipDB.barPosType = 0
    SS_TipDB.viewType = 0 
    SS_TipDB.viewPercentType = 1 
end)

-- [Modules/Bar.lua] 하단부 옵션은 그대로 유지 ㅡㅡ;; 툭!! 🧼
-- 🏗️ [설정창 기강 잡기] ㅡㅡ;; 툭!! 🧼
func.InsertOptions(L["BAR_SETTINGS"] or "Health Bar", 
    function(parent)
        do
            local y = -16
        
            -- A. [위치 설정] 드롭다운
            local posItems = {
                { text = L["BAR_POS_INSIDE"] or "Inside", value = 0 },
                { text = L["BAR_POS_BOTTOM"] or "Bottom", value = 1 },
                { text = L["BAR_POS_TOP"] or "Top",       value = 2 },
                { text = (DISABLE or "Disable"),          value = 3 },
            }
            local dd1 = func.CreateDD(parent, "Bar_Pos", L["BAR_POSITION"] or "Bar Position", posItems, "barPosType"):SetPoint("TOPLEFT", 0, y)
            y = y - 60
    
            -- B. [표시 스타일] 드롭다운
            local viewItems = {
                { text = "Percentage (%)",           value = 0 },
                { text = "Current / Max",           value = 1 },
                { text = "Current / Max (%)",       value = 2 },
                { text = "Abbreviated",             value = 3 },
                { text = "Abbreviated (%)",         value = 4 },
            }
            func.CreateDD(parent, "Bar_View", L["DISPLAY_STYLE"] or "Display Style", viewItems, "viewType"):SetPoint("TOPLEFT", 0, y)
            y = y - 60
    
            -- C. [소수점 정밀도] 슬라이더
            local slider = func.CreateSlider(parent, "Bar_Precision", L["PRECISION"] or "Precision", 0, 2, 1, "viewPercentType")
            slider:SetPoint("TOPLEFT", 20, y - 20)
            slider.Low:SetText("0"); slider.High:SetText("2")
        end
    end,

    function()
        do
            -- 🕵️ 드롭다운 및 슬라이더 동기화 수사
            local ddPos = _G["SS_Tip_DD_Bar_Pos"]
            if ddPos then
                local val = SS_TipDB.barPosType or 0
                UIDropDownMenu_SetSelectedValue(ddPos, val)
                -- A. [위치 설정] 드롭다운
                local posItems = {
                    { text = L["BAR_POS_INSIDE"] or "Inside", value = 0 },
                    { text = L["BAR_POS_BOTTOM"] or "Bottom", value = 1 },
                    { text = L["BAR_POS_TOP"] or "Top",       value = 2 },
                    { text = (DISABLE or "Disable"),          value = 3 },
                }
                UIDropDownMenu_SetText(ddPos, posItems[val])
            end

            local ddView = _G["SS_Tip_DD_Bar_View"]
            if ddView then
                local val = SS_TipDB.viewType or 0
                UIDropDownMenu_SetSelectedValue(ddView, val)
                -- B. [표시 스타일] 드롭다운
                local viewItems = {
                    { text = "Percentage (%)",           value = 0 },
                    { text = "Current / Max",           value = 1 },
                    { text = "Current / Max (%)",       value = 2 },
                    { text = "Abbreviated",             value = 3 },
                    { text = "Abbreviated (%)",         value = 4 },
                }
                UIDropDownMenu_SetText(ddView, viewItems[val])
           end

            local slider = _G["SS_Tip_SL_Bar_Precision"]
            if slider then
                slider:SetValue(SS_TipDB.viewPercentType or 1)
            end
        end
    end
)