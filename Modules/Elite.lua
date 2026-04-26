local addonName, addonTable = ...
addonTable.func = addonTable.func or {}
addonTable.L = addonTable.L or {}
local L = addonTable.L
local func = addonTable.func
local SS_Tip = addonTable.SS_Tip
if not SS_Tip then return end

-- 🚀 [CPU 가속용 로컬 캐싱] ㅡㅡ;; 툭!! 🥩
local UnitClassification = UnitClassification
local UnitExists = UnitExists
local UnitPlayerControlled = UnitPlayerControlled
local IsInInstance = IsInInstance
local pcall = pcall
local find = string.find
local _G = _G

-- 🎯 [모듈 전용 DB 초기
SS_TipDB = SS_TipDB or {}
if SS_TipDB.isEliteIcon == nil then SS_TipDB.isEliteIcon = true end
if SS_TipDB.hideInInstance == nil then SS_TipDB.hideInInstance = true end


func.InsertReset(function ()
    SS_TipDB = SS_TipDB or {}
    SS_TipDB.isEliteIcon = true
    SS_TipDB.hideInInstance = true
end)

func.InsertInit(function()
    
    local function CleanIcon(self)
        if self.eliteTex then self.eliteTex:Hide() end
    end

    -- 🕵️ [함수형 메인 엔진] 시스템 족보 직접 수사 버전 🥩
    local function ProcessEliteIcon(self, unit, data)
        -- 🚫 인던 필터 (그대로 유지!)
        if SS_TipDB.hideInInstance and IsInInstance() then CleanIcon(self) return end

        do
            -- 🔍 [수사 핵심] 툴팁 글자 대신 시스템 등급 함수(UnitClassification) 사용!! 🧼
            local classification = UnitClassification(unit)
            if not classification or classification == "normal" or classification == "trivial" or classification == "minus"then
                CleanIcon(self)
                return 
            end

            if not self.eliteTex then
                self.eliteTex = self:CreateTexture(nil, "OVERLAY", nil, 1)
            end
            if self.eliteTex:GetParent() ~= self then self.eliteTex:SetParent(self) end

            -- 🎨 [4대 천왕 색상 & 파일 배분] ㅡㅡ;; 툭!! 🥩
            local r, g, b = 1, 1, 1
            local useRareFile = false

            if classification == "rare" then
                -- 🥈 희귀: 은색 (rare_graphic)
                r, g, b = 0.75, 0.75, 0.85
                useRareFile = true
            elseif classification == "rareelite" then
                -- 🥈✨ 희귀 정예: 밝은 은색 (rare_graphic)
                r, g, b = 0.95, 0.95, 1
                useRareFile = true
            elseif classification == "worldboss" then
                -- 🚨 보스: 뻘건색 (elite_graphic)
                r, g, b = 1, 0, 0
            else
                -- 🥇 정예(elite): 원본 금색 (elite_graphic)
                r, g, b = 1, 1, 1
            end

            local texFile = "Interface\\AddOns\\SS_Tip\\Media\\" .. (useRareFile and "rare_graphic" or "elite_graphic")
            self.eliteTex:SetTexture(texFile)
            self.eliteTex:SetVertexColor(r, g, b)
            self.eliteTex:SetSize(72, 72) -- 📏 72 칼각 고정!! 🧼
            
            self.eliteTex:SetAlpha(1) 
            self.eliteTex:ClearAllPoints()
            -- 📍 짝지님의 자존심 좌표 (-28, 18) 💎
            self.eliteTex:SetPoint("TOPLEFT", self, "TOPLEFT", -28, 18) 
            self.eliteTex:Show()
        end
    end    


    GameTooltip:HookScript("OnTooltipCleared", CleanIcon)
    GameTooltip:HookScript("OnHide", CleanIcon)

    TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Unit, function(self, data)
        if self:IsForbidden() or not data or not data.guid then CleanIcon(self) return end
        if not SS_TipDB or not SS_TipDB.isEliteIcon then CleanIcon(self) return end
        do
            CleanIcon(self)
            local unit = func.GetSafeUnit(self)
            if not unit then return end

            if not UnitPlayerControlled(unit) and #data.lines > 1 then
                ProcessEliteIcon(self, unit, data)
            end
        end
    end)
end)

-- 🏗️ 설정창
func.InsertOptions(L["ELITE_SETTINGS"] or "Elite Icon", 
    function(parent)
        local y = -16
        func.CreateCB(parent, "Elite_ShowIcon", string.format("%s %s", L["ELITE"] or "Elite", SHOW or "Show"), "isEliteIcon"):SetPoint("TOPLEFT", 16, y); y = y - 32
        func.CreateCB(parent, "Elite_HideInInst", L["HIDE_IN_INSTANCE"] or "Hide in Instance", "hideInInstance"):SetPoint("TOPLEFT", 16, y)
    end,
    function()
        local cb1 = _G["SS_Tip_CB_Elite_ShowIcon"]; if cb1 then cb1:SetChecked(SS_TipDB.isEliteIcon) end
        local cb2 = _G["SS_Tip_CB_Elite_HideInInst"]; if cb2 then cb2:SetChecked(SS_TipDB.hideInInstance) end
    end
)