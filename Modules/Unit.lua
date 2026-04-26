--[[ Unit.lua ]]--
local addonName, addonTable = ...
addonTable.func = addonTable.func or {}
addonTable.L = addonTable.L or {}
local L = addonTable.L
local func = addonTable.func
local SS_Tip = addonTable.SS_Tip
if not SS_Tip then return end

-- 🚀 [CPU 가속용 로컬 캐싱]
local _G = _G
local UnitFullName = UnitFullName
local UnitClass = UnitClass
local UnitLevel = UnitLevel
local GetGuildInfo = GetGuildInfo
local UnitPVPName = UnitPVPName
local GetQuestDifficultyColor = GetQuestDifficultyColor
local pcall = pcall
local type = type
local pairs = pairs
local select = select
local GameTooltip = GameTooltip
local RAID = _G.RAID
local PARTY = _G.PARTY
local MALE = _G.MALE
local FEMALE =_G.FEMALE
local BOSS = _G.BOSS
local RARE = _G.RARE
local ELITE = _G.ELITE
local PLAYER = _G.PLAYER
local LEVEL = _G.LEVEL
local UNKNOWN = _G.UNKNOWN
local STAT_AVERAGE_ITEM_LEVEL = _G.STAT_AVERAGE_ITEM_LEVEL
local CLASS_ICON_TCOORDS = CLASS_ICON_TCOORDS
local FACTION_BAR_COLORS = FACTION_BAR_COLORS
local UNIT_LEVEL_TEMPLATE = _G.UNIT_LEVEL_TEMPLATE

-- 🎯 [DB 초기화]
SS_TipDB = SS_TipDB or {}
if SS_TipDB.isUnitServer == nil then SS_TipDB.isUnitServer = true end
if SS_TipDB.isGuildServer == nil then SS_TipDB.isGuildServer = true end
if SS_TipDB.isGuildRank == nil then SS_TipDB.isGuildRank = true end
if SS_TipDB.isPlayerTitle == nil then SS_TipDB.isPlayerTitle = true end
if SS_TipDB.isItemLevel == nil then SS_TipDB.isItemLevel = true end
if SS_TipDB.isClassIcon == nil then SS_TipDB.isClassIcon = true end
if SS_TipDB.isUnitColorBorder == nil then SS_TipDB.isUnitColorBorder = true end
if SS_TipDB.iconSize == nil then SS_TipDB.iconSize = 24 end

func.InsertReset(function()
    SS_TipDB = SS_TipDB or {}
    SS_TipDB.isUnitServer = true
    SS_TipDB.isGuildServer = true
    SS_TipDB.isGuildRank = true
    SS_TipDB.isPlayerTitle = true
    SS_TipDB.isItemLevel = true
    SS_TipDB.isClassIcon = true
    SS_TipDB.isUnitColorBorder = true
    SS_TipDB.iconSize = 24
end)

func.InsertInit(function()
    --local SS_TempTip = CreateFrame("GameTooltip", nil, nil, "GameTooltipTemplate")

    local LINE_POOL = {} -- 🕵️ 테이블 재활용을 위한 폐지함! 🧼
    local UnitDataCache = {}
    local function ResetDataLines(data)
        data.type = nil
        for i = 1, #data.lines do
            local obj = data.lines[i]
            if type(obj) == "table" then
                wipe(obj) -- 내용 소각 🧼
                table.insert(LINE_POOL, obj) -- 폐지함 수거 (재사용!) 🥩
            end
            data.lines[i] = nil
        end
        wipe(data.lines)
    end

    -- 🕵️ 폐지함에서 종이를 꺼내거나 새로 만드는 함수
    local function GetDataLine(l, r)
        local obj = table.remove(LINE_POOL) or { L = "", R = "" }
        obj.L = l or ""
        obj.R = r or ""
        return obj
    end

    local function ScanDataAllLine(tooltip, dest)
        ResetDataLines(dest)
        for i = 1, tooltip:NumLines() do
            local leftLine = _G[tooltip:GetName() .. "TextLeft" .. i]
            local rightLine = _G[tooltip:GetName() .. "TextRight" .. i]
            if leftLine and leftLine:GetText() then
                table.insert(dest.lines, GetDataLine(leftLine:GetText(), rightLine and rightLine:GetText()))
            end
        end
    end

    local function ApplyUnitBorderColor(self, r, g, b, a)
        if not self or self:IsForbidden() then return end
        local red, green, blue, alpha = r or 0.6, g or 0.6, b or 0.6, a or 1
        if not (SS_TipDB and SS_TipDB.isUnitColorBorder) then 
            red, green, blue, alpha = 0.6, 0.6, 0.6, 1
        end

        if self.SetBackdropBorderColor then
            func.SafeCall(self.SetBackdropBorderColor, self, red, green, blue, alpha)
        elseif self.NineSlice and self.NineSlice.SetBorderColor then
            func.SafeCall(self.NineSlice.SetBorderColor, self.NineSlice, red, green, blue, alpha)
        end
    end

    -- 🕵️ [아이템 레벨 전용 장부] 딱 10명만 모시는 비밀 객잔이오! ㅡㅡ;; 툭!!
    local ILVL_CACHE_POOL = {} 
    local ILVL_CACHE_KEYS = {}  -- 순서를 기억하기 위한 포교 명부
    local MAX_CACHE = 10        -- 10명 이상은 보안관이 의심하니 딱 여기까지만!

    -- 🧼 [장부 기록 및 갱생 함수]
    local function RecordIlvl(guid, ilvl)
        if not guid or not ilvl or func.IsSecretValue(guid) then return end

        -- 1. 이미 명부에 있는 놈인지 수사!
        if ILVL_CACHE_POOL[guid] then
            ILVL_CACHE_POOL[guid] = ilvl
            -- 순서 최신화를 위해 명부에서 뺐다가 다시 뒤에 넣소! 🥩
            for i, v in ipairs(ILVL_CACHE_KEYS) do
                if v == guid then table.remove(ILVL_CACHE_KEYS, i); break end
            end
        else
            -- 2. 새 놈인데 장부가 꽉 찼다면? 제일 오래된 놈 소각!! 🧼
            if #ILVL_CACHE_KEYS >= MAX_CACHE then
                local oldest = table.remove(ILVL_CACHE_KEYS, 1)
                ILVL_CACHE_POOL[oldest] = nil
            end
            ILVL_CACHE_POOL[guid] = ilvl
        end
        table.insert(ILVL_CACHE_KEYS, guid)
    end

    -- 🕵️ [장부 조회 함수] 0.1초 만에 뒤져보시오!
    local function GetIlvlFromCache(guid)
        if not guid or func.IsSecretValue(guid) then return nil end
        return ILVL_CACHE_POOL[guid]
    end

    -- 🧼 [장부 일괄 소각 부서] ㅡㅡ;; 툭!!
    local function ClearIlvlCache()
        -- 1. 명부(KEYS)를 돌며 장부(POOL)의 내용물을 하나씩 압수!!
        for i = 1, #ILVL_CACHE_KEYS do
            local guid = ILVL_CACHE_KEYS[i]
            ILVL_CACHE_POOL[guid] = nil
        end
        
        -- 2. 장부와 명부를 통째로 삶아서 소각!! 🧼
        wipe(ILVL_CACHE_POOL)
        wipe(ILVL_CACHE_KEYS)
        
        -- print("|cff00ffff[SS_Tip]|r 10인 비밀 장부 소각 완료! 메모리가 청정하오!! 쩍!!")
    end

    -- 애드온 로드 시 딱 한 번만 실행해서 CPU 부담을 0으로 만듭니다.
    local PET_CACHED_PATTERNS = {}
    local petTitles = { 
        "UNITNAME_TITLE_PET", "UNITNAME_TITLE_GUARDIAN", "UNITNAME_TITLE_MINION", 
        "UNITNAME_TITLE_CHARM", "UNITNAME_TITLE_CREATION", "UNITNAME_TITLE_COMPANION", 
        "UNITNAME_TITLE_WAR_BANNER", "UNITNAME_TITLE_SQUIRE" 
    }

    for _, varName in ipairs(petTitles) do
        local fmt = _G[varName]
        if fmt then
            -- 패턴: "^(.*)의 소환수$", 키워드: "의 소환수"
            table.insert(PET_CACHED_PATTERNS, {
                pattern = "^" .. fmt:gsub("%%s", "(.*)") .. "$",
                keyword = fmt:gsub("%%s", ""):trim()
            })
        end
    end
    -- 정리 끝나건 지우기
    wipe(petTitles)
    petTitles = nil

    local function CheckUnitIsPet(text)
        if not text or text == "" then return false, nil, nil end
        
        for _, entry in ipairs(PET_CACHED_PATTERNS) do
            -- 미리 구워진 패턴으로 주인 이름을 쩍!! 하고 낚아챕니다.
            local owner = text:match(entry.pattern)
            if owner then
                return true, entry.keyword, owner
            end
        end
        return false, nil, nil
    end

    -- unit 는 알에서 검사 다함으로 무조건 있다.. text는 내부 적으로 검사로 그대로 넘김
    local function IsUnitPet(unit, text)
        -- 1. 남의 펫인가? (공식 API)
        if UnitIsOtherPlayersPet(unit) then return true end
    
        -- 2. 내 펫인가? (내 대상 유닛Id와 'pet' 유닛Id를 비교)
        if UnitIsUnit(unit, "pet") then return true end
    
        -- 3. 유닛 토큰에 'pet'이 들어있는가? (partypet1, raidpet1 등)
        if unit:find("pet") then return true end
    
        -- 4. 흑마 임프/수호자 등 (플레이어가 조종하지만 플레이어는 아닌 유닛)
        if UnitPlayerControlled(unit) and not UnitIsPlayer(unit) then
            return true
        end

        if CheckUnitIsPet(text) then
            return true
        end
    
        return false
    end

    -- 🕵️ [ProcessPlayerName] format 기강!! 🧼
    local function ProcessPlayerName(tooltipData, unit, index)
        local name, realm = UnitFullName(unit)
        local _, classFile = UnitClass(unit)
        local color = classFile and (CUSTOM_CLASS_COLORS or RAID_CLASS_COLORS)[classFile]
        if color then ApplyUnitBorderColor(GameTooltip, color.r, color.g, color.b, 1) end
        
        local classHex = color and string.format("|cff%02x%02x%02x", color.r*255, color.g*255, color.b*255) or "|cffffffff"
        local displayName = name
        if SS_TipDB.isPlayerTitle then
            local pvpName = UnitPVPName(unit)
            if pvpName and pvpName ~= "" then
                displayName = string.format("|cffcccccc%s|r", pvpName:gsub(name, string.format("%s%s|r", classHex, name)))
            else 
                displayName = string.format("%s%s|r", classHex, name) 
            end
        else 
            displayName = string.format("%s%s|r", classHex, name) 
        end
        
        local realmStr = (SS_TipDB.isUnitServer and realm and realm ~= "") and string.format(" |cffffffff-|r |cffaaaaaa%s|r", realm) or ""
        local iconStr = ""
        if SS_TipDB.isClassIcon and classFile then
            local size = SS_TipDB.iconSize or 24
            local coords = CLASS_ICON_TCOORDS[classFile]
            if coords then
                local l, r, t, b = unpack(coords)
                iconStr = string.format("|TInterface\\TargetingFrame\\UI-Classes-Circles:%d:%d:0:0:256:256:%d:%d:%d:%d|t ", size, size, l*256, r*256, t*256, b*256)
            end
        end
        
        if tooltipData.lines[index] then 
            tooltipData.lines[index].L = string.format("%s%s%s", iconStr, displayName, realmStr) 
        end
        return index + 1
    end
    
    local function ProcessPetName(tooltipData, unit, index)
        local reaction = UnitReaction(unit, "player")
        local color = FACTION_BAR_COLORS[reaction or 4]
        ApplyUnitBorderColor(GameTooltip, color.r, color.g, color.b, 1)
        if tooltipData.lines[index] then
            tooltipData.lines[index].L = string.format("|cff%02x%02x%02x%s|r", color.r*255, color.g*255, color.b*255, UnitName(unit) or "")
        end
        return index + 1
    end

    local function ProcessPetOwner(tooltipData, unit, index)
        local line = tooltipData.lines[index]
        if not (line and line.L) then return index end

        local isPet, keyword, ownerName = CheckUnitIsPet(line.L)
        
        if isPet and ownerName then
            local name, realm = strsplit("-", ownerName)
            
            if not realm or realm == "" then
                realm = GetRealmName()
            end
            
            -- 1. [기강 잡기] 직업 색상 대신 '주인 전용 예쁜 색' 적용
            -- 가주님의 무지개 철학에 맞춘 황금색(|cffffd100) 또는 연보라색(|cffda70d6) 추천!
            local ownerColorHex = "|cffffd100" -- 품격 있는 황금색으로 기강을 잡습니다.

            -- 2. 이름표 조립 (서버 설정 반영)
            local namePart
            if SS_TipDB.isUnitServer and realm and realm ~= "" then
                -- 이름(황금색) + 서버(회색)
                namePart = string.format("%s%s|r|cffaaaaaa-%s|r", ownerColorHex, name, realm)
            else
                -- 이름(황금색)만
                namePart = string.format("%s%s|r", ownerColorHex, name)
            end

            -- 3. 최종 밀착 합체
            line.L = string.format("%s%s", namePart, keyword)
            
            return index + 1
        end
        return index
    end

    local function ProcessGroupInfo(tooltipData, unit, index)
        -- 🛡️ 0단계: [입구 컷] 내가 팀이 없으면 뒤에 놈들은 다 퇴근!! 쩍!!
        if not IsInGroup() then return index end

        -- 🛡️ 1단계: [신분 확인] 너 우리 팀원 맞냐? (나 포함!)
        -- UnitInParty/UnitInRaid는 나 자신("player")에게도 참(true)을 주니 완벽하오!
        if not (UnitInParty(unit) or UnitInRaid(unit)) then 
            return index 
        end

        local groupStr = ""
        -- 🛡️ 2단계: [공격대 수사] 40명 명단에서 이름으로 정밀 대조!! 🥩🥊
        if IsInRaid() then
            local targetName = UnitName(unit) -- 내 이름이든 남의 이름이든 안전하게 추출!
            
            for i = 1, GetNumGroupMembers() do
                local name, _, subgroup = GetRaidRosterInfo(i)
                -- 👮 지문 대조는 영원히 소각!! 오직 이름으로만 0.1초 만에 쩍!!
                if name and name == targetName then
                    groupStr = string.format("|cffff7d0a%s %s %s|r", RAID, PARTY, subgroup)
                    break
                end
            end
        -- 🛡️ 3단계: [5인 파티 수사]
        else
            groupStr = string.format("|cff00ccff%s|r", PARTY)
        end
        
        -- 🧹 [최종 장부 기록]
        if groupStr ~= "" then 
            table.insert(tooltipData.lines, index, GetDataLine(groupStr, ""))
            return index + 1 
        end
        return index
    end


    local function ProcessLevelInfo(tooltipData, unit, index)
        -- 1. 데이터 수집
        local level = UnitLevel(unit)
        local race = UnitRace(unit) or ""
        local sex = UnitSex(unit)
        local isPlayer = UnitIsPlayer(unit)
        
        -- 2. 레벨 숫자 색상 (난이도색)
        local levelColor = GetQuestDifficultyColor(level > 0 and level or UnitLevel("player"))
        local lHex = string.format("|cff%02x%02x%02x", levelColor.r*255, levelColor.g*255, levelColor.b*255)
        local levelDisplay = (level > 0) and level or "??"
        local coloredLevel = lHex .. levelDisplay .. "|r"
        
        -- 3. [기강 수정] 템플릿 전체를 어두운 회색으로 덮고, 숫자만 다시 난이도색으로!
        -- 템플릿 앞뒤에 회색(|cff888888)을 입혀서 "레벨" 글자의 명도를 낮춥니다.
        local grayTemplate = "|cff888888" .. UNIT_LEVEL_TEMPLATE .. "|r"
        local levelStr = grayTemplate:gsub("%%d", coloredLevel):gsub("%%s", coloredLevel)
        
        -- 4. 종족(하늘색) 및 성별(살구/분홍)
        local raceStr = string.format("|cff00ccff%s|r", race)
        local sexStr = (sex == 2) and string.format("|cffffc1a1%s|r", MALE) or (sex == 3) and string.format("|cffffa1d1%s|r", FEMALE) or ""
        
        -- 5. 플레이어 괄호 기강
        local playerStr = isPlayer and string.format(" (|cffadff2f%s|r)", PLAYER) or ""
        
        -- 6. 최종 합체
        if tooltipData.lines[index] then
            tooltipData.lines[index].L = (levelStr .. " " .. raceStr .. " " .. sexStr .. playerStr):trim()
        end
        
        return index + 1
    end


    local function ProcessGuildName(tooltipData, unit, index)
        local gName, gRank, _, gRealm = GetGuildInfo(unit)
        if not gName then return index end
        local rStr = (SS_TipDB.isGuildServer and gRealm and gRealm ~= "") and string.format("|cffaaaaaa-%s|r", gRealm) or ""
        local rankStr = (SS_TipDB.isGuildRank and gRank) and string.format(" |cff00ffff(%s)|r", gRank) or ""
        if tooltipData.lines[index] then
            tooltipData.lines[index].L = string.format("|cff00ff00<%s%s>|r%s", gName, rStr, rankStr)
            tooltipData.lines[index].R = ""
        end
        return index + 1
    end

    local function ProcessFactionLine(tooltipData, unit, index)
        local factionGroup, factionName = UnitFactionGroup(unit)
        if not factionGroup then return index end
        -- 얼라이언스: 더 선명하고 쨍한 파란색으로 기강 재확립!
        local factionColor = (factionGroup == "Alliance") and "|cff00aaff" or (factionGroup == "Horde") and "|cffff3333" or "|cffffd200"
        if tooltipData.lines[index] then
            tooltipData.lines[index].L = string.format("%s%s|r", factionColor, factionName or factionGroup)
        end
        return index + 1
    end
    
    local function ProcessSpecLine(tooltipData, unit, index)
        local line = tooltipData.lines[index]
        if not (line and line.L) then return index end
        local className, classFile = UnitClass(unit)
        if not classFile then return index end
        local color = (CUSTOM_CLASS_COLORS or RAID_CLASS_COLORS)[classFile]
        local classHex = color and string.format("|cff%02x%02x%02x", color.r*255, color.g*255, color.b*255) or "|cffffffff"
        line.L = string.format("|cffffffff%s|r %s%s|r", line.L:gsub(className or "", ""):trim(), classHex, className or "")
        return index + 1
    end

    local function ProcessOtherLevelInfo(tooltipData, unit, index)
        local line = tooltipData.lines[index]
        if not line then return index end
        
        local level = UnitLevel(unit) or -1
        local classification = UnitClassification(unit)
        local classStr = ""
        
        -- 1. [기강] 정예/보스 판정 및 색상 (기존 로직 유지)
        if classification == "worldboss" or level == -1 then 
            classStr = string.format("|cffff0000%s|r", _G.BOSS)
        elseif classification == "rareelite" then 
            classStr = string.format("|cffff00ff%s|r |cffffd100%s|r", _G.RARE, _G.ELITE)
        elseif classification == "elite" then 
            classStr = string.format("|cffffd100%s|r", _G.ELITE)
        elseif classification == "rare" then 
            classStr = string.format("|cffff00ff%s|r", _G.RARE) 
        end
        
        -- 2. 레벨 숫자 색상 추출
        local levelColor = GetQuestDifficultyColor(level > 0 and level or UnitLevel("player"))
        local lHex = string.format("|cff%02x%02x%02x", levelColor.r*255, levelColor.g*255, levelColor.b*255)
        local levelDisplay = (level > 0) and level or "??"
        local coloredLevel = lHex .. levelDisplay .. "|r"
        
        -- 3. [핵심] 회색 템플릿 기강 잡기
        -- "레벨 %d" -> "|cff888888레벨 |r|cffxxxxxx80|r" 형태로 변환
        local grayTemplate = "|cff888888" .. _G.UNIT_LEVEL_TEMPLATE .. "|r"
        local levelStr = grayTemplate:gsub("%%d", coloredLevel):gsub("%%s", coloredLevel)
        
        -- 4. 최종 합체 (정예 표시가 있으면 뒤에 살짝 붙여줌)
        if classStr ~= "" then
            line.L = string.format("%s (%s)", levelStr, classStr)
        else
            line.L = levelStr
        end
        
        return index + 1
    end

    local function ProcessCreatureName(tooltipData, unit, index)
        local reaction = UnitReaction(unit, "player") or 4
        local color = FACTION_BAR_COLORS[reaction] or { r = 1, g = 1, b = 1 }
        ApplyUnitBorderColor(GameTooltip, color.r, color.g, color.b, 1)
        if tooltipData.lines[index] then
            tooltipData.lines[index].L = string.format("|cff%02x%02x%02x%s|r", color.r*255, color.g*255, color.b*255, tooltipData.lines[index].L or "")
        end
        return index + 1
    end

    --local lastIlvl = nil        -- 아템 평균 랩을 담을 주머니
    local lastIlvl = { guid = nil, Ilvl = nil }

    local inspectTimer = nil    -- 🕵️ 타이머를 포박할 수갑(변수) 준비!!

    -- 이 함수가 있어야 2초 뒤에 툴팁을 0.1초 만에 쩍!! 하고 바꿉니다!!
    local function UpdateIlvlText(ilvl)
        -- 혹 뒤 늦게 보안 이다..
        -- 그냥 도망 간단.
        if not func or not func.SafeCall then return end

        local leftLine = func.SafeCall(func.GetTooltipLine, GameTooltip, STAT_AVERAGE_ITEM_LEVEL)
        if not leftLine then return end
        if ilvl and ilvl ~= "" then
            leftLine:SetText(string.format("%s : |cff00ff00%d|r", STAT_AVERAGE_ITEM_LEVEL, math.floor(ilvl)))
        else
            leftLine:SetText(string.format("%s : |cff808080%s|r", STAT_AVERAGE_ITEM_LEVEL, UNKNOWN))
        end
    end

    local function CanIInspectThisUnit(unit)
        -- 추가 거리 확인 (선택 사항이지만 안전함)
        if not CheckInteractDistance(unit, 4) then
            return false
        end

        return true
    end

    func.InsertEvent("INSPECT_READY", function(self, event, guid)
        do
            if event == "INSPECT_READY" then
                if not SS_TipDB or not SS_TipDB.isItemLevel or func.IsSecretValue(guid) or guid ~= lastIlvl.guid then return end
                local equipped = C_PaperDollInfo.GetInspectItemLevel("mouseover")
                if equipped and equipped > 0 then
                    lastIlvl.Ilvl = math.floor(equipped)
                    RecordIlvl(lastIlvl.guid, lastIlvl.Ilvl)
                    -- 타임머가 구동 중 이면 종료
                    if inspectTimer then inspectTimer:Cancel() end
                    -- 게임 툴팁이 보인다면 찍기.
                    if GameTooltip:IsVisible() then
                        UpdateIlvlText(lastIlvl.Ilvl)
                    end
                end
            end
        end
    end)

    local function ProcessPlayerItemLevel(tooltipData, unit, index)
        do
            if not SS_TipDB.isItemLevel then return index end

            local label = STAT_AVERAGE_ITEM_LEVEL
            local Ilvl = nil
            if unit == "player" or unit:find("party") or unit:find("raid") then
                Ilvl = math.floor(select(2,GetAverageItemLevel()))
                table.insert(tooltipData.lines, index, GetDataLine(string.format("%s : |cff00ff00%d|r", label, Ilvl), ""))
                return index + 2
            end
            Ilvl = GetIlvlFromCache(tooltipData.guid)
            if Ilvl then
                table.insert(tooltipData.lines, index, GetDataLine(string.format("%s : |cff00ff00%s|r", label, Ilvl), ""))
                return index + 2
            else
                if not CanIInspectThisUnit(unit) then return end
                local guid = UnitGUID(unit)
                if func.IsSecretValue(guid) then return end
                lastIlvl.guid = guid
                lastIlvl.Ilvl = nil
                if CanInspect(unit) then 

                    table.insert(tooltipData.lines, index, GetDataLine(string.format("%s : |cff00ff00...|r", label), ""))
                    --lastIlvl = nil
                    -- 💣 [타임아웃] 2초 뒤에도 소식 없으면 UNKNOWN 꽂아버리기! ㅡㅡ;; 툭!!
                    if inspectTimer then inspectTimer:Cancel() end

                    inspectTimer = C_Timer.After(1, function()
                        inspectTimer = nil      -- 타이머가 실행 되었다면 nil
                        if not GameTooltip:IsVisible() then
                            return
                        end
                        -- 혹시 값이 왔는대 내가 못 찍었을 경우도 대비 한다.
                        -- 여기까지 왔다면 기본 처리는 했는것이므로 바로 처리 한다.
                        UpdateIlvlText(lastIlvl.Ilvl)
                    end)
                    NotifyInspect(unit)
                end
            end
            return index + 2
        end
    end

    local UNIT_PROCESSOR = {
        ["Player"] = function(tooltipData, unit)
            local idx = 1

            idx = ProcessPlayerName(tooltipData, unit, idx)
            idx = ProcessGuildName(tooltipData, unit, idx)
            idx = ProcessLevelInfo(tooltipData, unit, idx)
            idx = ProcessSpecLine(tooltipData, unit, idx)
            idx = ProcessFactionLine(tooltipData, unit, idx)
            idx = ProcessPlayerItemLevel(tooltipData, unit, idx)
            idx = ProcessGroupInfo(tooltipData, unit, idx)
        end,
        ["Pet"] = function(tooltipData, unit)
            local idx = 1
            idx = ProcessPetName(tooltipData, unit, idx)
            idx = ProcessPetOwner(tooltipData, unit, idx)
            idx = ProcessOtherLevelInfo(tooltipData, unit, idx)
        end,
        ["Creature"] = function(tooltipData, unit, info)
            local idx = 1
            idx = ProcessCreatureName(tooltipData, unit, idx)
            for i = 2, #tooltipData.lines do
                if tooltipData.lines[i] and tooltipData.lines[i].L and tooltipData.lines[i].L:find(LEVEL) then
                    idx = ProcessOtherLevelInfo(tooltipData, unit, i)
                    return
                end
            end
        end,
        ["Vehicle"] = function(tooltipData, unit)
            ProcessCreatureName(tooltipData, unit, 1)
        end
    }

    -- data 는 가공 된 데이터다
    local function UpdateTooltipLine(tooltip, data)
        if tooltip and data then
            tooltip:ClearLines()
            for _, line in ipairs(data.lines) do
                if line.R and line.R ~= "" then
                    tooltip:AddDoubleLine(line.L, line.R, 1, 1, 1, 1, 1, 1)
                else
                    --print(line.L)
                    tooltip:AddLine(line.L, 1, 1, 1, true)
                end
            end
            pcall(func.AutoSetWidth, tooltip)
        end
    end
    
    -- 본인, 파티원, 레이드원 만 받는다.
    local function UpdateUnitDataCache(unit)
        -- 유닛에 대한 정보를 가져 온다.
        SS_Tip:SetUnit(unit)
        local source = SS_Tip:GetTooltipData()
        -- 정보가 없거나 보안이면 퇴근
        if not source or func.IsSecretValue(source.guid) then return end
        -- 케싱된 데이터가 있다면....
        UnitDataCache[unit] = UnitDataCache[unit] or { type = nil, lines = {}, }
        local dest = UnitDataCache[unit]
        -- 라인 총 정리..
        ResetDataLines(dest)
        -- 라인을 복사 한다.
        dest.type = "Player"
        if source.lines then
            for i, v in ipairs(source.lines) do
                table.insert(dest.lines, GetDataLine(v.leftText, v.rightText))
            end
        end
        UNIT_PROCESSOR[dest.type](dest, unit)
    end

    local function CommitTooltipUpdate(tooltip, source)
        if not tooltip or not source then return end
        local dest = { type = nil, lines = {}, }
        dest.type = source.type
        if source.lines then
            for _, v in ipairs(source.lines) do
                table.insert(dest.lines, GetDataLine(v.L, v.R))
            end
        end

        local count = tooltip:NumLines()
        if count > #dest.lines then
            for i = #dest.lines + 1, count, 1 do
                local leftLine = _G[tooltip:GetName() .. "TextLeft" .. i]
                local rightLine = _G[tooltip:GetName() .. "TextRight" .. i]
                
                local leftText = leftLine and leftLine:GetText() or "" 
                local rightText = rightLine and rightLine:GetText() or ""

                table.insert(dest.lines, GetDataLine(leftText, rightText))
            end
        end

        UpdateTooltipLine(tooltip, dest)

        ResetDataLines(dest)
        dest = nil
    end

    TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Unit, function(self, data)
        do
            if self:IsForbidden() or not func or not func.GetSafeUnit then return end
            local unit = func.GetSafeUnit(self)
            if not unit or unit == "" or func.IsSecretValue(unit) or func.IsSecretValue(data.guid)  then return end
            -- 혹시나 모를 보안 오염을 막는다.
            local dest = { type = nil,  lines = {} }
            local type = nil
            local info = func.ParseUnitGUID(data.guid)
            type = info.type;
            if type == "Creature" and (#data.lines >= 2 and IsUnitPet(unit, data.lines[2].leftText)) then
                type = "Pet"
            end
            dest.type = type

--            lastIlvl = nil

            -- 여기부터 해보자.
            if UnitDataCache[unit] then
                CommitTooltipUpdate(self, UnitDataCache[unit])
                return
            end

            -- 그리기
            ScanDataAllLine(self, dest)
            UNIT_PROCESSOR[type](dest, unit)
            UpdateTooltipLine(self, dest)
            ResetDataLines(dest)
            dest = nil
        end
    end)

    -- [[ 5대 핵심 감시 체계 ]]
    local events = {
        "PLAYER_ENTERING_WORLD",      -- 1. 창세 (지역이동/접속)
        "UNIT_INVENTORY_CHANGED",     -- 2. 무장 (장비/독)
        "PLAYER_LEVEL_UP",            -- 3. 성장 (레벨업)
        "PLAYER_TALENT_UPDATE",       -- 4. 전향 (특성/전문화 변경) -- [[ 🚨 신규 요원! ]]
        "TRAIT_CONFIG_UPDATED",       -- 5. 정밀 (특성 포인트 재투자) -- [[ 🚨 신규 요원! ]]
        "PLAYER_EQUIPMENT_CHANGED",   -- 6. 장비 교체
    }

    for _, event in ipairs(events) do
        func.InsertEvent(event, function (self, event, ...)
            if event == "UNIT_INVENTORY_CHANGED" then
                local arg1 = ...
                local unit = func.SafeUnitIsUnit(arg1)
                if func.IsSecretValue(unit) or (unit and unit ~= "player") then return end
            elseif event == "PLAYER_ENTERING_WORLD" then
                ClearIlvlCache()
            end
            UpdateUnitDataCache("player")
        end)
    end
end)

func.InsertOptions(L["UNIT_SETTINGS"], 
    function(parent)
        local y = -16
        func.CreateCB(parent, "Unit_ClassIcon",   L["SHOW_ICON"],             "isClassIcon"):SetPoint("TOPLEFT", 16, y); y = y - 32
        func.CreateCB(parent, "Unit_Server",      L["SHOW_UNIT_SERVER"],      "isUnitServer"):SetPoint("TOPLEFT", 16, y); y = y - 32
        func.CreateCB(parent, "Unit_GuildServer", L["SHOW_GUILD_SERVER"],     "isGuildServer"):SetPoint("TOPLEFT", 16, y); y = y - 32
        func.CreateCB(parent, "Unit_GuildRank",   L["SHOW_GUILD_RANK"],       "isGuildRank"):SetPoint("TOPLEFT", 16, y); y = y - 32
        func.CreateCB(parent, "Unit_Title",       L["SHOW_PLAYER_TITLE"],     "isPlayerTitle"):SetPoint("TOPLEFT", 16, y); y = y - 32
        func.CreateCB(parent, "Unit_ItemLevel",   L["SHOW_ITEM_LEVEL"],       "isItemLevel"):SetPoint("TOPLEFT", 16, y); y = y - 32
        func.CreateCB(parent, "Unit_Border",      L["SHOW_CLASS_COLOR_BORDER"],"isUnitColorBorder"):SetPoint("TOPLEFT", 16, y); y = y - 40

        local slider = func.CreateSlider(parent, "SST_Unit_IconSize", L["ICON_SIZE"], 16, 32, 1, "iconSize")
        slider:SetPoint("TOPLEFT", 20, y - 20)
        slider:SetWidth(180)
        slider.Low:SetText("16")
        slider.High:SetText("32")
    end,

    function()
        local keys = {
            ["Unit_Server"]      = SS_TipDB.isUnitServer,
            ["Unit_GuildServer"] = SS_TipDB.isGuildServer,
            ["Unit_GuildRank"]   = SS_TipDB.isGuildRank,
            ["Unit_Title"]       = SS_TipDB.isPlayerTitle,
            ["Unit_ItemLevel"]   = SS_TipDB.isItemLevel,
            ["Unit_ClassIcon"]   = SS_TipDB.isClassIcon,
            ["Unit_Border"]      = SS_TipDB.isUnitColorBorder,
        }
        
        for id, val in pairs(keys) do
            local cb = _G["SS_Tip_CB_" .. id] 
            if cb then cb:SetChecked(val) end
        end

        local slider = _G["SS_Tip_SL_SST_Unit_IconSize"]
        if slider then
            local currentVal = SS_TipDB.iconSize or 24
            slider:SetValue(currentVal)
            local label = _G[slider:GetName() .. "Text"]
            if label then
                label:SetText(string.format("%s (%d)", L["ICON_SIZE"] or "Icon Size", currentVal))
            end
        end
    end
)