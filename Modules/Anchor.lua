local addonName, addonTable = ...
addonTable.func = addonTable.func or {}
addonTable.L = addonTable.L or {} -- 🚀
local L = addonTable.L
local func = addonTable.func
local SS_Tip = addonTable.SS_Tip
if not SS_Tip then return end

-- 🚀 [CPU 가속용 로컬 캐싱] ㅡㅡ;; 툭!! 🥩
local GetCursorPosition = GetCursorPosition
local GetObjectType = GetObjectType
local UnitExists = UnitExists
local UIParent = UIParent
local _G = _G
local pcall = pcall

-- [1] 기본 위치 및 부모 정보를 저장할 비밀 창고 🧼
local DEFAULT_POS = {}

-- [2] 🎯 Anchor 전용 DB 초기화
local function InitAnchorDB()
    if not SS_TipDB then
        SS_TipDB = {
            AnchorType = 0, -- 0: 기본, 1: 무조건 마우스, 2: 스마트(유닛=고정/오브젝트=마우스)
            isAnchorCombat = false, -- 전투 중 강제 이동 여부
        }
    else
        if SS_TipDB.AnchorType == nil then SS_TipDB.AnchorType = 0 end
        if SS_TipDB.isAnchorCombat == nil then SS_TipDB.isAnchorCombat = false end
    end
end

-- [3] 🕵️ 블리자드 순정 위치 긁어오기 (SafeCall로 럭셔리하게! 🧼)
local function SaveBlizzardDefault()
    -- SafeCall로 좌표 5형제를 안전하게 낚시! 🎣
    local p, rt, rp, x, y = func.SafeCall(GameTooltip.GetPoint, GameTooltip)
        
    if p then
        DEFAULT_POS = { p = p, rt = rt, rp = rp, x = x, y = y }
    end

end

local function SetDefaultPos(tip)
    if not DEFAULT_POS.p then return end
    
    -- tip:SetPoint 등 좌표 설정 전체를 SafeCall로 묶어서 '지랄 염병' 차단! 🛡️
    func.SafeCall(function()
        tip:ClearAllPoints()
        tip:SetPoint(DEFAULT_POS.p, DEFAULT_POS.rt, DEFAULT_POS.rp, DEFAULT_POS.x, DEFAULT_POS.y)
    end)

end

func.InsertInit(function()
    InitAnchorDB()
    SaveBlizzardDefault()
    InitAnchorDB = nil

    -- 🕵️ [짝지님의 명품 함수] 대상 프레임 기준 최적의 앵커 포인트 수사
    local function GetFrameAnchorPoint(frame)
        if not frame or frame == WorldFrame then return "ANCHOR_CURSOR" end
        local fX, fY = frame:GetCenter()
        local mX, mY = GetCursorPosition()
        local scale = UIParent:GetEffectiveScale()
        if not fX or not mX then return "ANCHOR_CURSOR" end -- 방탄 수사 🛡️
        
        mX, mY = mX / scale, mY / scale

        local v = (mY >= fY) and "BOTTOM" or "TOP"
        local h = (mX >= fX) and "LEFT" or "RIGHT"

        -- 예: ANCHOR_BOTTOMLEFT 형태로 반환하여 블리자드 규격에 맞춤! 럭셔리!! 🧼
        return "ANCHOR_" .. v .. h
    end

    -- 1. [Spell.lua 방식 참고] 마우스 아래 프레임 낚시용 함수
    local function GetCurrentMouseFrame()
        -- 최신 API인 GetMouseFoci를 쓰거나, 구형 GetMouseFocus를 쓰거나! 🧼
        local focus = nil
        if GetMouseFoci then
            local foci = GetMouseFoci()
            focus = foci and foci[1] -- 가장 위에 있는 녀석 0.1초 컷! 🎣
        else
            focus = GetMouseFocus()
        end
        
        -- WorldFrame(바닥)이 아닐 때만 "진짜 UI"로 인정! 쩍쩍!! 🧼
        if focus and focus ~= WorldFrame then
            return focus
        end
        return nil
    end

    -- [지능형 앵커 엔진] ㅡㅡ;; 툭!! 🧼
    hooksecurefunc("GameTooltip_SetDefaultAnchor", function(self, parent)
        func.SafeCall(function()
            do
                local inCombat = InCombatLockdown()
            
                -- 1단계: 전투 중 강제 이동 (짝지님의 철통 보안! ⚔️)
                if inCombat and SS_TipDB.isAnchorCombat then
                    SetDefaultPos(self)
                    return
                end
    
                -- 2단계: 타입별 앵커 결정 🥩🥤
                if SS_TipDB.AnchorType == 1 then 
                    -- [무조건 마우스] 낚시꾼 모드! 🎣
                    self:SetOwner(parent, "ANCHOR_CURSOR")
    
                elseif SS_TipDB.AnchorType == 2 then 
                    -- [스마트 위치] 짝지님의 야심작! 🚀
                    
                    -- 🕵️ 수사 개시: 마우스 아래에 유닛이 있나? 아니면 프레임이 있나?
                    local mouseFrame = GetCurrentMouseFrame() -- Spell.lua 방식 낚시!
                    local isUnit = UnitExists("mouseover")
    
                    if isUnit then
                        -- 1. 유닛(플레이어/NPC)이면 기본 고정 위치로! 🧼
                        SetDefaultPos(self)
                    elseif mouseFrame then
                        -- 2. 유닛은 아니지만 '아이콘/버튼' 위라면? 자석 앵커 출동! 🎯
                        local anchorPoint = GetFrameAnchorPoint(mouseFrame)
                        self:SetOwner(parent, anchorPoint)
                    else
                        -- 3. 그 외 순수 바닥(WorldFrame) 등은 마우스에 똭!
                        self:SetOwner(parent, "ANCHOR_CURSOR")
                    end
    
                else 
                    -- [기본 위치 (Type 0)] 순정 지키기 🧼
                    SetDefaultPos(self)
                end
            end
        end)
    end)
        
end)

func.InsertReset(function()
    SS_TipDB = SS_TipDB or {}
    SS_TipDB.AnchorType = 0
    SS_TipDB.isAnchorCombat = false
end)

func.InsertOptions(L["ANCHOR_SETTINGS"] or "Anchor", 
    -- 🎨 1. [Create] 그리기 수사관
    function(parent)
        local y = -30 -- 🏗️ 시작 높이 기강 잡기!
        local dropdownWidth = 250 -- 🎯 기본보다 3배 정도 넉넉하게 기강 잡기!

        local anchorItems = {
            { text = L["ANCHOR_TYPE_DEFAULT"] or "Default", value = 0 },
            { text = L["ANCHOR_TYPE_STICKY"] or "Mouse", value = 1 },
            { text = L["ANCHOR_TYPE_SMART"] or "Smart", value = 2 },
        }

        -- 1. 드롭다운 소환 및 좌표 설정 🎣
        local dd = func.CreateDD(parent, "AnchorType", L["ANCHOR_TYPE"] or "Anchor Position", anchorItems, "AnchorType")
        dd:SetPoint("TOPLEFT", 10, y) -- 👈 좌표가 없어서 안 보였던 겁니다! ㅋㅋㅋㅋ
        y = y - 60 -- 다음 녀석을 위해 자리 양보 🧼

        -- 🎯 [핵심] 폭 조절 기강 잡기! 0.1초 컷! 🧼
        -- 버튼과 텍스트가 들어갈 실제 폭을 설정합니다.
        UIDropDownMenu_SetWidth(dd, dropdownWidth)

        -- 2. 체크박스 소환 및 좌표 설정 🛡️
        local cb = func.CreateCB(parent, "AnchorCombat", L["ANCHOR_COMBAT_MOVE"] or "Force Move in Combat", "isAnchorCombat")
        cb:SetPoint("TOPLEFT", 16, y) -- 👈 체크박스도 똭! 박아주기    
    end,
    -- 🔄 2. [Refresh] 새로고침 수사관 (전원 동기화! 🕵️)
    function()
        if not SS_TipDB then return end -- DB 없으면 퇴근! ㅡㅡ;;

        -- 1. 앵커 타입 드롭다운 동기화 🎣
        local dd = _G["SS_Tip_DD_AnchorType"]
        if dd then
            -- 화면에 표시되는 텍스트까지 럭셔리하게 갱신! 쩍쩍!!
            local anchorItems = {
                [0] = L["ANCHOR_TYPE_DEFAULT"],
                [1] = L["ANCHOR_TYPE_STICKY"],
                [2] = L["ANCHOR_TYPE_SMART"]
            }
            -- UIDropDownMenu_SetText(dd, anchorItems[SS_TipDB.AnchorType] or "")
            UIDropDownMenu_SetSelectedValue(dd, SS_TipDB.AnchorType)
        end

        -- 2. 전투 중 이동 체크박스 동기화 🛡️
        local cb = _G["SS_Tip_CB_AnchorCombat"]
        if cb then
            cb:SetChecked(SS_TipDB.isAnchorCombat)
        end
    end
)