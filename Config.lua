local addonName, addonTable = ...
addonTable.func = addonTable.func or {}
addonTable.L = addonTable.L or {}
local L = addonTable.L
local func = addonTable.func
local SS_Tip = addonTable.SS_Tip
if not SS_Tip then return end

-- 🕵️ 1. 메인 본부 등록 (분신술 방지! 딱 한 번만! 🏗️)
local frame = CreateFrame("Frame", "SS_ConfigFrame", InterfaceOptionsFramePanelContainer)
frame.name = addonName
frame:Hide()

-- 🛡️ [수사 핵심] 이 'mainCategory'가 모든 자식들의 유일한 '아빠'입니다!
local mainCategory = Settings.RegisterCanvasLayoutCategory(frame, frame.name)
Settings.RegisterAddOnCategory(mainCategory)

-- 🚀 [OnShow] 메인 화면 그리기
frame:SetScript("OnShow", function(self)
    if self.isBuilt then return end
    local desc = self:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
    desc:SetPoint("TOPLEFT", 16, -16)
    desc:SetText(L["MAIN_DESCRIPTION"] or "Tooltip enhancement project.")
    
    local resetBtn = CreateFrame("Button", nil, self, "UIPanelButtonTemplate")
    resetBtn:SetSize(120, 25); resetBtn:SetPoint("BOTTOMRIGHT", -16, 16)
    resetBtn:SetText(L["RESET_ALL"] or "Reset All")
    resetBtn:SetScript("OnClick", function() StaticPopup_Show("SS_TIP_CONFIRM_RESET") end)
    frame:Show()
    self.isBuilt = true
end)

-- 🧹 [전체 초기화 엔진]
func.ResetAllOptions = function()
    if func.factory and func.factory.Reset then
        for _, resetFunc in ipairs(func.factory.Reset) do
            if type(resetFunc) == "function" then resetFunc() end
        end
    end
end

-- 🔄 [전원 기상] 새로고침 엔진 (이게 돌아가야 체크박스가 살아남!) 🥩
func.RefreshOptionsAll = function()
    if func.factory and func.factory.Options then
        for _, group in ipairs(func.factory.Options) do
            if group.refresh then pcall(group.refresh) end
        end
    end
end

-- 🕵️ [확인 창]
StaticPopupDialogs["SS_TIP_CONFIRM_RESET"] = {
    text = "Do you really want to reset all settings? 🧼",
    button1 = "Yes", button2 = "No",
    OnAccept = function() func.ResetAllOptions(); func.RefreshOptionsAll() end,
    timeout = 0, whileDead = true, hideOnChar = true,
}

-- ============================================================
-- 🚀 [비서의 기술 적용] 자식들(Unit 등) 등록 및 리프레쉬 기강 잡기! 🥩
-- ============================================================
C_Timer.After(0.5, function()
    if not func.factory or not func.factory.Options then return end

    for _, group in ipairs(func.factory.Options) do
        local cTitle = group.title or group.name
        if cTitle and cTitle ~= (L["MAIN_TITLE"] or addonName) then
            local subFrame = CreateFrame("Frame", nil, frame)
            
            -- 🛡️ 아빠(mainCategory)를 명시적으로 지정! 쩍쩍!! 🍌
            local subCategory = Settings.RegisterCanvasLayoutSubcategory(mainCategory, subFrame, cTitle)
            
            subFrame:SetScript("OnShow", function(self)
                -- 1. 처음 열릴 때 가구 배치 (그리기)
                if not self.isBuilt then
                    if group.create then group.create(self) end
                    self.isBuilt = true
                end
                
                -- 2. 열릴 때마다 DB 값 읽어오기 (새로고침!) 🧼✨
                -- 이게 없으면 체크박스가 죄다 언체크로 보입니다!
                if group.refresh then 
                    group.refresh() 
                end
            end)
        end
    end
end)