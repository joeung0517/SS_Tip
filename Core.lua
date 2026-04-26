local addonName, addonTable = ...
addonTable.func = addonTable.func or {}
local func = addonTable.func

-- 🚀 [CPU 가속] 자주 쓰는 놈들 로컬 유배!! ㅡㅡ;; 툭!!
local _G = _G
local ipairs = ipairs
local type = type
local unpack = unpack

-- [💡 팩토리 대기열 - 럭셔리 패키지형]
func.factory = {
    Init = {},
    Uninit = {},
    Reset = {},
    Events = {}, -- 🚀 짝지님이 말씀하신 이벤트 수사본부!
    Options = {}, -- 📦 여기에 [title, create, refresh]가 다 들어갑니다!
}

-- [🏗️ 메인 엔진 : 우리만의 전광판]
local SS_Tip = CreateFrame("GameTooltip", "SS_GameTooltip", nil, "GameTooltipTemplate")
addonTable.SS_Tip = SS_Tip

-- 🏗️ Insert 시리즈
func.InsertInit = function(f) table.insert(func.factory.Init, f) end
func.InsertUninit = function(f) table.insert(func.factory.Uninit, f) end
func.InsertReset = function(f) table.insert(func.factory.Reset, f) end

func.InsertEvent = function(event, f)
    if not event or type(f) ~= "function" then return end

    -- 1. 처음 등록되는 이벤트인지 확인! 🕵️
    local isFirst = not func.factory.Events[event]
    
    -- 2. 수사팀 창설
    func.factory.Events[event] = func.factory.Events[event] or {}
    table.insert(func.factory.Events[event], f)

    -- 3. 처음일 때만 블리자드 본부에 수사망 등록! 🎣
    if isFirst and addonTable.SS_Tip then
        addonTable.SS_Tip:RegisterEvent(event)
    end
end

-- 🎯 [삼총사 합체] 짝지님의 직관적인 InsertOptions! 🧼
func.InsertOptions = function(title, createFunc, refreshFunc)
    table.insert(func.factory.Options, {
        title = title,
        create = createFunc,    -- 그리기 담당 (1회용)
        refresh = refreshFunc   -- 새로고침 담당 (상주)
    })
end

-- [🔄 ADDON_LOADED : 수사대 출근!]
SS_Tip:RegisterEvent("ADDON_LOADED")
SS_Tip:RegisterEvent("PLAYER_LOGOUT")
SS_Tip:SetScript("OnEvent", function(self, event, ...)
    local args = { ... }
    
    if event == "ADDON_LOADED" and args[1] == addonName then
        do
            -- 폰트 설정 (짝지님의 명품 폰트 기강!)
            local fontName, fontHeight, fontFlags = _G["GameTooltipHeaderText"]:GetFont()
            _G["GameTooltipText"]:SetFont(fontName, fontHeight + 1, fontFlags)
            _G["GameTooltipHeaderText"]:SetFont(fontName, fontHeight + 3, fontFlags)
            _G["GameTooltipTextSmall"]:SetFont(fontName, fontHeight + 1, fontFlags)
        
            for i = 1, 30 do
                local left = _G[self:GetName() .. "TextLeft" .. i]
                local right = _G[self:GetName() .. "TextRight" .. i]
                if left then
                    local size = (i == 1) and (fontHeight + 3) or (fontHeight + 1)
                    left:SetFont(fontName, size, fontFlags)
                end
                if right then
                    right:SetFont(fontName, fontHeight + 1, fontFlags)
                end
            end
        
            -- 🎯 [팩토리 가동] : 진짜 '출근(Init)'할 애들만 불러오기! 🚀
            for _, moduleInit in ipairs(func.factory.Init) do
                if type(moduleInit) == "function" then
                    moduleInit()
                end
            end

            -- ❌ Uninit 루프는 여기서 삭제했습니다! (나중에 '진짜 퇴근'할 때 쓰세요 ㅋㅋㅋㅋ) 🧼

            self:UnregisterEvent("ADDON_LOADED")
        end
        return
    elseif event == "PLAYER_LOGOUT" then
        do
            -- 🎯 [팩토리 가동] : 진짜 '퇴근 (Uninit)'할 애들만 불러오기! 🚀
            for _, moduleUninit in ipairs(func.factory.Uninit) do
                if type(moduleUninit) == "function" then
                    moduleUninit(self, event, unpack(args))
                end
            end
        end
        return
    else
        do
            local eventTeam = func.factory.Events[event]
            if eventTeam then
                for _, funcInTeam in ipairs(eventTeam) do
                    -- SafeCall을 써서 하나가 '지랄 염병' 에러 나도 나머지는 돌아가게! 🛡️
                    if type(funcInTeam) == "function" then
                        funcInTeam(self, event, unpack(args))
                    end
                end
            end
        end
    end
end)