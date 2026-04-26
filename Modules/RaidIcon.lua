local addonName, addonTable = ...
addonTable.func = addonTable.func or {}
addonTable.L = addonTable.L or {}
local L = addonTable.L
local func = addonTable.func
local SS_Tip = addonTable.SS_Tip
if not SS_Tip then return end

-- 🚀 [CPU 가속용 로컬 캐싱] ㅡㅡ;; 툭!! 🥩
local GetRaidTargetIndex = GetRaidTargetIndex
local SetRaidTargetIconTexture = SetRaidTargetIconTexture
local GameTooltip = GameTooltip
local TooltipDataProcessor = TooltipDataProcessor
local pcall = pcall
local _G = _G

-- 🎯 [모듈 DB 초기화]
SS_TipDB = SS_TipDB or {}
if SS_TipDB.isRaidIcon == nil then SS_TipDB.isRaidIcon = true end
if SS_TipDB.iconSize == nil then SS_TipDB.iconSize = 24 end

func.InsertInit(function()
    if not SS_TipDB.isRaidIcon then return end

    local raidIcon = GameTooltip:CreateTexture(nil, "OVERLAY", nil, 7) 
    local size = SS_TipDB.iconSize or 24
    raidIcon:SetSize(size, size)
    raidIcon:ClearAllPoints()
    raidIcon:SetPoint("TOPRIGHT", GameTooltip, "TOPLEFT", -2, -10)

    -- 🧹 [소각 수사관] 아이콘을 0.1초 만에 유배 보내는 함수
    local function CleanIcon()
        if raidIcon then raidIcon:Hide() end
    end

    local function AppendRaidIcon(self, unit)
        -- 1. 기초 보안 검문 (금지된 툴팁은 패스! 👮)
        if not (SS_TipDB and SS_TipDB.isRaidIcon) then return end
    
        -- 2. 징표 번호 낚시 (nil이어도 상관없소! 🎣)
        local index = GetRaidTargetIndex(unit)
        
        CleanIcon()

        if index then
            raidIcon:SetTexture("Interface\\TargetingFrame\\UI-RaidTargetingIcons");
            SetRaidTargetIconTexture(raidIcon, index)
            
            raidIcon:Show()
        else
            raidIcon:Hide()
        end

    end
    GameTooltip:HookScript("OnTooltipCleared", CleanIcon)
    GameTooltip:HookScript("OnHide", CleanIcon)
    
    TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Unit, function(self, data)
        if self:IsForbidden() or not data then return end

        do
            local unit = func.GetSafeUnit(self)
            if not unit then return  end
            AppendRaidIcon(self, unit)
        end
    end)
end)

-- 🔄 [Reset 로직] 🧼
func.InsertReset(function()
    SS_TipDB = SS_TipDB or {}
    SS_TipDB.isRaidIcon = true
end)

-- 🏗️ [설정창 입점] 🥩
func.InsertOptions(L["RAID_SETTINGS"] or "Raid Icon", 
    function(parent)
        local cb = func.CreateCB(parent, "Raid_ShowIcon", L["SHOW_ICON"] or "Show Icon", "isRaidIcon")
        cb:SetPoint("TOPLEFT", 16, -16)
    end,
    function()
        local cb = _G["SS_Tip_CB_Raid_ShowIcon"]
        if cb then cb:SetChecked(SS_TipDB.isRaidIcon) end
    end
)