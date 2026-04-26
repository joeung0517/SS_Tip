--[[ Target.lua  ]]
local addonName, addonTable = ...
addonTable.func = addonTable.func or {}
addonTable.L = addonTable.L or {} -- 🚀
local L = addonTable.L
local func = addonTable.func
local SS_Tip = addonTable.SS_Tip
if not SS_Tip then return end

local _G = _G
local TARGET = _G.TARGET
local UNIT_YOU = _G.UNIT_YOU
local TooltipDataProcessor = TooltipDataProcessor
local UnitExists = UnitExists
local pcall = pcall

-- 🎯 [Item 전용 DB 초기화]
SS_TipDB = SS_TipDB or {}
if SS_TipDB.isTarget == nil then SS_TipDB.isTarget = true end

func.InsertInit(function()
    if not SS_TipDB.isTarget then return end

    local function IsItMe(unit)
        if not unit or not UnitExists(unit) then return nil end

        local myName = GetUnitName("player", true)
        local targetName = GetUnitName(unit, true)

        if myName and targetName and (myName == targetName) then
            return ("|cffff3030%s|r"):format(UNIT_YOU or "YOU") --"|cffff3030" .. (UNIT_YOU or "YOU") .. "|r"
        elseif targetName then
            return targetName
        end
        return nil
    end

    TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Unit, function(self, data)
        do
            if self:IsForbidden() or not func or not func.SafeUnitIsUnit then return end
            local unit = func.SafeUnitIsUnit("mouseover")
            if not unit or unit == "" or func.IsSecretValue(unit) then return end

            local target = ("%s%s"):format(unit, "target")
            local ok, exists = pcall(UnitExists, target)
            
            if ok and exists then
                local sec, line = pcall(func.GetTooltipLine , self, TARGET)
                if sec then
                    local tName = IsItMe(target)
                    if line then    -- 라인을 찾았으면 대상 이름 교체.
                        line:SetFormattedText("%s: %s", TARGET, tName)
                    else            -- 라인을 못 찾았으면 추가.
                        self:AddLine(("%s: %s"):format(TARGET, tName), 1, 1, 1, true)
                    end
                end
            end
        end
    end)
end)

func.InsertReset(function()
    SS_TipDB = SS_TipDB or {}
    SS_TipDB.isTarget = true
end)

-- [Modules/Target.lua] 하단부

func.InsertOptions(L["ITEM_SETTINGS"], 
    function(parent)
        local y = -16
        
        func.CreateCB(parent, "Target", L["SHOW_ICON"], "isTarget"):SetPoint("TOPLEFT", 16, y)
    end,

    function()
        local keys = {
            ["Target"]           = SS_TipDB.isTarget,
        }
        
        for id, val in pairs(keys) do
            local cb = _G["SS_Tip_CB_" .. id]
            if cb then cb:SetChecked(val) end
        end
    end
)