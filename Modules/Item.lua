local addonName, addonTable = ...
addonTable.func = addonTable.func or {}
addonTable.L = addonTable.L or {} -- 🚀
local L = addonTable.L
local func = addonTable.func
local SS_Tip = addonTable.SS_Tip
if not SS_Tip then return end

local GetItemQualityColor = GetItemQualityColor
local GetItemIconByID = GetItemIconByID or C_Item.GetItemIconByID
local C_ToyBox = C_ToyBox
local C_CurrencyInfo = C_CurrencyInfo
local C_MountJournal = C_MountJournal
local TooltipUtil = TooltipUtil
local C_Item = C_Item
local _G = _G
local pcall = pcall
local type = type

-- 🎯 [Item 전용 DB 초기화]
SS_TipDB = SS_TipDB or {}
if SS_TipDB.isItemIcon == nil then SS_TipDB.isItemIcon = true end
if SS_TipDB.isColorBlindMode == nil then SS_TipDB.isColorBlindMode = false end

func.InsertInit(function()

    if not SS_TipDB.isItemIcon then return end

    -- 🎨 [색상 보정 연구소]
    local function GetCorrectedQualityColor(quality)
        local r, g, b = GetItemQualityColor(quality)
        if SS_TipDB.isColorBlindMode then
            if quality == 3 then r, g, b = 0, 0.8, 1      -- 희귀
            elseif quality == 4 then r, g, b = 0.6, 0.1, 1 -- 서사
            elseif quality == 5 then r, g, b = 1, 0.9, 0   -- 전설
            end
        end
        return r, g, b
    end

    local function UpdateItemStyle(self)
        if not self or self:IsForbidden() or not self:IsVisible() or not SS_TipDB.isItemIcon then return end

        do
            -- [Step 1] 데이터 확보 (pcall 방패!)
            local success, data = pcall(self.GetTooltipData, self)
            if not success or not data then return end

            local quality, texture = 0, nil
            local dType = data.type

            -- [Step 2] 타입별 분기 수사 (글로벌 방탄 버전)
            pcall(function()
                if dType == Enum.TooltipDataType.Toy then
                    _, _, _, texture = C_ToyBox.GetToyInfo(data.id)
                elseif dType == Enum.TooltipDataType.Currency then
                    local info = C_CurrencyInfo.GetCurrencyInfo(data.id)
                    if info then texture, quality = info.iconFileID, info.quality end
                elseif dType == Enum.TooltipDataType.Achievement then
                    _, _, _, _, _, _, _, texture = GetAchievementInfo(data.id)
                elseif dType == Enum.TooltipDataType.Mount then
                    _, _, texture = C_MountJournal.GetMountInfoByID(data.id)
                elseif dType == Enum.TooltipDataType.Item then
                    local _, itemLink = TooltipUtil.GetDisplayedItem(self)
                    if itemLink then
                        _, _, quality, _, _, _, _, _, _, texture = GetItemInfo(itemLink)
                    end
                    -- 캐시 안 됐을 때 백업 낚시 🎣
                    if not texture then
                        texture = GetItemIconByID(data.id)
                        quality = C_Item.GetItemQualityByID(data.id) or 0
                    end
                end
            end)

            -- [Step 3] 테두리 및 아이콘 똭!
            pcall(function()
                    if quality and quality > 0 and self.NineSlice and self.NineSlice.SetBorderColor then
                    local r, g, b = GetCorrectedQualityColor(quality)
                    self.NineSlice:SetBorderColor(r, g, b, 1)
                end
            end)

            pcall(function() 
                if texture and not (type(texture) == "boolean") and SS_TipDB.isItemIcon then
                    local line = func.GetFirstValidLine(self)
                    if line then
                        local txt = line:GetText() or ""
                        local size = SS_TipDB.iconSize or 24
                        line:SetText(("|T%s:%d:%d:0:0|t %s"):format(texture, size, size, txt))
                    end
                end
            end)            
        end
    end

    -- ⚓ [포위망 설정] ㅡㅡ;; 툭!!
    local itemLikeTypes = {
        Enum.TooltipDataType.Item,        -- 0: 일반 아이템
        Enum.TooltipDataType.Achievement, -- 9: 업적
        Enum.TooltipDataType.Mount,       -- 10: 탈것
        Enum.TooltipDataType.Recipe,      -- 12: 도안/제작법 (추가됨! 🍌)
        Enum.TooltipDataType.Currency,    -- 19: 화폐
        Enum.TooltipDataType.Toy,         -- 25: 장난감 (추가됨! 🍌)
    }


    -- 반복문으로 모든 타입에 대해 엔진 가동! 🚀
    for _, dType in ipairs(itemLikeTypes) do
        TooltipDataProcessor.AddTooltipPostCall(dType, function(self, data) 
            UpdateItemStyle(self) 
        end)
    end

    -- 2. 🎯 비교 창 & 옛날 방식 강제 훅!
    local tooltips = { 
        -- GameTooltip, -- 기본은 위에서 이미 하므로 
        ShoppingTooltip1, ShoppingTooltip2, 
        ItemRefTooltip, 
        ItemRefShoppingTooltip1, ItemRefShoppingTooltip2,
    }

    for _, tt in pairs(tooltips) do
        if tt then
            tt:HookScript("OnShow", UpdateItemStyle)
        end
    end
end)

func.InsertReset(function()
    SS_TipDB = SS_TipDB or {}
    SS_TipDB.isItemIcon = true
    SS_TipDB.isColorBlindMode = false
end)

-- [Modules/Item.lua] 하단부

-- 🕵️ 짝지님의 아이템 수사대 입점! (진짜 0.1초 컷 리마스터 🧼)
func.InsertOptions(L["ITEM_SETTINGS"], 
    -- 🎨 1. [Create] 그리기 수사관 (딱 한 번! 🏗️)
    function(parent)
        local y = -16
        
        -- 🛠️ A. 아이콘 보기 (isItemIcon)
        -- 💡 짝지님의 철학: 이름표는 'SHOW_ICON'으로 통합! 쩍쩍!! 🧼
        func.CreateCB(parent, "Item_Icon", L["SHOW_ICON"], "isItemIcon"):SetPoint("TOPLEFT", 16, y)
        y = y - 32

        -- 🛠️ B. 색약 보정 (isColorBlindMode)
        -- 🛡️ SST_ 접두사를 붙여서 다른 애드온과 겹치지 않게 철통 보안! 👮
        func.CreateCB(parent, "SST_Item_ColorMode", L["COLOR_BLIND_CORRECTION"], "isColorBlindMode"):SetPoint("TOPLEFT", 16, y)
    end,

    -- 🔄 2. [Refresh] 새로고침 수사관 (전원 동기화! 🕵️)
    function()
        -- 🕵️ 체크박스들 기강 잡기!
        local keys = {
            ["Item_Icon"]           = SS_TipDB.isItemIcon,
            ["SST_Item_ColorMode"]  = SS_TipDB.isColorBlindMode, -- 보안 ID로 낚시! 🎣
        }
        
        for id, val in pairs(keys) do
            -- func.CreateCB가 내부적으로 붙이는 접두사 "SS_Tip_CB_" 뒤에 ID 합체!
            local cb = _G["SS_Tip_CB_" .. id]
            if cb then cb:SetChecked(val) end
        end
    end
)