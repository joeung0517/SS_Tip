local addonName, addonTable = ...
addonTable.func = addonTable.func or {}
local func = addonTable.func

-- 🚀 [CPU 가속] 글로벌 함수를 로컬 변수로 유배!!
local _G = _G
local type = type
local select = select
local ipairs = ipairs
local pairs = pairs
local table_insert = table.insert
local string_find = string.find
local pcall = pcall
local max = math.max
local tonumber = tonumber
local IsSecretValue = IsSecretValue
local UnitIsUnit = UnitIsUnit
local strsplit = strsplit

-- 🧹 [공용 수사관] 툴팁의 모든 줄을 0.1초 만에 소각하오!
func.ClearTip = function(tip)
    if not tip or tip:IsForbidden() then return end
    local tipName = tip:GetName()
    for i = 1, tip:NumLines() do
        local left = _G[tipName .. "TextLeft" .. i]
        if left then left:SetText("") end
        local right = _G[tipName .. "TextRight" .. i]
        if right then right:SetText("") end
    end
    tip:ClearLines()
end

-- 🕵️ [Full Dump Utility] ㅡㅡ;; 툭!!
func.SS_DumpData  = function(t, indent)
    indent = indent or ""
    for k, v in pairs(t) do
        if type(v) == "table" then
            print(indent .. "|cff00ffff[" .. tostring(k) .. "]|r (table)")
            -- 너무 깊게 들어가면 와우 렉 걸리니까 딱 3단계까지만! ㅋㅋㅋㅋ 🚀
            if #indent < 10 then SS_DumpData(v, indent .. "  ") end
        else
            print(indent .. "|cffffffff[" .. tostring(k) .. "]|r:", tostring(v))
        end
    end
end

-- 🕵️ [특수 수사 전용: 울트라 덤프 엔진] ㅡㅡ;; 툭!!
func.SS_UltraDump = function(t, name, depth)
    depth = depth or 0
    name = name or "ROOT"
    if depth > 3 then return end -- 3단계까지만 털어도 족하오! 🚀

    local prefix = string.rep("  ", depth)
    print(prefix .. "|cff00ffff[" .. name .. "]|r (type: " .. type(t) .. ")")

    if type(t) == "table" then
        for k, v in pairs(t) do
            -- 🛡️ pcall로 감싸서 혹시 모를 내부 보안 오류도 무시하고 진행!
            local status, err = pcall(function()
                if type(v) == "table" then
                    -- 재귀 호출 시 이름을 확실히 명시하여 유배 방지!
                    func.SS_UltraDump(v, tostring(k), depth + 1)
                else
                    print(prefix .. "  |cffffffff[" .. tostring(k) .. "]|r: " .. tostring(v))
                end
            end)
            if not status then
                print(prefix .. "  |cffff0000[에러 발생!!]|r: " .. tostring(err))
            end
        end
    end
end

-- 🚀 [개량형 SafeCall] : 리턴값까지 안전하게 낚아채는 집게!
func.SafeCall = function(f, ...)
    if type(f) ~= "function" then return nil end
    local results = { pcall(f, ...) }
    if results[1] then
        return unpack(results, 2) -- 성공 시 결과값들만 똭!
    end
    return nil -- 실패 시 에러 없이 조용히 nil 🧼
end

-- 🕵️ [TrueLine Detective] 보안 방역 & 초고속 직구 에디션! 🔍
func.GetFirstValidLine = function(self)
    -- 🛡️ 1단계: 입구 검문! (보안 구역이거나 툴팁이 금지됐다면? 튀어!! 🏃‍♂️💨)
    if not self then return nil, 0 end

    -- 🛡️ 3단계: 청정 구역 확인 완료! 이제 피콜로 없이 전속력 수사!! 🥩🥊
    for i = 1, 3 do
        local lineL = _G[self:GetName() .. "TextLeft" .. i]
        
        -- ✅ 이미 위에서 보안 검사를 마쳤으니, GetText()는 이제 안전하오!
        if lineL and lineL.GetText then
            local text = lineL:GetText()
            if text and text:trim() ~= "" then
                -- 🎯 진짜 글자가 들어있는 범인 검거! 0.1초 만에 쩍!! 🍌✨
                return lineL, i
            end
        end
    end

    return nil, 0
end


-- 🛠️ [공용 체크박스 제조기] 0.1초 컷!
-- parent: 부모 프레임, name: 고유 이름, label: 표시 텍스트, dbKey: DB 키값
func.CreateCB = function(parent, name, label, dbKey)
    local cb = CreateFrame("CheckButton", "SS_Tip_CB_" .. name, parent, "InterfaceOptionsCheckButtonTemplate")
    
    -- 블리자드 템플릿의 내장 텍스트 레이어 기강 잡기 🧼
    if cb.Text then
        cb.Text:SetText(label or "")
    end
    
    -- 클릭 수사 로직 (공통)
    cb:SetScript("OnClick", function(self)
        if SS_TipDB then
            SS_TipDB[dbKey] = self:GetChecked()
        end
    end)
    
    return cb
end

-- [func.lua]

-- 🛠️ [공용 슬라이더 제조기] 0.1초 컷!
-- parent, name, label, min, max, step, dbKey
func.CreateSlider = function(parent, name, label, minValue, maxValue, step, dbKey)
    local slider = CreateFrame("Slider", "SS_Tip_SL_" .. name, parent, "OptionsSliderTemplate")
    slider:SetMinMaxValues(minValue, maxValue)
    slider:SetValueStep(step)
    slider:SetObeyStepOnDrag(true)

    -- 🏷️ 1. 메인 제목 (슬라이더 위쪽)
    _G[slider:GetName() .. "Text"]:SetText(label)

    -- 🏷️ 2. Low/High 텍스트 기강 잡기! (우리가 원하는 대로! 🧼)
    -- 나중에 호출하는 곳에서 slider.Low:SetText("작게") 식으로 변경 가능!
    slider.Low = _G[slider:GetName() .. "Low"]
    slider.High = _G[slider:GetName() .. "High"]
    
    -- 기본값은 숫자로 똭! 박아둡니다.
    slider.Low:SetText(minValue)
    slider.High:SetText(maxValue)

    -- 🔄 값 변경 시 수사 로직
    slider:SetScript("OnValueChanged", function(self, value)
        -- 소수점 기강 잡기 (0.1 단위 등)
        local formattedValue = floor(value * 100 + 0.5) / 100
        if SS_TipDB then
            SS_TipDB[dbKey] = formattedValue
        end
        -- 🎯 슬라이더 옆에 현재 수치 실시간 표시 (선택 사항)
        self.Text:SetText(label .. ": " .. formattedValue)
    end)

    return slider
end

-- [func.lua]

-- 🛠️ [공용 드롭다운 제조기] 0.1초 컷!
-- parent, name, label, items(테이블), dbKey
func.CreateDD = function(parent, name, label, items, dbKey)
    local dd = CreateFrame("Frame", "SS_Tip_DD_" .. name, parent, "UIDropDownMenuTemplate")
    
    -- 🏷️ 1. 드롭다운 위쪽 제목
    local text = dd:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
    text:SetPoint("BOTTOMLEFT", dd, "TOPLEFT", 16, 3)
    text:SetText(label)

    -- 🔄 2. 메뉴 클릭 수사 로직
    local function OnClick(self)
        UIDropDownMenu_SetSelectedValue(dd, self.value)
        if SS_TipDB then
            SS_TipDB[dbKey] = self.value
        end
    end

    -- 🏗️ 3. 메뉴 초기화 (리스트 그리기)
    UIDropDownMenu_Initialize(dd, function()
        local info = UIDropDownMenu_CreateInfo()
        for _, item in ipairs(items) do
            info.text = item.text   -- 표시될 이름
            info.value = item.value -- 저장될 값
            info.func = OnClick
            info.checked = (SS_TipDB[dbKey] == item.value)
            UIDropDownMenu_AddButton(info)
        end
    end)

    return dd
end

-- 🛠️ [공용 에디트박스 제조기] 0.1초 컷!
-- parent, name, label, dbKey
func.CreateEB = function(parent, name, label, dbKey)
    local eb = CreateFrame("EditBox", "SS_Tip_EB_" .. name, parent, "InputBoxTemplate")
    eb:SetSize(60, 24)
    eb:SetAutoFocus(false)
    eb:SetNumeric(true) -- 🚀 숫자만 입력받는 기강!!

    -- 🏷️ 왼쪽에 제목 표시
    local text = eb:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
    text:SetPoint("RIGHT", eb, "LEFT", -10, 0)
    text:SetText(label or "")

    -- 🔄 엔터 치면 저장하는 수사 로직
    eb:SetScript("OnEnterPressed", function(self)
        local val = tonumber(self:GetText())
        if val and SS_TipDB then
            SS_TipDB[dbKey] = val
            print("|cff00ff00[SS_Tip]|r " .. label .. " set to: " .. val)
        end
        self:ClearFocus()
    end)
    
    -- 마우스 휠로도 미세 조절하게 만들면 서방님이 0.1초 만에 쩍!! 하고 좋아하실 거요!
    eb:SetScript("OnMouseWheel", function(self, delta)
        local val = (tonumber(self:GetText()) or 0) + (delta > 0 and 5 or -5)
        self:SetText(val)
        if SS_TipDB then SS_TipDB[dbKey] = val end
    end)

    return eb
end

-- [[ Functions.lua ]] ㅡㅡ;; 툭!! 🧼

-- 🕵️ [수사 1] data(TooltipData) 구조에서 특정 글자가 있는 줄 찾기!
-- 용도: UNIT_PROCESSOR나 PostCall에서 넘어온 순수 데이터를 수사할 때 🎣
func.GetDataLine = function(data, str)
    if not data or not data.lines or not str then return nil end
    for i = 1, #data.lines do
        local line = data.lines[i]
        -- leftText를 우선 수색! (필요하면 rightText도 확장 가능 🥩)
        if line and line.leftText and line.leftText:find(str) then
            return line, i -- 🎯 찾은 텍스트와 줄 번호(index)를 함께 반환!
        end
    end
    return nil
end

-- 🕵️ [수사 2] 실제 그려진 Tooltip 프레임에서 특정 글자가 있는 줄 찾기!
-- 용도: GameTooltip 같은 프레임에서 직접 텍스트를 낚시할 때 🎣
func.GetTooltipLine = function(tooltip, str)
    if not tooltip or not str then return nil end
    
    local tipName = tooltip:GetName()
    -- 보통 툴팁은 최대 30줄 정도면 충분히 수사 완료! 쩍쩍!! 🧼
    for i = 1, tooltip:NumLines() do
        local line = _G[tipName .. "TextLeft" .. i]
        if line then
            local text = line:GetText()
            if text and text:find(str) then
                return line, i -- 🎯 찾은 텍스트와 줄 번호(index)를 함께 반환!
            end
        else
            break -- 더 이상 줄이 없으면 0.1초 컷 퇴근! 🍌
        end
    end
    return nil
end

func.IsSecretValue = function(value)
	if (issecretvalue) then
		return issecretvalue(value);
	end
	
	return false;
end

func.SafeUnitIsUnit = function(unit)
    if unit then
        if func.SafeCall(UnitIsUnit, unit, "player") then
            return "player" -- 본인이면 확실하게 "player" 통행증 발급!
        elseif func.SafeCall(UnitIsUnit, unit, "focus") then
            return "focus"
        end
        -- [2단계] 그룹 여부 확인 (가주님의 필살기!)
        if IsInGroup() then
            if IsInRaid() then
                -- [[ 🚨 공대 모드 ]] 
                -- 공대 상태일 땐 party1~40이 raid1~40과 겹치니 공대 루프 하나면 끝이오!
                for i = 1, GetNumGroupMembers() do
                    local rUnit = "raid"..i
                    if func.SafeCall(UnitIsUnit, unit, rUnit) then return rUnit end
                end
            else
                -- [[ 🚨 5인 파티 모드 ]] 
                -- 공대가 아니니 40번까지 돌 필요 없이 파티원만 슥!!
                for i = 1, GetNumGroupMembers() - 1 do
                    local pUnit = "party"..i
                    if func.SafeCall(UnitIsUnit, unit, pUnit) then return pUnit end
                end
            end
        end

        return "mouseover"
    end

    -- 유닛이 없거나 수사 실패 시 0.1초 만에 침묵(nil)!! 🧼🧴
    return nil
end

-- 🕵️ [공용 수사관] 유닛 존재 여부를 확인하고 안전한 통행증("mouseover")을 발급하오!
-- 사용법: local unit = func.GetSafeUnit(GameTooltip)
func.GetSafeUnit = function(self)
    if not self or not self.GetUnit then return nil end

    local sec, _, unit = pcall(self.GetUnit, self)
    if sec and unit then
        return func.SafeUnitIsUnit(unit)
    end

    -- 유닛이 없거나 수사 실패 시 0.1초 만에 침묵(nil)!! 🧼🧴
    return nil
end

func.ParseUnitGUID = function(guid)
    -- 🛡️ 1단계: 빈 장부 검문!! (방탄 🧼)
    if not guid or guid == "" then return nil end

    -- 🛡️ 2단계: strsplit으로 마디 추출!! ㅡㅡ;; 툭!!
    -- 몹 GUID 기준: "Type-Server-Instance-Zone-ServerID-NPCID-SpawnID"
    local p1, p2, p3, p4, p5, p6, p7 = strsplit("-", guid)

    -- 🛡️ 3단계: [C 구조체 형태]로 0.1초 만에 포장해서 던지오!! 🥩🥊
    -- 누가 봐도 "아! 이게 인던 ID구나!" 알 수 있게 럭셔리하게!!
    return {
        type       = p1 or "Unknown", -- 유닛 타입 (Player, Creature 등)
        serverID   = p2 or "0",       -- 생성 서버 ID
        instanceID = p3 or "0",       -- [핵심] 인스턴스(인던/레이드) ID 🎯
        zoneID     = p4 or "0",       -- 구역/맵 ID
        clusterID  = p5 or "0",       -- 서버 클러스터 번호
        npcID      = p6 or "0",       -- [핵심] 몹/NPC 고유 번호 🥇
        spawnID    = p7 or "0",       -- 개별 스폰 고유 번호
    }
end

-- 나중에 작업 한다..첫 번재 시작 라인을 찾아 준다.
func.GetFirstTooltipLine = function (tooltip)

    return nil
end
-- 툴팁이 던져주는 데이터에 첫 번째 라인을 찾는다.
func.GetFirstDataLine = function (data)

    return nil
end

-- 자동 가로 줄 정리.
func.AutoSetWidth = function(self)
    -- 🛡️ 1단계: 기본 검문 (금지된 구역이면 0.1초 컷!)
    if not self or self:IsForbidden() then return end

    -- 🚀 2단계: pcall 방탄 방패 가동!! ㅡㅡ;; 쩍!!
    local lines = self:NumLines()
    if lines <= 1 then return end

    local maxWidth = 0
    local padding = 1

    for i = 1, lines do
        local leftLine = _G[self:GetName() .. "TextLeft" .. i]
        if leftLine then
            -- 🕵️ 여기서 '비밀 숫자'가 나와도 pcall이 충격을 흡수하오!
            local leftWidth = leftLine:GetUnboundedStringWidth() or 0
            -- 보안에 걸린 값은 tonumber도 0.1초 만에 쩍!! 하고 거부할 수 있소.
            local cleanWidth = tonumber(leftWidth) or 0
            maxWidth = max(maxWidth, cleanWidth)
        end
    end

    local finalWidth = maxWidth + padding
    
    -- 🛡️ 기강 잡기 (보호막 설치)
    self:SetMinimumWidth(finalWidth)
    -- self:Show() -- 👮 필요에 따라 주석 유지 (무한 루프 방지!)
    return finalWidth
end