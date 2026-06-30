-- =========================================================
-- IAEA / MAGATE CORE
-- Stage 4P FINAL: anti-nuclear crisis, delayed debug and fixed tank spawn timing
-- =========================================================

print("IAEA_Core: Stage 4P FINAL CRISIS loaded")

local IAEA_PREFIX = "IAEA_Core:"
local DEBUG_FORCE_CRISIS_ON_LOAD = false
local DEBUG_FORCE_CRISIS_END_AFTER_TURNS = false
local DEBUG_CRISIS_END_DELAY_TURNS = 10
local DEBUG_FORCE_SANCTIONS_AFTER_CRISIS_END = false
local IAEA_DEBUG_FULL_TEST_MODE = false
local IAEA_DEBUG_FULL_TEST_STEP_TURNS = 1

local TECH_NUCLEAR_FISSION = "TECH_NUCLEAR_FISSION"

local PROJECT_MANHATTAN = "PROJECT_MANHATTAN_PROJECT"
local PROJECT_IVY = "PROJECT_OPERATION_IVY"
local PROJECT_BUILD_NUCLEAR = "PROJECT_BUILD_NUCLEAR_DEVICE"
local PROJECT_BUILD_THERMO = "PROJECT_BUILD_THERMONUCLEAR_DEVICE"

local UNIT_CRISIS_TANK = "UNIT_TANK"

local CRISIS_PRESSURE_RADIUS = 4
local CRISIS_MAX_TANKS_PER_PLAYER = 2
local CRISIS_PRESSURE_COOLDOWN_TURNS = 1
local CRISIS_REDECLARE_COOLDOWN_TURNS = 3

local IAEA_LEVEL_OBSERVATION = 1
local IAEA_LEVEL_PROJECT_WARNING = 2
local IAEA_LEVEL_WEAPON_CRISIS = 3
local IAEA_LEVEL_NUCLEAR_SANCTIONS = 4
local IAEA_LEVEL_THERMONUCLEAR_SANCTIONS = 5
local IAEA_LEVEL_TOTAL_ISOLATION = 6

local IAEA_GOLD_SANCTION_LEVEL4 = 0.10
local IAEA_GOLD_SANCTION_LEVEL5 = 0.15
local IAEA_GOLD_SANCTION_LEVEL6 = 0.50
local IAEA_GOLD_SANCTION_LEVEL6_THERMONUCLEAR_USE = 0.70
local IAEA_SCIENCE_SANCTION_LEVEL6 = 0.25
local IAEA_CULTURE_SANCTION_LEVEL6 = 0.25
local IAEA_DIPLO_FAVOR_PENALTY_LEVEL5 = 5
local IAEA_DIPLO_FAVOR_PENALTY_LEVEL6 = 10

local function IAEA_LastGoldTaxKey(playerID)
    return "IAEA_LAST_GOLD_TAX_" .. tostring(playerID)
end

local function IAEA_LastGoldSanctionPercentKey(playerID)
    return "IAEA_LAST_GOLD_SANCTION_PERCENT_" .. tostring(playerID)
end

local function IAEA_LastInfluenceBonusKey(playerID)
    return "IAEA_LAST_INFLUENCE_BONUS_" .. tostring(playerID)
end

local function IAEA_LastSciencePenaltyKey(playerID)
    return "IAEA_LAST_SCIENCE_PENALTY_" .. tostring(playerID)
end

local function IAEA_LastCulturePenaltyKey(playerID)
    return "IAEA_LAST_CULTURE_PENALTY_" .. tostring(playerID)
end

local function IAEA_LastDiplomaticFavorPenaltyKey(playerID)
    return "IAEA_LAST_DIPLO_FAVOR_PENALTY_" .. tostring(playerID)
end

local function IAEA_LastWMDMaintenanceKey(playerID)
    return "IAEA_LAST_WMD_MAINTENANCE_" .. tostring(playerID)
end

local function IAEA_LastWMDNuclearMaintenanceKey(playerID)
    return "IAEA_LAST_WMD_NUCLEAR_MAINTENANCE_" .. tostring(playerID)
end

local function IAEA_LastWMDThermoMaintenanceKey(playerID)
    return "IAEA_LAST_WMD_THERMO_MAINTENANCE_" .. tostring(playerID)
end

local function IAEA_LastWMDMaintenanceSourceKey(playerID)
    return "IAEA_LAST_WMD_MAINTENANCE_SOURCE_" .. tostring(playerID)
end

local function IAEA_LastGoldNuclearLoadKey(playerID)
    return "IAEA_LAST_GOLD_NUCLEAR_LOAD_" .. tostring(playerID)
end

local IAEA_WMD_NUCLEAR_MAINTENANCE_FALLBACK = 5
local IAEA_WMD_THERMO_MAINTENANCE_FALLBACK = 10

local IMPORTANT_PROJECTS = {
    [PROJECT_MANHATTAN] = true,
    [PROJECT_IVY] = true,
    [PROJECT_BUILD_NUCLEAR] = true,
    [PROJECT_BUILD_THERMO] = true
}

local function IAEA_Log(msg)
    print(IAEA_PREFIX .. " " .. tostring(msg))
end

local function IAEA_SafeCall(fn, ...)
    if fn == nil then
        return false, nil
    end
    local ok, result = pcall(fn, ...)
    if ok then
        return true, result
    end
    return false, nil
end

local function IAEA_Lookup(text)
    if text == nil then
        return "UNKNOWN"
    end
    if Locale ~= nil and Locale.Lookup ~= nil then
        local ok, result = pcall(Locale.Lookup, text)
        if ok and result ~= nil and result ~= "" then
            return result
        end
    end
    return tostring(text)
end

local function IAEA_GetLocalPlayer()
    if Game ~= nil and Game.GetLocalPlayer ~= nil then
        local ok, playerID = IAEA_SafeCall(Game.GetLocalPlayer, Game)
        if ok and playerID ~= nil and playerID >= 0 then
            return playerID
        end
    end
    return 0
end

local function IAEA_GetPlayerName(playerID)
    local config = nil
    if PlayerConfigurations ~= nil then
        config = PlayerConfigurations[playerID]
    end

    if config ~= nil then
        local civName = nil
        local leaderName = nil

        local ok1, civ = IAEA_SafeCall(config.GetCivilizationShortDescription, config)
        if ok1 and civ ~= nil then civName = IAEA_Lookup(civ) end

        local ok2, leader = IAEA_SafeCall(config.GetLeaderName, config)
        if ok2 and leader ~= nil then leaderName = IAEA_Lookup(leader) end

        if civName ~= nil and leaderName ~= nil then return civName .. " / " .. leaderName end
        if civName ~= nil then return civName end
        if leaderName ~= nil then return leaderName end
    end

    return "Player " .. tostring(playerID)
end

local function IAEA_GetAliveMajorPlayers()
    local result = {}

    if PlayerManager ~= nil and PlayerManager.GetAliveMajors ~= nil then
        local ok, majors = IAEA_SafeCall(PlayerManager.GetAliveMajors)
        if ok and majors ~= nil then
            for _, player in ipairs(majors) do
                if player ~= nil and player.GetID ~= nil then
                    local okId, id = IAEA_SafeCall(player.GetID, player)
                    if okId and id ~= nil then table.insert(result, id) end
                end
            end
        end
    end

    if #result > 0 then return result end

    for playerID = 0, 63 do
        if Players[playerID] ~= nil then table.insert(result, playerID) end
    end

    return result
end

local function IAEA_GetGameProperty(key)
    if Game ~= nil and Game.GetProperty ~= nil then
        local ok, value = IAEA_SafeCall(Game.GetProperty, Game, key)
        if ok then return value end
    end
    return nil
end

local function IAEA_SetGameProperty(key, value)
    if Game ~= nil and Game.SetProperty ~= nil then
        IAEA_SafeCall(Game.SetProperty, Game, key, value)
    end
end

local function IAEA_GetPlayerDiplomacy(playerID)
    local player = Players[playerID]
    if player == nil or player.GetDiplomacy == nil then return nil end
    local ok, diplo = IAEA_SafeCall(player.GetDiplomacy, player)
    if ok then return diplo end
    return nil
end

local function IAEA_GetTechIndex(techType)
    if GameInfo == nil or GameInfo.Technologies == nil then return nil end
    local row = GameInfo.Technologies[techType]
    if row == nil then return nil end
    return row.Index
end

local function IAEA_ProjectTypeFromValue(value)
    if value == nil or GameInfo == nil or GameInfo.Projects == nil then return nil end
    local valueString = tostring(value)

    for row in GameInfo.Projects() do
        if row ~= nil then
            if row.ProjectType == valueString then return row.ProjectType end
            if row.Index == value then return row.ProjectType end
            if row.Hash == value then return row.ProjectType end
        end
    end

    return nil
end

local function IAEA_GetPlayerTechs(playerID)
    local player = Players[playerID]
    if player == nil or player.GetTechs == nil then return nil end
    local ok, techs = IAEA_SafeCall(player.GetTechs, player)
    if ok then return techs end
    return nil
end

local function IAEA_IsResearchingFission(playerID)
    local fissionIndex = IAEA_GetTechIndex(TECH_NUCLEAR_FISSION)
    if fissionIndex == nil then return false end

    local techs = IAEA_GetPlayerTechs(playerID)
    if techs == nil then return false end

    if techs.HasTech ~= nil then
        local okHas, hasTech = IAEA_SafeCall(techs.HasTech, techs, fissionIndex)
        if okHas and hasTech == true then return false end
    end

    if techs.GetResearchingTech ~= nil then
        local okResearching, currentTech = IAEA_SafeCall(techs.GetResearchingTech, techs)
        if okResearching and currentTech == fissionIndex then return true end
    end

    return false
end

local function IAEA_GetTurnsToFission(playerID)
    local fissionIndex = IAEA_GetTechIndex(TECH_NUCLEAR_FISSION)
    if fissionIndex == nil then return "unknown" end

    local techs = IAEA_GetPlayerTechs(playerID)
    if techs == nil then return "unknown" end

    if techs.GetTurnsToResearch ~= nil then
        local okTurns, turns = IAEA_SafeCall(techs.GetTurnsToResearch, techs, fissionIndex)
        if okTurns and turns ~= nil and tonumber(turns) ~= nil and tonumber(turns) >= 0 then
            return tostring(turns)
        end
    end

    return "unknown"
end

local function IAEA_SendNotificationToPlayer(receiverID, title, message)
    if NotificationManager ~= nil and NotificationManager.SendNotification ~= nil then
        if NotificationTypes ~= nil and NotificationTypes.USER_DEFINED_1 ~= nil then
            local ok = pcall(NotificationManager.SendNotification, receiverID, NotificationTypes.USER_DEFINED_1, title, message)
            if ok then return true end
        end

        if NotificationTypes ~= nil and NotificationTypes.GENERIC ~= nil then
            local ok2 = pcall(NotificationManager.SendNotification, receiverID, NotificationTypes.GENERIC, title, message)
            if ok2 then return true end
        end

        local ok3 = pcall(NotificationManager.SendNotification, receiverID, "NOTIFICATION_GENERIC", title, message)
        if ok3 then return true end
    end

    return false
end

local function IAEA_BroadcastNotification(title, message)
    local alertTurn = 0
    if Game ~= nil and Game.GetCurrentGameTurn ~= nil then
        local okTurn, turnValue = IAEA_SafeCall(Game.GetCurrentGameTurn, Game)
        if okTurn == true and turnValue ~= nil and tonumber(turnValue) ~= nil then
            alertTurn = tonumber(turnValue)
        end
    elseif Game ~= nil and Game.GetCurrentTurn ~= nil then
        local okTurn2, turnValue2 = IAEA_SafeCall(Game.GetCurrentTurn, Game)
        if okTurn2 == true and turnValue2 ~= nil and tonumber(turnValue2) ~= nil then
            alertTurn = tonumber(turnValue2)
        end
    end

    IAEA_SetGameProperty("IAEA_LAST_ALERT_TITLE", tostring(title))
    IAEA_SetGameProperty("IAEA_LAST_ALERT_MESSAGE", tostring(message))
    IAEA_SetGameProperty("IAEA_LAST_ALERT_TURN", alertTurn)

    local sent = 0
    for _, receiverID in ipairs(IAEA_GetAliveMajorPlayers()) do
        if IAEA_SendNotificationToPlayer(receiverID, title, message) then sent = sent + 1 end
    end

    IAEA_Log("IAEA_ALERT title=" .. tostring(title) .. " message=" .. tostring(message) .. " turn=" .. tostring(alertTurn))
    IAEA_Log("notifications sent = " .. tostring(sent))
end

local function IAEA_IsTruthy(value)
    return value == true or value == 1 or value == "1"
end

local function IAEA_PlayerLevelKey(playerID)
    return "IAEA_PLAYER_NUCLEAR_LEVEL_" .. tostring(playerID)
end

local function IAEA_GetPlayerLevel(playerID)
    return tonumber(IAEA_GetGameProperty(IAEA_PlayerLevelKey(playerID))) or 0
end

local function IAEA_SetPlayerLevel(playerID, level, reason)
    level = tonumber(level) or 0
    if playerID == nil or level <= 0 then
        return false
    end

    local oldLevel = IAEA_GetPlayerLevel(playerID)
    if level > oldLevel then
        IAEA_SetGameProperty(IAEA_PlayerLevelKey(playerID), level)
        IAEA_Log("IAEA_LEVEL_UPDATE player=" .. tostring(playerID) .. " name=" .. IAEA_GetPlayerName(playerID) .. " old=" .. tostring(oldLevel) .. " new=" .. tostring(level) .. " reason=" .. tostring(reason))
        return true
    end

    return false
end

local function IAEA_PlayerHasNuclearIsolation(playerID)
    return IAEA_IsTruthy(IAEA_GetGameProperty("IAEA_NUCLEAR_WEAPON_USED_" .. tostring(playerID)))
end

local function IAEA_PlayerHasThermonuclearUse(playerID)
    return IAEA_IsTruthy(IAEA_GetGameProperty("IAEA_THERMONUCLEAR_WEAPON_USED_" .. tostring(playerID)))
end

local function IAEA_GetLevel6GoldSanctionPercent(playerID)
    if IAEA_PlayerHasThermonuclearUse(playerID) then
        return IAEA_GOLD_SANCTION_LEVEL6_THERMONUCLEAR_USE, "level6_thermonuclear_use_total_isolation"
    end

    return IAEA_GOLD_SANCTION_LEVEL6, "level6_nuclear_use_total_isolation"
end

local function IAEA_MarkNuclearUse(playerID, reason)
    if playerID == nil or Players[playerID] == nil then
        return false
    end

    local currentTurn = 0
    if Game ~= nil and Game.GetCurrentGameTurn ~= nil then
        local okTurn, turnValue = IAEA_SafeCall(Game.GetCurrentGameTurn, Game)
        if okTurn == true and turnValue ~= nil and tonumber(turnValue) ~= nil then
            currentTurn = tonumber(turnValue)
        end
    elseif Game ~= nil and Game.GetCurrentTurn ~= nil then
        local okTurn2, turnValue2 = IAEA_SafeCall(Game.GetCurrentTurn, Game)
        if okTurn2 == true and turnValue2 ~= nil and tonumber(turnValue2) ~= nil then
            currentTurn = tonumber(turnValue2)
        end
    end
    local lastTurnKey = "IAEA_NUCLEAR_USE_LAST_MARK_TURN_" .. tostring(playerID)
    local lastTurn = tonumber(IAEA_GetGameProperty(lastTurnKey))
    local alreadyUsed = IAEA_PlayerHasNuclearIsolation(playerID)

    if alreadyUsed == true and lastTurn ~= nil and lastTurn == currentTurn then
        IAEA_Log("NUCLEAR_USE_DUPLICATE_IGNORED player=" .. tostring(playerID) .. " turn=" .. tostring(currentTurn) .. " reason=" .. tostring(reason))
        return false
    end

    IAEA_SetGameProperty(lastTurnKey, currentTurn)
    IAEA_SetGameProperty("IAEA_NUCLEAR_WEAPON_USED_" .. tostring(playerID), 1)

    local reasonText = string.lower(tostring(reason or ""))
    local useType = "nuclear"
    if string.find(reasonText, "thermo", 1, true) ~= nil or string.find(reasonText, "thermonuclear", 1, true) ~= nil or string.find(reasonText, "wmd_thermonuclear_device", 1, true) ~= nil then
        IAEA_SetGameProperty("IAEA_THERMONUCLEAR_WEAPON_USED_" .. tostring(playerID), 1)
        useType = "thermonuclear"
    end
    IAEA_SetGameProperty("IAEA_LAST_NUCLEAR_USE_TYPE_" .. tostring(playerID), useType)

    local countKey = "IAEA_NUCLEAR_USE_COUNT_" .. tostring(playerID)
    local oldCount = tonumber(IAEA_GetGameProperty(countKey)) or 0
    local newCount = oldCount + 1
    IAEA_SetGameProperty(countKey, newCount)

    IAEA_SetPlayerLevel(playerID, IAEA_LEVEL_TOTAL_ISOLATION, "nuclear_weapon_used:" .. tostring(reason))
    IAEA_Log("NUCLEAR_USE_DETECTED player=" .. tostring(playerID) .. " name=" .. IAEA_GetPlayerName(playerID) .. " turn=" .. tostring(currentTurn) .. " count=" .. tostring(newCount) .. " useType=" .. tostring(useType) .. " reason=" .. tostring(reason))

    if alreadyUsed ~= true then
        IAEA_BroadcastNotification(
            "☢ МАГАТЭ: ядерный удар",
            "Цивилизация " .. IAEA_GetPlayerName(playerID) .. " применила ядерное оружие. Против нее вводится тотальная изоляция: -50% золота при ядерном ударе, -70% золота при термоядерном ударе, -25% науки, -25% культуры и дипломатическое давление."
        )
        IAEA_Log("NUCLEAR_USE_WORLD_ANNOUNCEMENT player=" .. tostring(playerID))
    else
        IAEA_BroadcastNotification(
            "☢ МАГАТЭ: повторный ядерный удар",
            "Цивилизация " .. IAEA_GetPlayerName(playerID) .. " снова применила ядерное оружие. Режим тотальной изоляции продолжается. Санкции по золоту зависят от типа применения: 50% за ядерный удар, 70% за термоядерный."
        )
        IAEA_Log("NUCLEAR_USE_REPEAT_WORLD_ANNOUNCEMENT player=" .. tostring(playerID) .. " count=" .. tostring(newCount))
    end

    return true
end

local function IAEA_GetCities(playerID)
    local player = Players[playerID]
    if player == nil or player.GetCities == nil then return nil end
    local ok, cities = IAEA_SafeCall(player.GetCities, player)
    if ok then return cities end
    return nil
end

local function IAEA_GetCityName(city)
    if city ~= nil and city.GetName ~= nil then
        local ok, name = IAEA_SafeCall(city.GetName, city)
        if ok and name ~= nil then return IAEA_Lookup(name) end
    end
    return "unknown city"
end

local function IAEA_GetCityID(city)
    if city ~= nil and city.GetID ~= nil then
        local ok, id = IAEA_SafeCall(city.GetID, city)
        if ok and id ~= nil then return id end
    end
    return -1
end

local function IAEA_GetFirstCity(playerID)
    local cities = IAEA_GetCities(playerID)
    if cities ~= nil and cities.Members ~= nil then
        for _, city in cities:Members() do
            return city
        end
    end
    return nil
end

local function IAEA_PlayerHasCity(playerID)
    return IAEA_GetFirstCity(playerID) ~= nil
end

local function IAEA_GetCityXY(city)
    if city == nil then return nil, nil end

    local x = nil
    local y = nil

    if city.GetX ~= nil then
        local okX, valueX = IAEA_SafeCall(city.GetX, city)
        if okX then x = valueX end
    end

    if city.GetY ~= nil then
        local okY, valueY = IAEA_SafeCall(city.GetY, city)
        if okY then y = valueY end
    end

    return x, y
end

local function IAEA_GetCurrentProjectTypeFromCity(city)
    if city == nil or city.GetBuildQueue == nil then return nil end

    local okQueue, queue = IAEA_SafeCall(city.GetBuildQueue, city)
    if not okQueue or queue == nil then return nil end

    if queue.CurrentlyBuilding ~= nil then
        local okCurrent, value = IAEA_SafeCall(queue.CurrentlyBuilding, queue)
        if okCurrent and value ~= nil then return IAEA_ProjectTypeFromValue(value) end
    end

    if queue.GetCurrentProductionTypeHash ~= nil then
        local okHash, value = IAEA_SafeCall(queue.GetCurrentProductionTypeHash, queue)
        if okHash and value ~= nil then return IAEA_ProjectTypeFromValue(value) end
    end

    if queue.GetCurrentProductionType ~= nil then
        local okType, value = IAEA_SafeCall(queue.GetCurrentProductionType, queue)
        if okType and value ~= nil then return IAEA_ProjectTypeFromValue(value) end
    end

    return nil
end

local function IAEA_GetProjectDisplayName(projectType)
    if projectType == PROJECT_MANHATTAN then return "Manhattan Project" end
    if projectType == PROJECT_IVY then return "Operation Ivy" end
    if projectType == PROJECT_BUILD_NUCLEAR then return "Nuclear Device" end
    if projectType == PROJECT_BUILD_THERMO then return "Thermonuclear Device" end
    return tostring(projectType)
end

local function IAEA_AnnounceFissionSurveillance(playerID)
    local playerName = IAEA_GetPlayerName(playerID)
    local turns = IAEA_GetTurnsToFission(playerID)

    IAEA_Log("FISSION_SURVEILLANCE target=" .. tostring(playerID) .. " name=" .. playerName .. " turns_left=" .. tostring(turns))
    IAEA_SetPlayerLevel(playerID, IAEA_LEVEL_OBSERVATION, "researching_fission")

    IAEA_BroadcastNotification(
        "☢ МАГАТЭ: расщепление атома",
        "Цивилизация " .. playerName .. " начала изучение технологии «Расщепление атома». МАГАТЭ выходит на мировую арену."
    )

    local targetSent = IAEA_SendNotificationToPlayer(
        playerID,
        "☢ МАГАТЭ: предупреждение",
        "Предупреждение: при попытке создать ядерное устройство начнется мировой кризис. Не шутите с МАГАТЭ."
    )

    IAEA_Log("FISSION_TARGET_WARNING player=" .. tostring(playerID) .. " sent=" .. tostring(targetSent))
end

local function IAEA_CheckFissionResearch()
    local fissionIndex = IAEA_GetTechIndex(TECH_NUCLEAR_FISSION)
    if fissionIndex == nil then
        IAEA_Log("TECH_NUCLEAR_FISSION not found")
        return
    end

    for _, playerID in ipairs(IAEA_GetAliveMajorPlayers()) do
        if IAEA_IsResearchingFission(playerID) then
            local key = "IAEA_FISSION_SURVEILLANCE_STARTED_" .. tostring(playerID)
            local already = IAEA_GetGameProperty(key)

            if already ~= true and already ~= 1 and already ~= "1" then
                IAEA_SetGameProperty(key, 1)
                IAEA_AnnounceFissionSurveillance(playerID)
            else
                local turns = IAEA_GetTurnsToFission(playerID)
                IAEA_Log("FISSION_SURVEILLANCE_UPDATE target=" .. tostring(playerID) .. " turns_left=" .. tostring(turns))
            end
        end
    end
end

local function IAEA_IsAtWar(playerA, playerB)
    local diplo = IAEA_GetPlayerDiplomacy(playerA)
    if diplo ~= nil and diplo.IsAtWarWith ~= nil then
        local ok, result = IAEA_SafeCall(diplo.IsAtWarWith, diplo, playerB)
        if ok and result ~= nil then return result == true end
    end
    return false
end

local function IAEA_MakePeace(playerA, playerB)
    if playerA == playerB then return false end

    local diplo = IAEA_GetPlayerDiplomacy(playerA)
    if diplo == nil then
        IAEA_Log("CRISIS_PEACE_FAILED no_diplomacy a=" .. tostring(playerA) .. " b=" .. tostring(playerB))
        return false
    end

    if diplo.MakePeaceWith ~= nil then
        local ok = pcall(diplo.MakePeaceWith, diplo, playerB)
        if ok then
            IAEA_Log("CRISIS_PEACE a=" .. tostring(playerA) .. " b=" .. tostring(playerB))
            return true
        end
    end

    if diplo.MakePeace ~= nil then
        local ok2 = pcall(diplo.MakePeace, diplo, playerB)
        if ok2 then
            IAEA_Log("CRISIS_PEACE a=" .. tostring(playerA) .. " b=" .. tostring(playerB))
            return true
        end
    end

    IAEA_Log("CRISIS_PEACE_FAILED a=" .. tostring(playerA) .. " b=" .. tostring(playerB))
    return false
end

local function IAEA_StopAllExistingWars()
    local majors = IAEA_GetAliveMajorPlayers()
    for i = 1, #majors do
        for j = i + 1, #majors do
            local a = majors[i]
            local b = majors[j]
            if IAEA_IsAtWar(a, b) then IAEA_MakePeace(a, b) end
        end
    end
end

local function IAEA_IsMilitaryAlliance(playerA, playerB)
    local diplo = IAEA_GetPlayerDiplomacy(playerA)
    if diplo == nil then return false end

    local militaryIndex = nil
    if GameInfo ~= nil and GameInfo.Alliances ~= nil and GameInfo.Alliances["ALLIANCE_MILITARY"] ~= nil then
        militaryIndex = GameInfo.Alliances["ALLIANCE_MILITARY"].Index
    end

    if diplo.GetAllianceType ~= nil then
        local ok, allianceType = IAEA_SafeCall(diplo.GetAllianceType, diplo, playerB)
        if ok and allianceType ~= nil then
            if militaryIndex ~= nil and allianceType == militaryIndex then return true end
            if tostring(allianceType) == "ALLIANCE_MILITARY" then return true end
        end
    end

    return false
end

local function IAEA_ForceMeet(playerA, playerB)
    local diploA = IAEA_GetPlayerDiplomacy(playerA)
    local diploB = IAEA_GetPlayerDiplomacy(playerB)

    if diploA ~= nil and diploA.SetHasMet ~= nil then
        pcall(diploA.SetHasMet, diploA, playerB, true)
        pcall(diploA.SetHasMet, diploA, playerB)
    end

    if diploB ~= nil and diploB.SetHasMet ~= nil then
        pcall(diploB.SetHasMet, diploB, playerA, true)
        pcall(diploB.SetHasMet, diploB, playerA)
    end
end

local function IAEA_DeclareWar(attackerID, targetID)
    if attackerID == targetID then
        return false
    end

    IAEA_ForceMeet(attackerID, targetID)

    if IAEA_IsAtWar(attackerID, targetID) then
        IAEA_Log("CRISIS_WAR_CONFIRMED attacker=" .. tostring(attackerID) .. " target=" .. tostring(targetID) .. " already_at_war=true")
        return true
    end

    local didCall = false
    local warType = nil

    if WarTypes ~= nil then
        warType = WarTypes.SURPRISE_WAR or WarTypes.FORMAL_WAR
    end

    local diplo = IAEA_GetPlayerDiplomacy(attackerID)

    if diplo ~= nil and diplo.DeclareWarOn ~= nil then
        if warType ~= nil then
            local ok = pcall(diplo.DeclareWarOn, diplo, targetID, warType)
            if ok then
                didCall = true
                IAEA_Log("CRISIS_WAR_CALL attacker=" .. tostring(attackerID) .. " target=" .. tostring(targetID) .. " method=DeclareWarOn warType=" .. tostring(warType))
            end
        end

        if not IAEA_IsAtWar(attackerID, targetID) then
            local ok2 = pcall(diplo.DeclareWarOn, diplo, targetID)
            if ok2 then
                didCall = true
                IAEA_Log("CRISIS_WAR_CALL attacker=" .. tostring(attackerID) .. " target=" .. tostring(targetID) .. " method=DeclareWarOn default")
            end
        end
    end

    if not IAEA_IsAtWar(attackerID, targetID) and DiplomacyManager ~= nil and DiplomacyManager.DeclareWar ~= nil then
        if warType ~= nil then
            local ok3 = pcall(DiplomacyManager.DeclareWar, attackerID, targetID, warType)
            if ok3 then
                didCall = true
                IAEA_Log("CRISIS_WAR_CALL attacker=" .. tostring(attackerID) .. " target=" .. tostring(targetID) .. " method=DiplomacyManager warType=" .. tostring(warType))
            end
        end

        if not IAEA_IsAtWar(attackerID, targetID) then
            local ok4 = pcall(DiplomacyManager.DeclareWar, attackerID, targetID)
            if ok4 then
                didCall = true
                IAEA_Log("CRISIS_WAR_CALL attacker=" .. tostring(attackerID) .. " target=" .. tostring(targetID) .. " method=DiplomacyManager default")
            end
        end
    end

    if IAEA_IsAtWar(attackerID, targetID) then
        IAEA_Log("CRISIS_WAR_CONFIRMED attacker=" .. tostring(attackerID) .. " target=" .. tostring(targetID))
        return true
    end

    IAEA_Log("CRISIS_WAR_NOT_CONFIRMED attacker=" .. tostring(attackerID) .. " target=" .. tostring(targetID) .. " didCall=" .. tostring(didCall))
    return false
end

local IAEA_RESERVED_PLOTS_SESSION = {}

local function IAEA_PlotReserveKey(x, y)
    return "IAEA_CRISIS_RESERVED_PLOT_" .. tostring(x) .. "_" .. tostring(y)
end

local function IAEA_IsPlotReserved(x, y)
    local key = IAEA_PlotReserveKey(x, y)

    if IAEA_RESERVED_PLOTS_SESSION[key] == true then
        return true
    end

    local value = IAEA_GetGameProperty(key)
    if value == true or value == 1 or value == "1" then
        return true
    end

    return false
end

local function IAEA_MarkPlotReserved(x, y)
    local key = IAEA_PlotReserveKey(x, y)
    IAEA_RESERVED_PLOTS_SESSION[key] = true
    IAEA_SetGameProperty(key, 1)
end

local function IAEA_GetPlotXY(plot)
    if plot == nil then
        return nil, nil
    end

    local x = nil
    local y = nil

    if plot.GetX ~= nil then
        local okX, valueX = IAEA_SafeCall(plot.GetX, plot)
        if okX then
            x = valueX
        end
    end

    if plot.GetY ~= nil then
        local okY, valueY = IAEA_SafeCall(plot.GetY, plot)
        if okY then
            y = valueY
        end
    end

    return x, y
end

local function IAEA_IsUsablePlot(plot)
    if plot == nil then
        return false
    end

    if plot.IsWater ~= nil then
        local okWater, isWater = IAEA_SafeCall(plot.IsWater, plot)
        if okWater and isWater == true then
            return false
        end
    end

    if plot.IsImpassable ~= nil then
        local okImp, isImp = IAEA_SafeCall(plot.IsImpassable, plot)
        if okImp and isImp == true then
            return false
        end
    end

    return true
end

local function IAEA_GetPlotOwner(plot)
    if plot ~= nil and plot.GetOwner ~= nil then
        local ok, owner = IAEA_SafeCall(plot.GetOwner, plot)
        if ok and owner ~= nil then
            return tonumber(owner)
        end
    end

    return nil
end

local function IAEA_PlotHasUnit(plot)
    if plot == nil then
        return false
    end

    if plot.GetUnitCount ~= nil then
        local ok, count = IAEA_SafeCall(plot.GetUnitCount, plot)
        if ok and count ~= nil and tonumber(count) ~= nil and tonumber(count) > 0 then
            return true
        end
    end

    if plot.IsUnit ~= nil then
        local ok2, hasUnit = IAEA_SafeCall(plot.IsUnit, plot)
        if ok2 and hasUnit == true then
            return true
        end
    end

    return false
end

local function IAEA_PlotIsCityCenter(plot)
    if plot == nil then
        return false
    end

    if plot.IsCity ~= nil then
        local okCity, isCity = IAEA_SafeCall(plot.IsCity, plot)
        if okCity and isCity == true then
            return true
        end
    end

    return false
end

local function IAEA_IsValidTankSpawnPlot(plot)
    if not IAEA_IsUsablePlot(plot) then
        return false
    end

    local x, y = IAEA_GetPlotXY(plot)
    if x == nil or y == nil then
        return false
    end

    if IAEA_IsPlotReserved(x, y) then
        return false
    end

    if IAEA_PlotHasUnit(plot) then
        return false
    end

    if IAEA_PlotIsCityCenter(plot) then
        return false
    end

    return true
end

local function IAEA_AddSpawnCandidate(candidates, seen, plot, targetID, preferOutsideBorders, reason)
    if not IAEA_IsValidTankSpawnPlot(plot) then
        return
    end

    local x, y = IAEA_GetPlotXY(plot)
    if x == nil or y == nil then
        return
    end

    local key = tostring(x) .. "," .. tostring(y)
    if seen[key] == true then
        return
    end
    seen[key] = true

    local owner = IAEA_GetPlotOwner(plot)

    if preferOutsideBorders == true and owner ~= nil and owner == targetID then
        return
    end

    table.insert(candidates, { x = x, y = y, reason = reason })
end

local function IAEA_CollectRing(candidates, seen, frontier, targetID, preferOutsideBorders, reason)
    local nextFrontier = {}

    if Map == nil or Map.GetAdjacentPlot == nil then
        return nextFrontier
    end

    for _, source in ipairs(frontier) do
        if source ~= nil and source.x ~= nil and source.y ~= nil then
            for direction = 0, 5 do
                local okPlot, plot = IAEA_SafeCall(Map.GetAdjacentPlot, source.x, source.y, direction)
                if okPlot and plot ~= nil then
                    local px, py = IAEA_GetPlotXY(plot)
                    if px ~= nil and py ~= nil then
                        table.insert(nextFrontier, { x = px, y = py })
                        IAEA_AddSpawnCandidate(candidates, seen, plot, targetID, preferOutsideBorders, reason)
                    end
                end
            end
        end
    end

    return nextFrontier
end

local function IAEA_ChooseCandidate(candidates)
    for _, candidate in ipairs(candidates) do
        if candidate ~= nil and candidate.x ~= nil and candidate.y ~= nil then
            return candidate.x, candidate.y, candidate.reason
        end
    end

    return nil, nil, nil
end

local function IAEA_FindSpawnNearTarget(attackerID, targetID)
    local targetCities = IAEA_GetCities(targetID)

    if targetCities ~= nil and targetCities.Members ~= nil then
        for _, city in targetCities:Members() do
            local cx, cy = IAEA_GetCityXY(city)

            if cx ~= nil and cy ~= nil then
                local frontier = { { x = cx, y = cy } }

                local outsideCandidates = {}
                local outsideSeen = {}
                outsideSeen[tostring(cx) .. "," .. tostring(cy)] = true

                for ring = 1, 5 do
                    frontier = IAEA_CollectRing(outsideCandidates, outsideSeen, frontier, targetID, true, "outside_target_borders_r" .. tostring(ring))
                    local ox, oy, oreason = IAEA_ChooseCandidate(outsideCandidates)
                    if ox ~= nil and oy ~= nil then
                        return ox, oy, oreason
                    end
                end

                local fallbackCandidates = {}
                local fallbackSeen = {}
                fallbackSeen[tostring(cx) .. "," .. tostring(cy)] = true
                frontier = { { x = cx, y = cy } }

                for ring2 = 1, 3 do
                    frontier = IAEA_CollectRing(fallbackCandidates, fallbackSeen, frontier, targetID, false, "safe_near_target_r" .. tostring(ring2))
                    local fx, fy, freason = IAEA_ChooseCandidate(fallbackCandidates)
                    if fx ~= nil and fy ~= nil then
                        return fx, fy, freason
                    end
                end
            end
        end
    end

    local attackerCity = IAEA_GetFirstCity(attackerID)
    local ax, ay = IAEA_GetCityXY(attackerCity)
    if ax ~= nil and ay ~= nil and not IAEA_IsPlotReserved(ax, ay) then
        return ax, ay, "attacker_city_fallback"
    end

    return nil, nil, "no_valid_plot"
end

local function IAEA_GetCurrentTurn()
    if Game ~= nil and Game.GetCurrentGameTurn ~= nil then
        local ok, turn = IAEA_SafeCall(Game.GetCurrentGameTurn, Game)
        if ok and turn ~= nil and tonumber(turn) ~= nil then
            return tonumber(turn)
        end
    end

    if Game ~= nil and Game.GetCurrentTurn ~= nil then
        local ok2, turn2 = IAEA_SafeCall(Game.GetCurrentTurn, Game)
        if ok2 and turn2 ~= nil and tonumber(turn2) ~= nil then
            return tonumber(turn2)
        end
    end

    return 0
end

local function IAEA_CrisisTankCountKey(attackerID, targetID)
    return "IAEA_CRISIS_TANK_COUNT_" .. tostring(attackerID) .. "_VS_" .. tostring(targetID)
end

local function IAEA_GetCrisisTankCount(attackerID, targetID)
    local value = IAEA_GetGameProperty(IAEA_CrisisTankCountKey(attackerID, targetID))
    if value ~= nil and tonumber(value) ~= nil then
        return tonumber(value)
    end
    return 0
end

local function IAEA_SetCrisisTankCount(attackerID, targetID, count)
    IAEA_SetGameProperty(IAEA_CrisisTankCountKey(attackerID, targetID), tonumber(count) or 0)
end

local function IAEA_SpawnCrisisTank(attackerID, targetID)
    local currentCount = IAEA_GetCrisisTankCount(attackerID, targetID)

    if currentCount >= CRISIS_MAX_TANKS_PER_PLAYER then
        IAEA_Log("CRISIS_TANK_LIMIT attacker=" .. tostring(attackerID) .. " target=" .. tostring(targetID) .. " count=" .. tostring(currentCount))
        return false
    end

    local x, y, reason = IAEA_FindSpawnNearTarget(attackerID, targetID)
    if x == nil or y == nil then
        IAEA_Log("CRISIS_TANK_FAILED attacker=" .. tostring(attackerID) .. " target=" .. tostring(targetID) .. " reason=" .. tostring(reason))
        return false
    end

    if UnitManager ~= nil and UnitManager.InitUnit ~= nil then
        local ok = pcall(UnitManager.InitUnit, attackerID, UNIT_CRISIS_TANK, x, y)
        if ok then
            local newCount = currentCount + 1
            IAEA_SetCrisisTankCount(attackerID, targetID, newCount)
            IAEA_MarkPlotReserved(x, y)
            IAEA_Log("CRISIS_TANK_SPAWNED attacker=" .. tostring(attackerID) .. " target=" .. tostring(targetID) .. " unit=" .. UNIT_CRISIS_TANK .. " x=" .. tostring(x) .. " y=" .. tostring(y) .. " reason=" .. tostring(reason) .. " count=" .. tostring(newCount))
            return true
        end

        if GameInfo ~= nil and GameInfo.Units ~= nil and GameInfo.Units[UNIT_CRISIS_TANK] ~= nil then
            local unitIndex = GameInfo.Units[UNIT_CRISIS_TANK].Index
            local ok2 = pcall(UnitManager.InitUnit, attackerID, unitIndex, x, y)
            if ok2 then
                local newCount2 = currentCount + 1
                IAEA_SetCrisisTankCount(attackerID, targetID, newCount2)
                IAEA_MarkPlotReserved(x, y)
                IAEA_Log("CRISIS_TANK_SPAWNED attacker=" .. tostring(attackerID) .. " target=" .. tostring(targetID) .. " unitIndex=" .. tostring(unitIndex) .. " x=" .. tostring(x) .. " y=" .. tostring(y) .. " reason=" .. tostring(reason) .. " count=" .. tostring(newCount2))
                return true
            end
        end
    end

    IAEA_Log("CRISIS_TANK_FAILED attacker=" .. tostring(attackerID) .. " target=" .. tostring(targetID) .. " reason=init_failed unitManager=" .. tostring(UnitManager ~= nil) .. " initUnit=" .. tostring(UnitManager ~= nil and UnitManager.InitUnit ~= nil))
    return false
end

local function IAEA_GetWMDCount(playerID, wmdType)
    local player = Players[playerID]
    if player == nil or player.GetWMDs == nil then return 0 end

    local okWmds, wmds = IAEA_SafeCall(player.GetWMDs, player)
    if not okWmds or wmds == nil then return 0 end

    if wmds.GetWeaponCount ~= nil then
        local ok1, count1 = IAEA_SafeCall(wmds.GetWeaponCount, wmds, wmdType)
        if ok1 and count1 ~= nil and tonumber(count1) ~= nil then return tonumber(count1) end

        if GameInfo ~= nil and GameInfo.WMDs ~= nil and GameInfo.WMDs[wmdType] ~= nil then
            local index = GameInfo.WMDs[wmdType].Index
            local ok2, count2 = IAEA_SafeCall(wmds.GetWeaponCount, wmds, index)
            if ok2 and count2 ~= nil and tonumber(count2) ~= nil then return tonumber(count2) end
        end
    end

    return 0
end

local function IAEA_ChangeRealWMDCount(playerID, wmdType, amount)
    amount = tonumber(amount) or 0
    if amount == 0 then
        return false, "zero_amount"
    end

    local player = Players[playerID]
    if player == nil then
        return false, "no_player"
    end

    local wmdIndex = nil
    if GameInfo ~= nil and GameInfo.WMDs ~= nil and GameInfo.WMDs[wmdType] ~= nil then
        wmdIndex = GameInfo.WMDs[wmdType].Index
    end

    local okWmds, wmds = false, nil
    if player.GetWMDs ~= nil then
        okWmds, wmds = IAEA_SafeCall(player.GetWMDs, player)
    end

    if okWmds == true and wmds ~= nil then
        local candidates = {
            { method = "ChangeWeaponCount", args = { wmdType, amount } },
            { method = "ChangeWeaponCount", args = { wmdIndex, amount } },
            { method = "ChangeWMDCount", args = { wmdType, amount } },
            { method = "ChangeWMDCount", args = { wmdIndex, amount } },
            { method = "AddWeaponCount", args = { wmdType, amount } },
            { method = "AddWeaponCount", args = { wmdIndex, amount } },
            { method = "ChangeNumWeapons", args = { wmdType, amount } },
            { method = "ChangeNumWeapons", args = { wmdIndex, amount } }
        }

        for _, candidate in ipairs(candidates) do
            local method = wmds[candidate.method]
            if method ~= nil and candidate.args[1] ~= nil then
                local ok = pcall(method, wmds, candidate.args[1], candidate.args[2])
                if ok then
                    IAEA_Log("DEBUG_REAL_WMD_GRANT player=" .. tostring(playerID) .. " wmd=" .. tostring(wmdType) .. " amount=" .. tostring(amount) .. " method=wmds." .. tostring(candidate.method))
                    return true, "wmds." .. tostring(candidate.method)
                end
            end
        end

        if wmds.SetWeaponCount ~= nil then
            local current = IAEA_GetWMDCount(playerID, wmdType)
            local newCount = current + amount
            if newCount < 0 then newCount = 0 end

            local okSet1 = pcall(wmds.SetWeaponCount, wmds, wmdType, newCount)
            if okSet1 then
                IAEA_Log("DEBUG_REAL_WMD_GRANT player=" .. tostring(playerID) .. " wmd=" .. tostring(wmdType) .. " amount=" .. tostring(amount) .. " method=wmds.SetWeaponCount(type)")
                return true, "wmds.SetWeaponCount(type)"
            end

            if wmdIndex ~= nil then
                local okSet2 = pcall(wmds.SetWeaponCount, wmds, wmdIndex, newCount)
                if okSet2 then
                    IAEA_Log("DEBUG_REAL_WMD_GRANT player=" .. tostring(playerID) .. " wmd=" .. tostring(wmdType) .. " amount=" .. tostring(amount) .. " method=wmds.SetWeaponCount(index)")
                    return true, "wmds.SetWeaponCount(index)"
                end
            end
        end
    end

    if WMDManager ~= nil then
        local managerCandidates = {
            { method = "ChangeWeaponCount", args = { playerID, wmdType, amount } },
            { method = "ChangeWeaponCount", args = { playerID, wmdIndex, amount } },
            { method = "ChangeWMDCount", args = { playerID, wmdType, amount } },
            { method = "ChangeWMDCount", args = { playerID, wmdIndex, amount } },
            { method = "AddWeapon", args = { playerID, wmdType, amount } },
            { method = "AddWeapon", args = { playerID, wmdIndex, amount } },
            { method = "AddWMD", args = { playerID, wmdType, amount } },
            { method = "AddWMD", args = { playerID, wmdIndex, amount } }
        }

        for _, candidate in ipairs(managerCandidates) do
            local method = WMDManager[candidate.method]
            if method ~= nil and candidate.args[2] ~= nil then
                local ok = pcall(method, candidate.args[1], candidate.args[2], candidate.args[3])
                if ok then
                    IAEA_Log("DEBUG_REAL_WMD_GRANT player=" .. tostring(playerID) .. " wmd=" .. tostring(wmdType) .. " amount=" .. tostring(amount) .. " method=WMDManager." .. tostring(candidate.method))
                    return true, "WMDManager." .. tostring(candidate.method)
                end
            end
        end
    end

    IAEA_Log("DEBUG_REAL_WMD_GRANT_FAILED player=" .. tostring(playerID) .. " wmd=" .. tostring(wmdType) .. " amount=" .. tostring(amount) .. " hasWMDs=" .. tostring(wmds ~= nil) .. " hasWMDManager=" .. tostring(WMDManager ~= nil))
    return false, "no_supported_wmd_change_method"
end


local function IAEA_TargetHasNuclearWeapon(playerID)
    local nuke = IAEA_GetWMDCount(playerID, "WMD_NUCLEAR_DEVICE")
    local thermo = IAEA_GetWMDCount(playerID, "WMD_THERMONUCLEAR_DEVICE")
    return (nuke + thermo) > 0
end


local function IAEA_StockpileKey(playerID)
    return "IAEA_WMD_STOCKPILE_" .. tostring(playerID)
end

local function IAEA_LastSanctionTurnKey(playerID)
    return "IAEA_SANCTION_TURN_" .. tostring(playerID)
end

local function IAEA_ParseStockpileString(value)
    if value == nil then
        return nil, nil, nil
    end

    local text = tostring(value)
    local nuclearText, thermoText = string.match(text, "^(%-?%d+)/(%-?%d+)$")
    if nuclearText == nil or thermoText == nil then
        return nil, nil, nil
    end

    local nuclear = tonumber(nuclearText) or 0
    local thermo = tonumber(thermoText) or 0
    return nuclear, thermo, nuclear + thermo
end

local function IAEA_GetNuclearStockpile(playerID)
    local nuclear = IAEA_GetWMDCount(playerID, "WMD_NUCLEAR_DEVICE")
    local thermo = IAEA_GetWMDCount(playerID, "WMD_THERMONUCLEAR_DEVICE")

    local fakeNuclear = tonumber(IAEA_GetGameProperty("IAEA_DEBUG_FAKE_NUCLEAR_DEVICE_" .. tostring(playerID))) or 0
    local fakeThermo = tonumber(IAEA_GetGameProperty("IAEA_DEBUG_FAKE_THERMONUCLEAR_DEVICE_" .. tostring(playerID))) or 0

    nuclear = nuclear + fakeNuclear
    thermo = thermo + fakeThermo

    return nuclear, thermo, nuclear + thermo
end


local function IAEA_GetWMDMaintenanceValue(wmdType, fallback)
    local info = nil

    if GameInfo ~= nil and GameInfo.WMDs ~= nil then
        info = GameInfo.WMDs[wmdType]
    end

    if info ~= nil then
        local fields = {
            "Maintenance",
            "GoldMaintenance",
            "MaintenanceCost",
            "GoldMaintenanceCost",
            "CostPerTurn",
            "GoldCostPerTurn"
        }

        for _, field in ipairs(fields) do
            local value = tonumber(info[field])
            if value ~= nil then
                return value, "GameInfo.WMDs." .. tostring(field)
            end
        end
    end

    return fallback, "fallback"
end

local function IAEA_UpdateEconomicBreakdown(playerID, nuclear, thermo)
    nuclear = tonumber(nuclear) or 0
    thermo = tonumber(thermo) or 0

    local nuclearCost, nuclearSource = IAEA_GetWMDMaintenanceValue("WMD_NUCLEAR_DEVICE", IAEA_WMD_NUCLEAR_MAINTENANCE_FALLBACK)
    local thermoCost, thermoSource = IAEA_GetWMDMaintenanceValue("WMD_THERMONUCLEAR_DEVICE", IAEA_WMD_THERMO_MAINTENANCE_FALLBACK)

    local nuclearMaintenance = nuclear * nuclearCost
    local thermoMaintenance = thermo * thermoCost
    local totalMaintenance = nuclearMaintenance + thermoMaintenance
    local sanctionTax = tonumber(IAEA_GetGameProperty(IAEA_LastGoldTaxKey(playerID))) or 0
    local totalNuclearLoad = totalMaintenance + sanctionTax

    IAEA_SetGameProperty(IAEA_LastWMDNuclearMaintenanceKey(playerID), nuclearMaintenance)
    IAEA_SetGameProperty(IAEA_LastWMDThermoMaintenanceKey(playerID), thermoMaintenance)
    IAEA_SetGameProperty(IAEA_LastWMDMaintenanceKey(playerID), totalMaintenance)
    IAEA_SetGameProperty(IAEA_LastWMDMaintenanceSourceKey(playerID), tostring(nuclearSource) .. "/" .. tostring(thermoSource))
    IAEA_SetGameProperty(IAEA_LastGoldNuclearLoadKey(playerID), totalNuclearLoad)

    IAEA_Log("IAEA_ECON_BREAKDOWN player=" .. tostring(playerID) .. " nuclear=" .. tostring(nuclear) .. " thermo=" .. tostring(thermo) .. " wmdMaintenance=" .. tostring(totalMaintenance) .. " nuclearMaintenance=" .. tostring(nuclearMaintenance) .. " thermoMaintenance=" .. tostring(thermoMaintenance) .. " sanctionTax=" .. tostring(sanctionTax) .. " totalNuclearLoad=" .. tostring(totalNuclearLoad) .. " source=" .. tostring(nuclearSource) .. "/" .. tostring(thermoSource))
end


local function IAEA_GetNuclearInfluenceBonus(nuclear, thermo)
    nuclear = tonumber(nuclear) or 0
    thermo = tonumber(thermo) or 0

    if thermo > 0 then
        return 7 + (thermo - 1) + nuclear
    end

    if nuclear > 0 then
        return 5 + (nuclear - 1)
    end

    return 0
end

local function IAEA_GetPlayerTreasury(playerID)
    local player = Players[playerID]
    if player == nil or player.GetTreasury == nil then
        return nil
    end

    local ok, treasury = IAEA_SafeCall(player.GetTreasury, player)
    if ok and treasury ~= nil then
        return treasury
    end

    return nil
end

local function IAEA_GetGoldYield(playerID)
    local treasury = IAEA_GetPlayerTreasury(playerID)
    if treasury == nil then
        return nil, "no_treasury"
    end

    if treasury.GetGoldYield ~= nil then
        local ok, value = IAEA_SafeCall(treasury.GetGoldYield, treasury)
        if ok and value ~= nil and tonumber(value) ~= nil then
            return tonumber(value), "GetGoldYield"
        end
    end

    if treasury.GetGoldYieldFromCities ~= nil then
        local ok2, value2 = IAEA_SafeCall(treasury.GetGoldYieldFromCities, treasury)
        if ok2 and value2 ~= nil and tonumber(value2) ~= nil then
            return tonumber(value2), "GetGoldYieldFromCities"
        end
    end

    return nil, "no_gold_yield_method"
end

local function IAEA_ChangeGold(playerID, amount)
    local treasury = IAEA_GetPlayerTreasury(playerID)
    if treasury == nil then
        return false, "no_treasury"
    end

    if treasury.ChangeGoldBalance ~= nil then
        local ok = pcall(treasury.ChangeGoldBalance, treasury, amount)
        if ok then
            return true, "ChangeGoldBalance"
        end
    end

    if treasury.ChangeGoldBalanceYield ~= nil then
        local ok2 = pcall(treasury.ChangeGoldBalanceYield, treasury, amount)
        if ok2 then
            return true, "ChangeGoldBalanceYield"
        end
    end

    return false, "no_change_gold_method"
end


local function IAEA_DebugForceSanctionsForPlayer(playerID, reason)
    if DEBUG_FORCE_SANCTIONS_AFTER_CRISIS_END ~= true then
        return
    end

    if playerID == nil then
        return
    end

    local already = IAEA_GetGameProperty("IAEA_DEBUG_FAKE_SANCTIONS_DONE_" .. tostring(playerID))
    if already == true or already == 1 or already == "1" then
        return
    end

    IAEA_SetGameProperty("IAEA_DEBUG_FAKE_SANCTIONS_DONE_" .. tostring(playerID), 1)
    IAEA_SetGameProperty("IAEA_DEBUG_FAKE_NUCLEAR_DEVICE_" .. tostring(playerID), 1)

    IAEA_Log("DEBUG_FORCE_SANCTIONS player=" .. tostring(playerID) .. " reason=" .. tostring(reason))
end


local function IAEA_GetGoldBalance(playerID)
    local treasury = IAEA_GetPlayerTreasury(playerID)
    if treasury == nil then
        return nil
    end

    if treasury.GetGoldBalance ~= nil then
        local ok, value = IAEA_SafeCall(treasury.GetGoldBalance, treasury)
        if ok and value ~= nil and tonumber(value) ~= nil then
            return tonumber(value)
        end
    end

    return nil
end



local function IAEA_CallObjectMethod(obj, methodName, ...)
    if obj == nil or methodName == nil then
        return false, nil, "no_object_or_method"
    end

    local method = nil
    local okGet = pcall(function()
        method = obj[methodName]
    end)

    if okGet ~= true or type(method) ~= "function" then
        return false, nil, "method_missing"
    end

    local okCall, result = pcall(method, obj, ...)
    if okCall == true then
        return true, result, methodName
    end

    return false, nil, "method_failed"
end

local function IAEA_GetPlayerInfluenceObject(playerID)
    local player = Players[playerID]
    if player == nil then
        return nil, "no_player"
    end

    local ok, influence, method = IAEA_CallObjectMethod(player, "GetInfluence")
    if ok == true and influence ~= nil then
        return influence, method
    end

    return nil, "no_influence_object"
end

local function IAEA_GetInfluencePointBalance(playerID)
    local influence, source = IAEA_GetPlayerInfluenceObject(playerID)
    if influence == nil then
        return nil, source
    end

    local methods = {
        "GetPointsEarnedTowardsToken",
        "GetPointsTowardsToken",
        "GetInfluencePoints",
        "GetPoints"
    }

    for _, methodName in ipairs(methods) do
        local ok, value, used = IAEA_CallObjectMethod(influence, methodName)
        if ok == true and value ~= nil and tonumber(value) ~= nil then
            return tonumber(value), used
        end
    end

    return nil, "no_influence_balance_method"
end

local function IAEA_ChangeInfluencePoints(playerID, amount)
    amount = tonumber(amount) or 0
    if amount == 0 then
        return false, "zero_amount", nil, nil
    end

    local influence, source = IAEA_GetPlayerInfluenceObject(playerID)
    if influence == nil then
        return false, source, nil, nil
    end

    local before, beforeMethod = IAEA_GetInfluencePointBalance(playerID)

    local methods = {
        "ChangePointsEarnedTowardsToken",
        "ChangePointsTowardsToken",
        "ChangeInfluencePoints",
        "ChangePoints"
    }

    for _, methodName in ipairs(methods) do
        local ok, value, used = IAEA_CallObjectMethod(influence, methodName, amount)
        if ok == true then
            local after, afterMethod = IAEA_GetInfluencePointBalance(playerID)
            return true, used .. ";beforeMethod=" .. tostring(beforeMethod) .. ";afterMethod=" .. tostring(afterMethod), before, after
        end
    end

    return false, "no_influence_change_method", before, nil
end

local function IAEA_GetPlayerDiplomacyObject(playerID)
    local player = Players[playerID]
    if player == nil then
        return nil, "no_player"
    end

    local ok, diplomacy, method = IAEA_CallObjectMethod(player, "GetDiplomacy")
    if ok == true and diplomacy ~= nil then
        return diplomacy, method
    end

    return nil, "no_diplomacy_object"
end

local function IAEA_GetDiplomaticFavorBalance(playerID)
    local player = Players[playerID]
    if player == nil then
        return nil, "no_player"
    end

    local playerMethods = {
        "GetDiplomaticFavor",
        "GetFavor"
    }

    for _, methodName in ipairs(playerMethods) do
        local ok, value, used = IAEA_CallObjectMethod(player, methodName)
        if ok == true and value ~= nil and tonumber(value) ~= nil then
            return tonumber(value), "player." .. used
        end
    end

    local diplomacy, source = IAEA_GetPlayerDiplomacyObject(playerID)
    if diplomacy ~= nil then
        local diplomacyMethods = {
            "GetDiplomaticFavor",
            "GetFavor"
        }

        for _, methodName in ipairs(diplomacyMethods) do
            local ok, value, used = IAEA_CallObjectMethod(diplomacy, methodName)
            if ok == true and value ~= nil and tonumber(value) ~= nil then
                return tonumber(value), "diplomacy." .. used
            end
        end
    end

    return nil, "no_favor_balance_method"
end

local function IAEA_ChangeDiplomaticFavor(playerID, amount)
    amount = tonumber(amount) or 0
    if amount == 0 then
        return false, "zero_amount", nil, nil
    end

    local player = Players[playerID]
    if player == nil then
        return false, "no_player", nil, nil
    end

    local before, beforeMethod = IAEA_GetDiplomaticFavorBalance(playerID)

    local playerMethods = {
        "ChangeDiplomaticFavor",
        "ChangeFavor"
    }

    for _, methodName in ipairs(playerMethods) do
        local ok, value, used = IAEA_CallObjectMethod(player, methodName, amount)
        if ok == true then
            local after, afterMethod = IAEA_GetDiplomaticFavorBalance(playerID)
            return true, "player." .. used .. ";beforeMethod=" .. tostring(beforeMethod) .. ";afterMethod=" .. tostring(afterMethod), before, after
        end
    end

    local diplomacy, source = IAEA_GetPlayerDiplomacyObject(playerID)
    if diplomacy ~= nil then
        local diplomacyMethods = {
            "ChangeDiplomaticFavor",
            "ChangeFavor"
        }

        for _, methodName in ipairs(diplomacyMethods) do
            local ok, value, used = IAEA_CallObjectMethod(diplomacy, methodName, amount)
            if ok == true then
                local after, afterMethod = IAEA_GetDiplomaticFavorBalance(playerID)
                return true, "diplomacy." .. used .. ";beforeMethod=" .. tostring(beforeMethod) .. ";afterMethod=" .. tostring(afterMethod), before, after
            end
        end
    end

    return false, "no_favor_change_method", before, nil
end

local function IAEA_ApplyNuclearInfluenceBonus(playerID, amount)
    amount = tonumber(amount) or 0
    if amount <= 0 then
        return false, "zero_or_negative_bonus", nil, nil, "none"
    end

    local okInfluence, methodInfluence, beforeInfluence, afterInfluence = IAEA_ChangeInfluencePoints(playerID, amount)
    if okInfluence == true then
        return true, methodInfluence, beforeInfluence, afterInfluence, "influence_points"
    end

    local okFavor, methodFavor, beforeFavor, afterFavor = IAEA_ChangeDiplomaticFavor(playerID, amount)
    if okFavor == true then
        return true, methodFavor, beforeFavor, afterFavor, "diplomatic_favor_fallback"
    end

    return false, "influence_failed=" .. tostring(methodInfluence) .. ";favor_failed=" .. tostring(methodFavor), beforeInfluence, nil, "none"
end

local function IAEA_GetPlayerScienceObject(playerID)
    local techs = IAEA_GetPlayerTechs(playerID)
    if techs ~= nil then
        return techs, "player.GetTechs"
    end

    local player = Players[playerID]
    if player ~= nil then
        local okStats, stats, methodStats = IAEA_CallObjectMethod(player, "GetStats")
        if okStats == true and stats ~= nil then
            return stats, "player.GetStats"
        end
    end

    return nil, "no_science_object"
end

local function IAEA_GetScienceYield(playerID)
    local obj, source = IAEA_GetPlayerScienceObject(playerID)
    if obj == nil then
        return nil, source
    end

    local methods = {
        "GetScienceYield",
        "GetScienceYieldFromCities",
        "GetResearchYield",
        "GetScience"
    }

    for _, methodName in ipairs(methods) do
        local ok, value, used = IAEA_CallObjectMethod(obj, methodName)
        if ok == true and value ~= nil and tonumber(value) ~= nil then
            return tonumber(value), source .. "." .. tostring(used)
        end
    end

    return nil, "no_science_yield_method"
end

local function IAEA_ChangeScienceProgress(playerID, amount)
    amount = tonumber(amount) or 0
    if amount == 0 then
        return false, "zero_amount"
    end

    local techs = IAEA_GetPlayerTechs(playerID)
    if techs == nil then
        return false, "no_techs"
    end

    local methods = {
        "ChangeCurrentResearchProgress",
        "ChangeResearchProgress",
        "ChangeCurrentResearchProgressPercent"
    }

    for _, methodName in ipairs(methods) do
        local ok, value, used = IAEA_CallObjectMethod(techs, methodName, amount)
        if ok == true then
            return true, used
        end
    end

    return false, "no_science_progress_change_method"
end

local function IAEA_GetPlayerCultureObject(playerID)
    local player = Players[playerID]
    if player == nil then
        return nil, "no_player"
    end

    local okCulture, culture, methodCulture = IAEA_CallObjectMethod(player, "GetCulture")
    if okCulture == true and culture ~= nil then
        return culture, "player." .. tostring(methodCulture)
    end

    local okStats, stats, methodStats = IAEA_CallObjectMethod(player, "GetStats")
    if okStats == true and stats ~= nil then
        return stats, "player." .. tostring(methodStats)
    end

    return nil, "no_culture_object"
end

local function IAEA_GetCultureYield(playerID)
    local obj, source = IAEA_GetPlayerCultureObject(playerID)
    if obj == nil then
        return nil, source
    end

    local methods = {
        "GetCultureYield",
        "GetCultureYieldFromCities",
        "GetCulture"
    }

    for _, methodName in ipairs(methods) do
        local ok, value, used = IAEA_CallObjectMethod(obj, methodName)
        if ok == true and value ~= nil and tonumber(value) ~= nil then
            return tonumber(value), source .. "." .. tostring(used)
        end
    end

    return nil, "no_culture_yield_method"
end

local function IAEA_ChangeCultureProgress(playerID, amount)
    amount = tonumber(amount) or 0
    if amount == 0 then
        return false, "zero_amount"
    end

    local player = Players[playerID]
    if player == nil then
        return false, "no_player"
    end

    local okCulture, culture, methodCulture = IAEA_CallObjectMethod(player, "GetCulture")
    if okCulture ~= true or culture == nil then
        return false, "no_culture_object"
    end

    local methods = {
        "ChangeCurrentCulturalProgress",
        "ChangeCurrentCultureProgress",
        "ChangeCultureProgress",
        "ChangeCurrentCivicProgress"
    }

    for _, methodName in ipairs(methods) do
        local ok, value, used = IAEA_CallObjectMethod(culture, methodName, amount)
        if ok == true then
            return true, tostring(methodCulture) .. "." .. tostring(used)
        end
    end

    return false, "no_culture_progress_change_method"
end

local function IAEA_ApplyGoldSanction(playerID, currentTurn, percent, levelLabel)
    local goldYield, yieldMethod = IAEA_GetGoldYield(playerID)
    if goldYield ~= nil and goldYield > 0 then
        local tax = math.floor(goldYield * percent)
        if tax < 1 then tax = 1 end

        local beforeGold = IAEA_GetGoldBalance(playerID)
        local okTax, taxMethod = IAEA_ChangeGold(playerID, -tax)
        local afterGold = IAEA_GetGoldBalance(playerID)
        IAEA_SetGameProperty(IAEA_LastGoldTaxKey(playerID), tax)
        IAEA_SetGameProperty(IAEA_LastGoldSanctionPercentKey(playerID), percent)
        local breakdownNuclear, breakdownThermo = IAEA_GetNuclearStockpile(playerID)
        IAEA_UpdateEconomicBreakdown(playerID, breakdownNuclear, breakdownThermo)
        IAEA_Log("NUCLEAR_SANCTION_GOLD_TAX player=" .. tostring(playerID) .. " turn=" .. tostring(currentTurn) .. " level=" .. tostring(levelLabel) .. " percent=" .. tostring(percent) .. " yield=" .. tostring(goldYield) .. " tax=" .. tostring(tax) .. " yieldMethod=" .. tostring(yieldMethod) .. " applied=" .. tostring(okTax) .. " method=" .. tostring(taxMethod) .. " goldBefore=" .. tostring(beforeGold) .. " goldAfter=" .. tostring(afterGold))
    else
        IAEA_SetGameProperty(IAEA_LastGoldTaxKey(playerID), 0)
        IAEA_SetGameProperty(IAEA_LastGoldSanctionPercentKey(playerID), 0)
        local breakdownNuclear, breakdownThermo = IAEA_GetNuclearStockpile(playerID)
        IAEA_UpdateEconomicBreakdown(playerID, breakdownNuclear, breakdownThermo)
        IAEA_Log("NUCLEAR_SANCTION_GOLD_TAX_SKIPPED player=" .. tostring(playerID) .. " turn=" .. tostring(currentTurn) .. " level=" .. tostring(levelLabel) .. " yield=" .. tostring(goldYield) .. " reason=" .. tostring(yieldMethod))
    end
end

local function IAEA_ApplySciencePenalty(playerID, currentTurn, percent, levelLabel)
    local scienceYield, scienceMethod = IAEA_GetScienceYield(playerID)
    if scienceYield ~= nil and scienceYield > 0 then
        local penalty = math.floor(scienceYield * percent)
        if penalty < 1 then penalty = 1 end

        local okScience, scienceChangeMethod = IAEA_ChangeScienceProgress(playerID, -penalty)
        IAEA_SetGameProperty(IAEA_LastSciencePenaltyKey(playerID), penalty)
        IAEA_Log("NUCLEAR_ISOLATION_SCIENCE_PENALTY player=" .. tostring(playerID) .. " turn=" .. tostring(currentTurn) .. " level=" .. tostring(levelLabel) .. " percent=" .. tostring(percent) .. " yield=" .. tostring(scienceYield) .. " penalty=" .. tostring(penalty) .. " yieldMethod=" .. tostring(scienceMethod) .. " applied=" .. tostring(okScience) .. " method=" .. tostring(scienceChangeMethod))
    else
        IAEA_SetGameProperty(IAEA_LastSciencePenaltyKey(playerID), 0)
        IAEA_Log("NUCLEAR_ISOLATION_SCIENCE_PENALTY_SKIPPED player=" .. tostring(playerID) .. " turn=" .. tostring(currentTurn) .. " level=" .. tostring(levelLabel) .. " yield=" .. tostring(scienceYield) .. " reason=" .. tostring(scienceMethod))
    end
end

local function IAEA_ApplyCulturePenalty(playerID, currentTurn, percent, levelLabel)
    local cultureYield, cultureMethod = IAEA_GetCultureYield(playerID)
    if cultureYield ~= nil and cultureYield > 0 then
        local penalty = math.floor(cultureYield * percent)
        if penalty < 1 then penalty = 1 end

        local okCulture, cultureChangeMethod = IAEA_ChangeCultureProgress(playerID, -penalty)
        IAEA_SetGameProperty(IAEA_LastCulturePenaltyKey(playerID), penalty)
        IAEA_Log("NUCLEAR_ISOLATION_CULTURE_PENALTY player=" .. tostring(playerID) .. " turn=" .. tostring(currentTurn) .. " level=" .. tostring(levelLabel) .. " percent=" .. tostring(percent) .. " yield=" .. tostring(cultureYield) .. " penalty=" .. tostring(penalty) .. " yieldMethod=" .. tostring(cultureMethod) .. " applied=" .. tostring(okCulture) .. " method=" .. tostring(cultureChangeMethod))
    else
        IAEA_SetGameProperty(IAEA_LastCulturePenaltyKey(playerID), 0)
        IAEA_Log("NUCLEAR_ISOLATION_CULTURE_PENALTY_SKIPPED player=" .. tostring(playerID) .. " turn=" .. tostring(currentTurn) .. " level=" .. tostring(levelLabel) .. " yield=" .. tostring(cultureYield) .. " reason=" .. tostring(cultureMethod))
    end
end

local function IAEA_ApplyDiplomaticFavorPenalty(playerID, currentTurn, amount, levelLabel)
    amount = tonumber(amount) or 0
    if amount <= 0 then
        return
    end

    local okFavor, favorMethod, favorBefore, favorAfter = IAEA_ChangeDiplomaticFavor(playerID, -amount)
    IAEA_SetGameProperty(IAEA_LastDiplomaticFavorPenaltyKey(playerID), amount)
    IAEA_Log("NUCLEAR_DIPLO_FAVOR_PENALTY player=" .. tostring(playerID) .. " turn=" .. tostring(currentTurn) .. " level=" .. tostring(levelLabel) .. " amount=" .. tostring(amount) .. " applied=" .. tostring(okFavor) .. " method=" .. tostring(favorMethod) .. " before=" .. tostring(favorBefore) .. " after=" .. tostring(favorAfter))
end

local function IAEA_DebugFormulaSelfTest()
    if DEBUG_FORCE_SANCTIONS_AFTER_CRISIS_END ~= true then
        return
    end

    local done = IAEA_GetGameProperty("IAEA_DEBUG_FORMULA_SELFTEST_DONE")
    if done == true or done == 1 or done == "1" then
        return
    end

    IAEA_SetGameProperty("IAEA_DEBUG_FORMULA_SELFTEST_DONE", 1)

    IAEA_Log("NUCLEAR_FORMULA_TEST nuclear=5 thermo=0 bonus=" .. tostring(IAEA_GetNuclearInfluenceBonus(5, 0)))
    IAEA_Log("NUCLEAR_FORMULA_TEST nuclear=2 thermo=3 bonus=" .. tostring(IAEA_GetNuclearInfluenceBonus(2, 3)))
end

local function IAEA_CheckNuclearSanctions()
    IAEA_DebugFormulaSelfTest()

    local currentTurn = IAEA_GetCurrentTurn()

    for _, playerID in ipairs(IAEA_GetAliveMajorPlayers()) do
        local nuclear, thermo, total = IAEA_GetNuclearStockpile(playerID)
        IAEA_UpdateEconomicBreakdown(playerID, nuclear, thermo)
        local stockpileString = tostring(nuclear) .. "/" .. tostring(thermo)
        local oldStockpile = IAEA_GetGameProperty(IAEA_StockpileKey(playerID))
        local oldNuclear, oldThermo, oldTotal = IAEA_ParseStockpileString(oldStockpile)

        if oldTotal ~= nil and oldTotal > total then
            local decreaseReason = "stockpile_decrease_nuclear old=" .. tostring(oldNuclear) .. "/" .. tostring(oldThermo) .. " new=" .. tostring(nuclear) .. "/" .. tostring(thermo)
            if oldThermo ~= nil and oldThermo > thermo then
                decreaseReason = "stockpile_decrease_thermonuclear old=" .. tostring(oldNuclear) .. "/" .. tostring(oldThermo) .. " new=" .. tostring(nuclear) .. "/" .. tostring(thermo)
            end
            IAEA_MarkNuclearUse(playerID, decreaseReason)
        end

        if oldStockpile ~= stockpileString then
            IAEA_SetGameProperty(IAEA_StockpileKey(playerID), stockpileString)
            IAEA_Log("NUCLEAR_STOCKPILE player=" .. tostring(playerID) .. " name=" .. IAEA_GetPlayerName(playerID) .. " nuclear=" .. tostring(nuclear) .. " thermo=" .. tostring(thermo) .. " total=" .. tostring(total) .. " old=" .. tostring(oldStockpile))
        end

        local isolation = IAEA_PlayerHasNuclearIsolation(playerID)

        if total > 0 or isolation == true then
            local level = IAEA_LEVEL_NUCLEAR_SANCTIONS
            local goldPercent = IAEA_GOLD_SANCTION_LEVEL4
            local levelLabel = "level4_nuclear"

            if thermo > 0 then
                level = IAEA_LEVEL_THERMONUCLEAR_SANCTIONS
                goldPercent = IAEA_GOLD_SANCTION_LEVEL5
                levelLabel = "level5_thermonuclear"
            end

            if isolation == true then
                level = IAEA_LEVEL_TOTAL_ISOLATION
                goldPercent, levelLabel = IAEA_GetLevel6GoldSanctionPercent(playerID)
            end

            IAEA_SetPlayerLevel(playerID, level, levelLabel)

            if total > 0 then
                local armedKey = "IAEA_NUCLEAR_SANCTIONS_ARMED_" .. tostring(playerID)
                local armed = IAEA_GetGameProperty(armedKey)

                if armed ~= true and armed ~= 1 and armed ~= "1" then
                    IAEA_SetGameProperty(armedKey, 1)
                    IAEA_Log("NUCLEAR_SANCTIONS_ARMED player=" .. tostring(playerID) .. " name=" .. IAEA_GetPlayerName(playerID) .. " nuclear=" .. tostring(nuclear) .. " thermo=" .. tostring(thermo))

                    local firstWeaponAnnouncement = IAEA_GetGameProperty("IAEA_FIRST_NUCLEAR_WEAPON_ANNOUNCED")
                    if firstWeaponAnnouncement ~= true and firstWeaponAnnouncement ~= 1 and firstWeaponAnnouncement ~= "1" then
                        IAEA_SetGameProperty("IAEA_FIRST_NUCLEAR_WEAPON_ANNOUNCED", 1)
                        IAEA_BroadcastNotification(
                            "☢ МАГАТЭ: мир меняется",
                            "Мир меняется: цивилизация " .. IAEA_GetPlayerName(playerID) .. " создала первое ядерное оружие. Против нее вводятся экономические санкции МАГАТЭ."
                        )
                        IAEA_Log("FIRST_NUCLEAR_WEAPON_WORLD_ANNOUNCEMENT player=" .. tostring(playerID))
                    else
                        IAEA_BroadcastNotification(
                            "☢ МАГАТЭ: ядерное оружие создано",
                            "Цивилизация " .. IAEA_GetPlayerName(playerID) .. " создала ядерное оружие. Против нее вводятся экономические санкции МАГАТЭ."
                        )
                        IAEA_Log("NUCLEAR_WEAPON_WORLD_ANNOUNCEMENT player=" .. tostring(playerID))
                    end
                end
            end

            if thermo > 0 then
                local thermoKey = "IAEA_THERMONUCLEAR_SANCTIONS_ARMED_" .. tostring(playerID)
                local thermoArmed = IAEA_GetGameProperty(thermoKey)

                if thermoArmed ~= true and thermoArmed ~= 1 and thermoArmed ~= "1" then
                    IAEA_SetGameProperty(thermoKey, 1)
                    IAEA_Log("THERMONUCLEAR_SANCTIONS_ARMED player=" .. tostring(playerID) .. " name=" .. IAEA_GetPlayerName(playerID) .. " nuclear=" .. tostring(nuclear) .. " thermo=" .. tostring(thermo))
                    IAEA_BroadcastNotification(
                        "☢ МАГАТЭ: термоядерная эскалация",
                        "Цивилизация " .. IAEA_GetPlayerName(playerID) .. " создала термоядерную боеголовку. Санкции МАГАТЭ усилены."
                    )
                end
            end

            local influenceBonus = IAEA_GetNuclearInfluenceBonus(nuclear, thermo)
            local influenceKey = "IAEA_NUCLEAR_INFLUENCE_BONUS_" .. tostring(playerID)
            local oldInfluenceBonus = tonumber(IAEA_GetGameProperty(influenceKey))
            IAEA_SetGameProperty(influenceKey, influenceBonus)

            local influenceLogTurnKey = "IAEA_NUCLEAR_INFLUENCE_LOG_TURN_" .. tostring(playerID)
            local lastInfluenceLogTurn = tonumber(IAEA_GetGameProperty(influenceLogTurnKey))

            if oldInfluenceBonus ~= influenceBonus or lastInfluenceLogTurn == nil or lastInfluenceLogTurn ~= currentTurn then
                IAEA_SetGameProperty(influenceLogTurnKey, currentTurn)
                IAEA_Log("NUCLEAR_INFLUENCE_TARGET player=" .. tostring(playerID) .. " turn=" .. tostring(currentTurn) .. " level=" .. tostring(level) .. " nuclear=" .. tostring(nuclear) .. " thermo=" .. tostring(thermo) .. " bonus=" .. tostring(influenceBonus) .. " isolation=" .. tostring(isolation))
            end

            local stateKey = "IAEA_LEVEL_STATE_TURN_" .. tostring(playerID)
            local lastStateTurn = tonumber(IAEA_GetGameProperty(stateKey))
            if lastStateTurn == nil or lastStateTurn ~= currentTurn then
                IAEA_SetGameProperty(stateKey, currentTurn)
                IAEA_Log("IAEA_STATE player=" .. tostring(playerID) .. " name=" .. IAEA_GetPlayerName(playerID) .. " turn=" .. tostring(currentTurn) .. " level=" .. tostring(level) .. " nuclear=" .. tostring(nuclear) .. " thermo=" .. tostring(thermo) .. " total=" .. tostring(total) .. " isolation=" .. tostring(isolation))
            end

            local lastSanctionTurn = tonumber(IAEA_GetGameProperty(IAEA_LastSanctionTurnKey(playerID)))
            if lastSanctionTurn == nil or lastSanctionTurn ~= currentTurn then
                IAEA_SetGameProperty(IAEA_LastSanctionTurnKey(playerID), currentTurn)

                IAEA_ApplyGoldSanction(playerID, currentTurn, goldPercent, levelLabel)

                if level == IAEA_LEVEL_THERMONUCLEAR_SANCTIONS then
                    IAEA_ApplyDiplomaticFavorPenalty(playerID, currentTurn, IAEA_DIPLO_FAVOR_PENALTY_LEVEL5, levelLabel)
                end

                if level == IAEA_LEVEL_TOTAL_ISOLATION then
                    IAEA_ApplySciencePenalty(playerID, currentTurn, IAEA_SCIENCE_SANCTION_LEVEL6, levelLabel)
                    IAEA_ApplyCulturePenalty(playerID, currentTurn, IAEA_CULTURE_SANCTION_LEVEL6, levelLabel)
                    IAEA_ApplyDiplomaticFavorPenalty(playerID, currentTurn, IAEA_DIPLO_FAVOR_PENALTY_LEVEL6, levelLabel)
                end

                if influenceBonus > 0 then
                    local okInfluenceApply, influenceApplyMethod, influenceBefore, influenceAfter, influenceKind = IAEA_ApplyNuclearInfluenceBonus(playerID, influenceBonus)
                    IAEA_SetGameProperty(IAEA_LastInfluenceBonusKey(playerID), influenceBonus)
                    IAEA_Log("NUCLEAR_INFLUENCE_APPLY player=" .. tostring(playerID) .. " turn=" .. tostring(currentTurn) .. " amount=" .. tostring(influenceBonus) .. " applied=" .. tostring(okInfluenceApply) .. " kind=" .. tostring(influenceKind) .. " method=" .. tostring(influenceApplyMethod) .. " before=" .. tostring(influenceBefore) .. " after=" .. tostring(influenceAfter))
                else
                    IAEA_SetGameProperty(IAEA_LastInfluenceBonusKey(playerID), 0)
                    IAEA_Log("NUCLEAR_INFLUENCE_APPLY_SKIPPED player=" .. tostring(playerID) .. " turn=" .. tostring(currentTurn) .. " reason=no_active_stockpile_bonus isolation=" .. tostring(isolation))
                end
            end
        end
    end
end


local function IAEA_UnpackArgs(args)
    if table ~= nil and table["unpack"] ~= nil then
        return table["unpack"](args)
    end

    if unpack ~= nil then
        return unpack(args)
    end

    return nil
end

local function IAEA_TryGlobalPeaceMethod(methodName, playerA, playerB)
    local managers = {}

    if DiplomacyManager ~= nil then table.insert(managers, { name = "DiplomacyManager", obj = DiplomacyManager }) end
    if GameDiplomacy ~= nil then table.insert(managers, { name = "GameDiplomacy", obj = GameDiplomacy }) end
    if Game ~= nil and Game.GetDiplomacy ~= nil then
        local okGameDiplo, gameDiplo = IAEA_SafeCall(Game.GetDiplomacy, Game)
        if okGameDiplo == true and gameDiplo ~= nil then
            table.insert(managers, { name = "Game.GetDiplomacy", obj = gameDiplo })
        end
    end

    for _, manager in ipairs(managers) do
        local fn = manager.obj[methodName]
        if fn ~= nil then
            local attempts = {
                { playerA, playerB },
                { playerB, playerA },
                { playerA, playerB, false },
                { playerB, playerA, false },
                { playerA, playerB, 0 },
                { playerB, playerA, 0 }
            }

            for _, args in ipairs(attempts) do
                local ok = pcall(fn, IAEA_UnpackArgs(args))
                IAEA_Log("CRISIS_PEACE_METHOD method=" .. manager.name .. "." .. tostring(methodName) .. " a=" .. tostring(playerA) .. " b=" .. tostring(playerB) .. " ok=" .. tostring(ok))
                if ok == true and not IAEA_IsAtWar(playerA, playerB) then
                    return true, manager.name .. "." .. tostring(methodName)
                end
            end
        end
    end

    return false, "no_global_method_" .. tostring(methodName)
end

local function IAEA_TryDiplomacyPeaceMethod(playerA, playerB, methodName)
    local diploA = IAEA_GetPlayerDiplomacy(playerA)
    local diploB = IAEA_GetPlayerDiplomacy(playerB)

    local objects = {
        { name = "A", player = playerA, other = playerB, obj = diploA },
        { name = "B", player = playerB, other = playerA, obj = diploB }
    }

    for _, item in ipairs(objects) do
        if item.obj ~= nil and item.obj[methodName] ~= nil then
            local fn = item.obj[methodName]
            local attempts = {
                { item.obj, item.other },
                { item.obj, item.other, false },
                { item.obj, item.other, 0 },
                { item.obj, item.player, item.other },
                { item.obj, item.player, item.other, false },
                { item.obj, item.player, item.other, 0 }
            }

            for _, args in ipairs(attempts) do
                local ok = pcall(fn, IAEA_UnpackArgs(args))
                IAEA_Log("CRISIS_PEACE_METHOD method=diplomacy" .. item.name .. "." .. tostring(methodName) .. " a=" .. tostring(playerA) .. " b=" .. tostring(playerB) .. " ok=" .. tostring(ok))
                if ok == true and not IAEA_IsAtWar(playerA, playerB) then
                    return true, "diplomacy" .. item.name .. "." .. tostring(methodName)
                end
            end
        end
    end

    return false, "no_diplomacy_method_" .. tostring(methodName)
end

local function IAEA_ForcePeaceHard(playerA, playerB, reason)
    if playerA == nil or playerB == nil or playerA == playerB then
        return false, "bad_players"
    end

    if not IAEA_IsAtWar(playerA, playerB) then
        IAEA_Log("CRISIS_FORCE_PEACE_ALREADY_PEACE a=" .. tostring(playerA) .. " b=" .. tostring(playerB) .. " reason=" .. tostring(reason))
        return true, "already_peace"
    end

    IAEA_Log("CRISIS_FORCE_PEACE_START a=" .. tostring(playerA) .. " b=" .. tostring(playerB) .. " reason=" .. tostring(reason))

    -- First use the old known-safe peace path. It previously produced CRISIS_END_PEACE_CONFIRMED.
    local okOldA, oldResultA = pcall(IAEA_MakePeace, playerA, playerB)
    IAEA_Log("CRISIS_PEACE_METHOD method=IAEA_MakePeace_AB a=" .. tostring(playerA) .. " b=" .. tostring(playerB) .. " ok=" .. tostring(okOldA) .. " result=" .. tostring(oldResultA))
    if okOldA == true and not IAEA_IsAtWar(playerA, playerB) then
        IAEA_Log("CRISIS_FORCE_PEACE_CONFIRMED a=" .. tostring(playerA) .. " b=" .. tostring(playerB) .. " method=IAEA_MakePeace_AB reason=" .. tostring(reason))
        return true, "IAEA_MakePeace_AB"
    end

    local okOldB, oldResultB = pcall(IAEA_MakePeace, playerB, playerA)
    IAEA_Log("CRISIS_PEACE_METHOD method=IAEA_MakePeace_BA a=" .. tostring(playerA) .. " b=" .. tostring(playerB) .. " ok=" .. tostring(okOldB) .. " result=" .. tostring(oldResultB))
    if okOldB == true and not IAEA_IsAtWar(playerA, playerB) then
        IAEA_Log("CRISIS_FORCE_PEACE_CONFIRMED a=" .. tostring(playerA) .. " b=" .. tostring(playerB) .. " method=IAEA_MakePeace_BA reason=" .. tostring(reason))
        return true, "IAEA_MakePeace_BA"
    end

    local diplomacyMethods = {
        "MakePeaceWith",
        "MakePeace",
        "EndWarWith",
        "EndWar",
        "ForcePeaceWith",
        "ForcePeace",
        "SetPeaceWith",
        "SetPeace",
        "SetAtWarWith",
        "SetAtWar",
        "SetHasWarWith",
        "ChangeWarState",
        "SetWarState"
    }

    for _, methodName in ipairs(diplomacyMethods) do
        local ok, method = IAEA_TryDiplomacyPeaceMethod(playerA, playerB, methodName)
        if ok == true then
            IAEA_Log("CRISIS_FORCE_PEACE_CONFIRMED a=" .. tostring(playerA) .. " b=" .. tostring(playerB) .. " method=" .. tostring(method) .. " reason=" .. tostring(reason))
            return true, method
        end
    end

    local globalMethods = {
        "MakePeace",
        "MakePeaceWith",
        "EndWar",
        "EndWarWith",
        "ForcePeace",
        "ForcePeaceWith",
        "SetPeace",
        "SetPeaceWith",
        "SetAtWar",
        "SetAtWarWith",
        "SetHasWarWith",
        "ChangeWarState",
        "SetWarState"
    }

    for _, methodName in ipairs(globalMethods) do
        local ok, method = IAEA_TryGlobalPeaceMethod(methodName, playerA, playerB)
        if ok == true then
            IAEA_Log("CRISIS_FORCE_PEACE_CONFIRMED a=" .. tostring(playerA) .. " b=" .. tostring(playerB) .. " method=" .. tostring(method) .. " reason=" .. tostring(reason))
            return true, method
        end
    end

    if IAEA_IsAtWar(playerA, playerB) then
        IAEA_Log("CRISIS_FORCE_PEACE_FAILED_STILL_AT_WAR a=" .. tostring(playerA) .. " b=" .. tostring(playerB) .. " reason=" .. tostring(reason))
        return false, "still_at_war"
    end

    IAEA_Log("CRISIS_FORCE_PEACE_CONFIRMED_LATE a=" .. tostring(playerA) .. " b=" .. tostring(playerB) .. " reason=" .. tostring(reason))
    return true, "late_confirmed"
end

local function IAEA_SetCrisisEndingState(targetID, reason)
    local currentTurn = IAEA_GetCurrentTurn()

    IAEA_SetGameProperty("IAEA_NUCLEAR_CRISIS_ACTIVE", 0)
    IAEA_SetGameProperty("IAEA_NUCLEAR_CRISIS_ENDING", 1)
    IAEA_SetGameProperty("IAEA_NUCLEAR_CRISIS_END_REASON", tostring(reason))
    IAEA_SetGameProperty("IAEA_NUCLEAR_CRISIS_PEACE_FORCE_UNTIL_TURN", currentTurn + 25)
    IAEA_SetGameProperty("IAEA_CRISIS_PRESSURE_DISABLED", 1)

    if targetID ~= nil then
        IAEA_SetGameProperty("IAEA_NUCLEAR_CRISIS_TARGET", targetID)
    end

    IAEA_Log("CRISIS_ENDING_STATE target=" .. tostring(targetID) .. " turn=" .. tostring(currentTurn) .. " forceUntil=" .. tostring(currentTurn + 12) .. " reason=" .. tostring(reason))
end

local function IAEA_CollectWarEnemiesOfTarget(targetID)
    local enemies = {}

    for _, playerID in ipairs(IAEA_GetAliveMajorPlayers()) do
        if playerID ~= targetID and IAEA_IsAtWar(playerID, targetID) then
            table.insert(enemies, playerID)
        end
    end

    return enemies
end

local function IAEA_ForcePeaceForAllTargetWars(targetID, reason)
    if targetID == nil then
        return true, 0, 0
    end

    local enemies = IAEA_CollectWarEnemiesOfTarget(targetID)
    local total = #enemies
    local pending = 0

    IAEA_Log("CRISIS_FORCE_PEACE_SCAN target=" .. tostring(targetID) .. " enemies=" .. tostring(total) .. " reason=" .. tostring(reason))

    for _, enemyID in ipairs(enemies) do
        local runtimeOk, ok, method = pcall(IAEA_ForcePeaceHard, enemyID, targetID, reason)
        if runtimeOk ~= true then
            method = "runtime_failed:" .. tostring(ok)
            ok = false
            IAEA_Log("CRISIS_FORCE_PEACE_RUNTIME_FAILED participant=" .. tostring(enemyID) .. " target=" .. tostring(targetID) .. " error=" .. tostring(method) .. " reason=" .. tostring(reason))
        end

        if ok == true and not IAEA_IsAtWar(enemyID, targetID) then
            IAEA_Log("CRISIS_END_PEACE_CONFIRMED participant=" .. tostring(enemyID) .. " target=" .. tostring(targetID) .. " method=" .. tostring(method) .. " reason=" .. tostring(reason))
        else
            pending = pending + 1
            IAEA_Log("CRISIS_END_PEACE_PENDING participant=" .. tostring(enemyID) .. " target=" .. tostring(targetID) .. " method=" .. tostring(method) .. " reason=" .. tostring(reason))
        end
    end

    return pending == 0, total, pending
end


local function IAEA_TryPeaceBoth(playerA, playerB)
    local runtimeOk, ok, method = pcall(IAEA_ForcePeaceHard, playerA, playerB, "try_peace_both")
    if runtimeOk == true and ok == true then
        return true
    end

    IAEA_Log("CRISIS_PEACE_STILL_AT_WAR a=" .. tostring(playerA) .. " b=" .. tostring(playerB) .. " runtimeOk=" .. tostring(runtimeOk) .. " method=" .. tostring(method))
    return false
end

local function IAEA_CrisisPeaceRetry()
    local ending = IAEA_GetGameProperty("IAEA_NUCLEAR_CRISIS_ENDING")
    local forceUntil = tonumber(IAEA_GetGameProperty("IAEA_NUCLEAR_CRISIS_PEACE_FORCE_UNTIL_TURN"))
    local currentTurn = IAEA_GetCurrentTurn()

    -- Peace retry is allowed only after the crisis is ending/ended.
    -- It must NOT fire during active crisis, otherwise the coalition war gets cancelled immediately.
    if ending ~= true and ending ~= 1 and ending ~= "1" then
        if forceUntil == nil or currentTurn > forceUntil then
            return
        end
    end

    local targetID = tonumber(IAEA_GetGameProperty("IAEA_NUCLEAR_CRISIS_TARGET"))
    if targetID == nil then
        IAEA_SetGameProperty("IAEA_NUCLEAR_CRISIS_ACTIVE", 0)
        IAEA_SetGameProperty("IAEA_NUCLEAR_CRISIS_ENDING", 0)
        IAEA_SetGameProperty("IAEA_NUCLEAR_CRISIS_ENDED", 1)
        return
    end

    local lastRetry = tonumber(IAEA_GetGameProperty("IAEA_NUCLEAR_CRISIS_PEACE_RETRY_TURN"))
    if lastRetry ~= nil and lastRetry == currentTurn then
        return
    end

    IAEA_SetGameProperty("IAEA_NUCLEAR_CRISIS_PEACE_RETRY_TURN", currentTurn)

    local ok, total, pending = IAEA_ForcePeaceForAllTargetWars(targetID, "crisis_peace_retry")

    for _, playerID in ipairs(IAEA_GetAliveMajorPlayers()) do
        if playerID ~= targetID then
            local participant = IAEA_GetGameProperty("IAEA_CRISIS_PARTICIPANT_" .. tostring(playerID))
            if participant == true or participant == 1 or participant == "1" then
                if not IAEA_IsAtWar(playerID, targetID) then
                    IAEA_Log("CRISIS_END_PEACE_CONFIRMED participant=" .. tostring(playerID) .. " target=" .. tostring(targetID) .. " already_peace=true turn=" .. tostring(currentTurn))
                end
            end
        end
    end

    if ok == true then
        IAEA_SetGameProperty("IAEA_NUCLEAR_CRISIS_ACTIVE", 0)
        IAEA_SetGameProperty("IAEA_NUCLEAR_CRISIS_ENDING", 0)
        IAEA_SetGameProperty("IAEA_NUCLEAR_CRISIS_ENDED", 1)
        IAEA_SetGameProperty("IAEA_CRISIS_PRESSURE_DISABLED", 1)
        IAEA_Log("CRISIS_FULLY_ENDED target=" .. tostring(targetID) .. " turn=" .. tostring(currentTurn) .. " warsChecked=" .. tostring(total))
        for _, checkID in ipairs(IAEA_GetAliveMajorPlayers()) do
            if checkID ~= targetID then
                IAEA_Log("CRISIS_FINAL_WAR_CHECK player=" .. tostring(checkID) .. " target=" .. tostring(targetID) .. " atWar=" .. tostring(IAEA_IsAtWar(checkID, targetID)))
            end
        end
    else
        IAEA_SetGameProperty("IAEA_NUCLEAR_CRISIS_ACTIVE", 0)
        IAEA_SetGameProperty("IAEA_NUCLEAR_CRISIS_ENDING", 1)
        IAEA_SetGameProperty("IAEA_CRISIS_PRESSURE_DISABLED", 1)
        IAEA_Log("CRISIS_PEACE_RETRY_PENDING target=" .. tostring(targetID) .. " turn=" .. tostring(currentTurn) .. " warsChecked=" .. tostring(total) .. " pending=" .. tostring(pending))
    end
end

local function IAEA_EndNuclearCrisis(reason)
    local targetID = tonumber(IAEA_GetGameProperty("IAEA_NUCLEAR_CRISIS_TARGET"))
    local active = IAEA_GetGameProperty("IAEA_NUCLEAR_CRISIS_ACTIVE")
    local ending = IAEA_GetGameProperty("IAEA_NUCLEAR_CRISIS_ENDING")

    if targetID == nil then
        IAEA_Log("CRISIS_END_FAILED no_target reason=" .. tostring(reason))
        IAEA_SetGameProperty("IAEA_NUCLEAR_CRISIS_ACTIVE", 0)
        IAEA_SetGameProperty("IAEA_NUCLEAR_CRISIS_ENDING", 0)
        IAEA_SetGameProperty("IAEA_NUCLEAR_CRISIS_ENDED", 1)
        return false
    end

    if active ~= true and active ~= 1 and active ~= "1" and ending ~= true and ending ~= 1 and ending ~= "1" then
        IAEA_SetCrisisEndingState(targetID, reason)
        IAEA_CrisisPeaceRetry()
        return false
    end

    IAEA_SetCrisisEndingState(targetID, reason)

    IAEA_Log("CRISIS_END target=" .. tostring(targetID) .. " reason=" .. tostring(reason))

    IAEA_DebugForceSanctionsForPlayer(targetID, reason)
    IAEA_CheckNuclearSanctions()

    IAEA_BroadcastNotification(
        "☢ МАГАТЭ: кризис завершен",
        "Антиядерный чрезвычайный кризис завершается. Причина: " .. tostring(reason)
    )

    IAEA_ForcePeaceForAllTargetWars(targetID, "crisis_end_immediate")
    IAEA_CrisisPeaceRetry()
    return true
end

local function IAEA_EndCrisisIfWeaponExists()
    local active = IAEA_GetGameProperty("IAEA_NUCLEAR_CRISIS_ACTIVE")
    if active ~= true and active ~= 1 and active ~= "1" then
        IAEA_CrisisPeaceRetry()
        return
    end

    local targetID = tonumber(IAEA_GetGameProperty("IAEA_NUCLEAR_CRISIS_TARGET"))
    if targetID == nil then
        return
    end

    if IAEA_TargetHasNuclearWeapon(targetID) then
        IAEA_EndNuclearCrisis("weapon_exists")
        return
    end

    if DEBUG_FORCE_CRISIS_END_AFTER_TURNS == true then
        local startTurn = tonumber(IAEA_GetGameProperty("IAEA_NUCLEAR_CRISIS_START_TURN"))
        local currentTurn = IAEA_GetCurrentTurn()

        if startTurn ~= nil and currentTurn >= startTurn + DEBUG_CRISIS_END_DELAY_TURNS then
            IAEA_Log("DEBUG_FORCE_CRISIS_END firing target=" .. tostring(targetID) .. " startTurn=" .. tostring(startTurn) .. " currentTurn=" .. tostring(currentTurn) .. " delay=" .. tostring(DEBUG_CRISIS_END_DELAY_TURNS))
            IAEA_EndNuclearCrisis("debug_fake_weapon_exists")
            return
        end
    end
end

local function IAEA_StartNuclearCrisis(targetID, projectType, cityName)
    local already = IAEA_GetGameProperty("IAEA_FIRST_NUCLEAR_CRISIS_TRIGGERED")
    if already == true or already == 1 or already == "1" then
        IAEA_Log("CRISIS_IGNORED already_triggered target=" .. tostring(targetID))
        return
    end

    if not IAEA_PlayerHasCity(targetID) then
        IAEA_Log("CRISIS_DELAY_NO_CITY target=" .. tostring(targetID))
        return
    end

    IAEA_SetGameProperty("IAEA_FIRST_NUCLEAR_CRISIS_TRIGGERED", 1)
    IAEA_SetGameProperty("IAEA_NUCLEAR_CRISIS_ACTIVE", 1)
    IAEA_SetGameProperty("IAEA_NUCLEAR_CRISIS_ENDING", 0)
    IAEA_SetGameProperty("IAEA_NUCLEAR_CRISIS_ENDED", 0)
    IAEA_SetGameProperty("IAEA_CRISIS_PRESSURE_DISABLED", 0)
    IAEA_SetGameProperty("IAEA_NUCLEAR_CRISIS_TARGET", targetID)

    local crisisStartTurn = IAEA_GetCurrentTurn()
    IAEA_SetGameProperty("IAEA_NUCLEAR_CRISIS_START_TURN", crisisStartTurn)

    local crisisCity = IAEA_GetFirstCity(targetID)
    local crisisX, crisisY = IAEA_GetCityXY(crisisCity)
    if crisisX ~= nil and crisisY ~= nil then
        IAEA_SetGameProperty("IAEA_NUCLEAR_CRISIS_TARGET_CITY_X", crisisX)
        IAEA_SetGameProperty("IAEA_NUCLEAR_CRISIS_TARGET_CITY_Y", crisisY)
    end

    IAEA_Log("CRISIS_START_TURN target=" .. tostring(targetID) .. " turn=" .. tostring(crisisStartTurn))


    for _, playerID in ipairs(IAEA_GetAliveMajorPlayers()) do
        IAEA_SetGameProperty("IAEA_CRISIS_PARTICIPANT_" .. tostring(playerID), 0)
    end

    local targetName = IAEA_GetPlayerName(targetID)
    IAEA_Log("CRISIS_START target=" .. tostring(targetID) .. " project=" .. tostring(projectType) .. " city=" .. tostring(cityName) .. " name=" .. targetName)
    IAEA_SetPlayerLevel(targetID, IAEA_LEVEL_WEAPON_CRISIS, "weapon_project_crisis")

    IAEA_BroadcastNotification(
        "☢ МАГАТЭ: мировой кризис",
        "Цивилизация " .. targetName .. " начала производство ядерного оружия. Старые войны будут остановлены, формируется чрезвычайная коалиция."
    )

    IAEA_StopAllExistingWars()

    for _, playerID in ipairs(IAEA_GetAliveMajorPlayers()) do
        if playerID ~= targetID then
            if IAEA_IsMilitaryAlliance(playerID, targetID) then
                IAEA_Log("CRISIS_SKIP_MILITARY_ALLY player=" .. tostring(playerID) .. " target=" .. tostring(targetID))
            else
                local warOk = IAEA_DeclareWar(playerID, targetID)
                if warOk == true and IAEA_IsAtWar(playerID, targetID) then
                    IAEA_SetGameProperty("IAEA_CRISIS_PARTICIPANT_" .. tostring(playerID), 1)
                    local spawnOk = IAEA_SpawnCrisisTank(playerID, targetID)
                    if spawnOk ~= true then
                        IAEA_Log("CRISIS_INITIAL_TANK_FAILED player=" .. tostring(playerID) .. " target=" .. tostring(targetID))
                    end
                else
                    IAEA_SetGameProperty("IAEA_CRISIS_PARTICIPANT_" .. tostring(playerID), 0)
                    IAEA_Log("CRISIS_SKIP_NO_WAR player=" .. tostring(playerID) .. " target=" .. tostring(targetID))
                end
            end
        end
    end
end

local function IAEA_AnnounceProjectStart(playerID, projectType, cityName)
    local playerName = IAEA_GetPlayerName(playerID)
    local projectName = IAEA_GetProjectDisplayName(projectType)

    if projectType == PROJECT_BUILD_NUCLEAR or projectType == PROJECT_BUILD_THERMO then
        IAEA_Log("NUCLEAR_WEAPON_PROJECT_STARTED target=" .. tostring(playerID) .. " project=" .. tostring(projectType) .. " city=" .. tostring(cityName) .. " name=" .. playerName)
        IAEA_SetPlayerLevel(playerID, IAEA_LEVEL_WEAPON_CRISIS, "weapon_project_started:" .. tostring(projectType))

        IAEA_BroadcastNotification(
            "☢ МАГАТЭ: разработка ядерного оружия",
            "Цивилизация " .. playerName .. " начала разработку ядерного оружия в городе " .. tostring(cityName) .. ". Мировой кризис начинается."
        )

        local targetSent = IAEA_SendNotificationToPlayer(
            playerID,
            "☢ МАГАТЭ: будущие санкции",
            "С момента создания Вами ядерной боеголовки будут введены санкции против Вас."
        )

        IAEA_Log("WEAPON_TARGET_SANCTION_WARNING player=" .. tostring(playerID) .. " project=" .. tostring(projectType) .. " sent=" .. tostring(targetSent))

        IAEA_StartNuclearCrisis(playerID, projectType, cityName)
        return
    end

    IAEA_Log("NUCLEAR_PROJECT_STARTED target=" .. tostring(playerID) .. " project=" .. tostring(projectType) .. " city=" .. tostring(cityName) .. " name=" .. playerName)
    IAEA_SetPlayerLevel(playerID, IAEA_LEVEL_PROJECT_WARNING, "nuclear_project_started:" .. tostring(projectType))
    IAEA_BroadcastNotification(
        "МАГАТЭ: ядерный проект",
        "Цивилизация " .. playerName .. " начала проект " .. projectName .. " в городе " .. tostring(cityName) .. ". Дипломатическое напряжение растет."
    )
end

local function IAEA_CheckProjectStarts()
    for _, playerID in ipairs(IAEA_GetAliveMajorPlayers()) do
        local cities = IAEA_GetCities(playerID)
        if cities ~= nil and cities.Members ~= nil then
            for _, city in cities:Members() do
                local projectType = IAEA_GetCurrentProjectTypeFromCity(city)

                if projectType ~= nil and IMPORTANT_PROJECTS[projectType] == true then
                    local cityID = IAEA_GetCityID(city)
                    local key = "IAEA_PROJECT_STARTED_" .. tostring(playerID) .. "_" .. tostring(cityID) .. "_" .. tostring(projectType)
                    local already = IAEA_GetGameProperty(key)

                    if already ~= true and already ~= 1 and already ~= "1" then
                        IAEA_SetGameProperty(key, 1)
                        IAEA_AnnounceProjectStart(playerID, projectType, IAEA_GetCityName(city))
                    end
                end
            end
        end
    end
end

local function IAEA_DebugForcedCrisis()
    if DEBUG_FORCE_CRISIS_ON_LOAD ~= true then return end

    local key = "IAEA_STAGE4G_DEBUG_CRISIS_DONE"
    local already = IAEA_GetGameProperty(key)
    if already == true or already == 1 or already == "1" then return end

    local targetID = IAEA_GetLocalPlayer()

    if not IAEA_PlayerHasCity(targetID) then
        IAEA_Log("DEBUG_FORCE_CRISIS_WAIT_CITY target=" .. tostring(targetID))
        return
    end

    IAEA_SetGameProperty(key, 1)

    local targetCity = IAEA_GetFirstCity(targetID)
    local cityName = IAEA_GetCityName(targetCity)

    IAEA_Log("DEBUG_FORCE_CRISIS firing target=" .. tostring(targetID) .. " city=" .. tostring(cityName))
    IAEA_StartNuclearCrisis(targetID, PROJECT_BUILD_NUCLEAR, cityName)
end


local function IAEA_GetUnitIndex(unitType)
    if GameInfo ~= nil and GameInfo.Units ~= nil and GameInfo.Units[unitType] ~= nil then
        return GameInfo.Units[unitType].Index
    end
    return nil
end

local function IAEA_GetPlayerUnits(playerID)
    local player = Players[playerID]
    if player == nil or player.GetUnits == nil then
        return nil
    end

    local ok, units = IAEA_SafeCall(player.GetUnits, player)
    if ok then
        return units
    end

    return nil
end

local function IAEA_GetUnitType(unit)
    if unit == nil then
        return nil
    end

    if unit.GetType ~= nil then
        local ok, value = IAEA_SafeCall(unit.GetType, unit)
        if ok then
            return value
        end
    end

    if unit.GetUnitType ~= nil then
        local ok2, value2 = IAEA_SafeCall(unit.GetUnitType, unit)
        if ok2 then
            return value2
        end
    end

    return nil
end

local function IAEA_GetUnitXY(unit)
    if unit == nil then
        return nil, nil
    end

    local x = nil
    local y = nil

    if unit.GetX ~= nil then
        local okX, valueX = IAEA_SafeCall(unit.GetX, unit)
        if okX then x = valueX end
    end

    if unit.GetY ~= nil then
        local okY, valueY = IAEA_SafeCall(unit.GetY, unit)
        if okY then y = valueY end
    end

    return x, y
end

local function IAEA_Distance(x1, y1, x2, y2)
    if Map ~= nil and Map.GetPlotDistance ~= nil then
        local ok, dist = IAEA_SafeCall(Map.GetPlotDistance, x1, y1, x2, y2)
        if ok and dist ~= nil and tonumber(dist) ~= nil then
            return tonumber(dist)
        end
    end

    local dx = math.abs(tonumber(x1) - tonumber(x2))
    local dy = math.abs(tonumber(y1) - tonumber(y2))
    if dx > dy then return dx end
    return dy
end

local function IAEA_GetCrisisTargetXY(targetID)
    local propX = IAEA_GetGameProperty("IAEA_NUCLEAR_CRISIS_TARGET_CITY_X")
    local propY = IAEA_GetGameProperty("IAEA_NUCLEAR_CRISIS_TARGET_CITY_Y")

    if propX ~= nil and propY ~= nil and tonumber(propX) ~= nil and tonumber(propY) ~= nil then
        return tonumber(propX), tonumber(propY)
    end

    local city = IAEA_GetFirstCity(targetID)
    return IAEA_GetCityXY(city)
end

local function IAEA_PlayerHasTankNearTarget(playerID, targetID)
    local targetX, targetY = IAEA_GetCrisisTargetXY(targetID)
    if targetX == nil or targetY == nil then
        return false
    end

    local units = IAEA_GetPlayerUnits(playerID)
    if units == nil or units.Members == nil then
        return false
    end

    local tankIndex = IAEA_GetUnitIndex(UNIT_CRISIS_TANK)

    for _, unit in units:Members() do
        local unitType = IAEA_GetUnitType(unit)

        if unitType == UNIT_CRISIS_TANK or unitType == tankIndex then
            local ux, uy = IAEA_GetUnitXY(unit)
            if ux ~= nil and uy ~= nil then
                local dist = IAEA_Distance(ux, uy, targetX, targetY)
                if dist <= CRISIS_PRESSURE_RADIUS then
                    return true
                end
            end
        end
    end

    return false
end

local function IAEA_LastPressureTurnKey(playerID, targetID)
    return "IAEA_CRISIS_LAST_PRESSURE_TURN_" .. tostring(playerID) .. "_VS_" .. tostring(targetID)
end

local function IAEA_LastRedeclareTurnKey(playerID, targetID)
    return "IAEA_CRISIS_LAST_REDECLARE_TURN_" .. tostring(playerID) .. "_VS_" .. tostring(targetID)
end

local function IAEA_ControlledCrisisPressure()
    local pressureDisabled = IAEA_GetGameProperty("IAEA_CRISIS_PRESSURE_DISABLED")
    if pressureDisabled == true or pressureDisabled == 1 or pressureDisabled == "1" then
        return
    end

    local ending = IAEA_GetGameProperty("IAEA_NUCLEAR_CRISIS_ENDING")
    if ending == true or ending == 1 or ending == "1" then
        return
    end

    local ended = IAEA_GetGameProperty("IAEA_NUCLEAR_CRISIS_ENDED")
    if ended == true or ended == 1 or ended == "1" then
        return
    end

    local active = IAEA_GetGameProperty("IAEA_NUCLEAR_CRISIS_ACTIVE")
    if active ~= true and active ~= 1 and active ~= "1" then
        return
    end

    local targetID = tonumber(IAEA_GetGameProperty("IAEA_NUCLEAR_CRISIS_TARGET"))
    if targetID == nil then
        return
    end

    local currentTurn = IAEA_GetCurrentTurn()
    local globalKey = "IAEA_CRISIS_PRESSURE_GLOBAL_TURN"
    local lastGlobalTurn = tonumber(IAEA_GetGameProperty(globalKey))

    if lastGlobalTurn ~= nil and lastGlobalTurn == currentTurn then
        return
    end

    IAEA_SetGameProperty(globalKey, currentTurn)
    IAEA_Log("CRISIS_PRESSURE_TICK target=" .. tostring(targetID) .. " turn=" .. tostring(currentTurn))

    for _, playerID in ipairs(IAEA_GetAliveMajorPlayers()) do
        if playerID ~= targetID then
            local participant = IAEA_GetGameProperty("IAEA_CRISIS_PARTICIPANT_" .. tostring(playerID))
            if participant == true or participant == 1 or participant == "1" then
                if not IAEA_IsAtWar(playerID, targetID) then
                    local redeclareKey = IAEA_LastRedeclareTurnKey(playerID, targetID)
                    local lastRedeclareTurn = tonumber(IAEA_GetGameProperty(redeclareKey))

                    if lastRedeclareTurn == nil or currentTurn >= lastRedeclareTurn + CRISIS_REDECLARE_COOLDOWN_TURNS then
                        IAEA_SetGameProperty(redeclareKey, currentTurn)
                        IAEA_Log("CRISIS_REDECLARE_NEEDED participant=" .. tostring(playerID) .. " target=" .. tostring(targetID) .. " turn=" .. tostring(currentTurn))
                        IAEA_DeclareWar(playerID, targetID)

                        if IAEA_IsAtWar(playerID, targetID) then
                            IAEA_Log("CRISIS_REDECLARE_CONFIRMED participant=" .. tostring(playerID) .. " target=" .. tostring(targetID))
                        else
                            IAEA_Log("CRISIS_REDECLARE_FAILED participant=" .. tostring(playerID) .. " target=" .. tostring(targetID))
                        end
                    end
                else
                    local hasTankNear = IAEA_PlayerHasTankNearTarget(playerID, targetID)
                    local count = IAEA_GetCrisisTankCount(playerID, targetID)

                    if hasTankNear ~= true and count < CRISIS_MAX_TANKS_PER_PLAYER then
                        local pressureKey = IAEA_LastPressureTurnKey(playerID, targetID)
                        local lastPressureTurn = tonumber(IAEA_GetGameProperty(pressureKey))

                        if lastPressureTurn == nil or currentTurn >= lastPressureTurn + CRISIS_PRESSURE_COOLDOWN_TURNS then
                            IAEA_SetGameProperty(pressureKey, currentTurn)
                            IAEA_Log("CRISIS_PRESSURE_REINFORCE participant=" .. tostring(playerID) .. " target=" .. tostring(targetID) .. " count=" .. tostring(count) .. " turn=" .. tostring(currentTurn))
                            IAEA_SpawnCrisisTank(playerID, targetID)
                        end
                    end
                end
            end
        end
    end
end

local function IAEA_DebugGetTargetPlayer()
    local localPlayerID = nil

    if Game ~= nil and Game.GetLocalPlayer ~= nil then
        local okLocal, valueLocal = IAEA_SafeCall(Game.GetLocalPlayer)
        if okLocal and valueLocal ~= nil and Players[valueLocal] ~= nil and IAEA_PlayerHasCity(valueLocal) then
            localPlayerID = valueLocal
        end
    end

    if localPlayerID ~= nil then
        return localPlayerID
    end

    for _, playerID in ipairs(IAEA_GetAliveMajorPlayers()) do
        if Players[playerID] ~= nil and IAEA_PlayerHasCity(playerID) then
            return playerID
        end
    end

    return 0
end

local function IAEA_DebugGetTargetCityName(playerID)
    local city = IAEA_GetFirstCity(playerID)
    if city ~= nil then
        return IAEA_GetCityName(city)
    end

    return "debug city"
end

local function IAEA_DebugFullTestSequence()
    if IAEA_DEBUG_FULL_TEST_MODE ~= true then
        return
    end

    local currentTurn = IAEA_GetCurrentTurn()
    local startTurn = tonumber(IAEA_GetGameProperty("IAEA_DEBUG_FULL_TEST_START_TURN"))

    if startTurn == nil then
        startTurn = currentTurn
        IAEA_SetGameProperty("IAEA_DEBUG_FULL_TEST_START_TURN", startTurn)
        IAEA_Log("IAEA_DEBUG_FULL_TEST_START turn=" .. tostring(startTurn))
    end

    local targetID = tonumber(IAEA_GetGameProperty("IAEA_DEBUG_FULL_TEST_TARGET"))
    if targetID == nil or Players[targetID] == nil then
        targetID = IAEA_DebugGetTargetPlayer()
        IAEA_SetGameProperty("IAEA_DEBUG_FULL_TEST_TARGET", targetID)
        IAEA_Log("IAEA_DEBUG_FULL_TEST_TARGET player=" .. tostring(targetID) .. " name=" .. IAEA_GetPlayerName(targetID))
    end

    if not IAEA_PlayerHasCity(targetID) then
        IAEA_Log("IAEA_DEBUG_FULL_TEST_WAITING_FOR_CITY target=" .. tostring(targetID) .. " turn=" .. tostring(currentTurn))
        return
    end

    local elapsed = currentTurn - startTurn
    local cityName = IAEA_DebugGetTargetCityName(targetID)

    local function DoStep(stepID, minTurn, callback)
        local key = "IAEA_DEBUG_FULL_TEST_STEP_" .. tostring(stepID)
        local done = IAEA_GetGameProperty(key)
        if IAEA_IsTruthy(done) then
            return false
        end

        if elapsed < minTurn then
            return false
        end

        IAEA_SetGameProperty(key, 1)
        IAEA_Log("IAEA_DEBUG_FULL_TEST_STEP step=" .. tostring(stepID) .. " elapsed=" .. tostring(elapsed) .. " target=" .. tostring(targetID))
        callback()
        return true
    end

    DoStep(1, 1, function()
        IAEA_AnnounceFissionSurveillance(targetID)
    end)

    DoStep(2, 2, function()
        IAEA_AnnounceProjectStart(targetID, PROJECT_MANHATTAN, cityName)
    end)

    DoStep(3, 3, function()
        IAEA_AnnounceProjectStart(targetID, PROJECT_IVY, cityName)
    end)

    DoStep(4, 4, function()
        IAEA_AnnounceProjectStart(targetID, PROJECT_BUILD_NUCLEAR, cityName)
    end)

    DoStep(5, 6, function()
        local okGrant, grantMethod = IAEA_ChangeRealWMDCount(targetID, "WMD_NUCLEAR_DEVICE", 1)
        if okGrant == true then
            IAEA_SetGameProperty("IAEA_DEBUG_FAKE_NUCLEAR_DEVICE_" .. tostring(targetID), 0)
            IAEA_Log("IAEA_DEBUG_REAL_NUCLEAR_GRANTED target=" .. tostring(targetID) .. " method=" .. tostring(grantMethod))
        else
            IAEA_SetGameProperty("IAEA_DEBUG_FAKE_NUCLEAR_DEVICE_" .. tostring(targetID), 1)
            IAEA_Log("IAEA_DEBUG_REAL_NUCLEAR_GRANT_FALLBACK_FAKE target=" .. tostring(targetID) .. " reason=" .. tostring(grantMethod))
        end
        IAEA_SetGameProperty("IAEA_DEBUG_FAKE_THERMONUCLEAR_DEVICE_" .. tostring(targetID), 0)
        IAEA_Log("IAEA_DEBUG_STOCKPILE_SET target=" .. tostring(targetID) .. " nuclear=1 thermo=0")
        IAEA_CheckNuclearSanctions()
        IAEA_EndCrisisIfWeaponExists()
    end)

    DoStep(6, 8, function()
        local okGrant, grantMethod = IAEA_ChangeRealWMDCount(targetID, "WMD_THERMONUCLEAR_DEVICE", 1)
        if okGrant == true then
            IAEA_SetGameProperty("IAEA_DEBUG_FAKE_THERMONUCLEAR_DEVICE_" .. tostring(targetID), 0)
            IAEA_Log("IAEA_DEBUG_REAL_THERMONUCLEAR_GRANTED target=" .. tostring(targetID) .. " method=" .. tostring(grantMethod))
        else
            IAEA_SetGameProperty("IAEA_DEBUG_FAKE_THERMONUCLEAR_DEVICE_" .. tostring(targetID), 1)
            IAEA_Log("IAEA_DEBUG_REAL_THERMONUCLEAR_GRANT_FALLBACK_FAKE target=" .. tostring(targetID) .. " reason=" .. tostring(grantMethod))
        end
        IAEA_Log("IAEA_DEBUG_STOCKPILE_SET target=" .. tostring(targetID) .. " nuclear=1 thermo=1")
        IAEA_CheckNuclearSanctions()
    end)

    DoStep(7, 10, function()
        local okRemove, removeMethod = IAEA_ChangeRealWMDCount(targetID, "WMD_NUCLEAR_DEVICE", -1)
        if okRemove == true then
            IAEA_SetGameProperty("IAEA_DEBUG_FAKE_NUCLEAR_DEVICE_" .. tostring(targetID), 0)
            IAEA_Log("IAEA_DEBUG_REAL_NUCLEAR_CONSUMED target=" .. tostring(targetID) .. " method=" .. tostring(removeMethod))
        else
            IAEA_SetGameProperty("IAEA_DEBUG_FAKE_NUCLEAR_DEVICE_" .. tostring(targetID), 0)
            IAEA_Log("IAEA_DEBUG_REAL_NUCLEAR_CONSUME_FALLBACK_FAKE target=" .. tostring(targetID) .. " reason=" .. tostring(removeMethod))
        end
        IAEA_MarkNuclearUse(targetID, "debug_full_test_nuclear")
        IAEA_Log("IAEA_DEBUG_FAKE_NUCLEAR_USE target=" .. tostring(targetID) .. " expectedGoldPercent=0.50")
        IAEA_CheckNuclearSanctions()
    end)

    DoStep(8, 12, function()
        local okRemove, removeMethod = IAEA_ChangeRealWMDCount(targetID, "WMD_THERMONUCLEAR_DEVICE", -1)
        if okRemove == true then
            IAEA_SetGameProperty("IAEA_DEBUG_FAKE_THERMONUCLEAR_DEVICE_" .. tostring(targetID), 0)
            IAEA_Log("IAEA_DEBUG_REAL_THERMONUCLEAR_CONSUMED target=" .. tostring(targetID) .. " method=" .. tostring(removeMethod))
        else
            IAEA_SetGameProperty("IAEA_DEBUG_FAKE_THERMONUCLEAR_DEVICE_" .. tostring(targetID), 0)
            IAEA_Log("IAEA_DEBUG_REAL_THERMONUCLEAR_CONSUME_FALLBACK_FAKE target=" .. tostring(targetID) .. " reason=" .. tostring(removeMethod))
        end
        IAEA_MarkNuclearUse(targetID, "debug_full_test_thermonuclear")
        IAEA_Log("IAEA_DEBUG_FAKE_THERMONUCLEAR_USE target=" .. tostring(targetID) .. " expectedGoldPercent=0.70")
        IAEA_CheckNuclearSanctions()
    end)

    local complete = IAEA_GetGameProperty("IAEA_DEBUG_FULL_TEST_COMPLETE")
    if not IAEA_IsTruthy(complete) and elapsed >= 12 then
        IAEA_SetGameProperty("IAEA_DEBUG_FULL_TEST_COMPLETE", 1)
        IAEA_Log("IAEA_DEBUG_FULL_TEST_COMPLETE target=" .. tostring(targetID) .. " turn=" .. tostring(currentTurn))
    end
end

local function IAEA_CheckAll()
    IAEA_DebugForcedCrisis()
    IAEA_CheckFissionResearch()
    IAEA_CheckProjectStarts()
    IAEA_DebugFullTestSequence()
    IAEA_CheckNuclearSanctions()
    IAEA_EndCrisisIfWeaponExists()
    IAEA_CrisisPeaceRetry()
    IAEA_ControlledCrisisPressure()
end

local function IAEA_OnProductionEvent(...)
    IAEA_CheckAll()
end

local function IAEA_OnNuclearUseEvent(...)
    local args = {...}
    local argText = ""

    for i, value in ipairs(args) do
        if i > 1 then argText = argText .. "," end
        argText = argText .. tostring(value)
    end

    IAEA_Log("NUCLEAR_USE_EVENT args=" .. argText)

    for _, value in ipairs(args) do
        local possiblePlayerID = tonumber(value)
        if possiblePlayerID ~= nil and Players[possiblePlayerID] ~= nil then
            local nuclear, thermo, total = IAEA_GetNuclearStockpile(possiblePlayerID)
            local armed = IAEA_GetGameProperty("IAEA_NUCLEAR_SANCTIONS_ARMED_" .. tostring(possiblePlayerID))
            local oldNuclear, oldThermo, oldTotal = IAEA_ParseStockpileString(IAEA_GetGameProperty(IAEA_StockpileKey(possiblePlayerID)))

            if total > 0 or IAEA_IsTruthy(armed) or (oldTotal ~= nil and oldTotal > 0) then
                IAEA_MarkNuclearUse(possiblePlayerID, "event_args=" .. argText)
                return
            end
        end
    end

    IAEA_Log("NUCLEAR_USE_EVENT_NO_PLAYER args=" .. argText)
end

local function IAEA_RegisterEvent(eventName, callback)
    if Events ~= nil and Events[eventName] ~= nil and Events[eventName].Add ~= nil then
        local ok = pcall(Events[eventName].Add, callback)
        if ok then
            IAEA_Log("registered event: Events." .. eventName)
            return true
        end
    end
    return false
end

local registered = 0

if IAEA_RegisterEvent("TurnBegin", IAEA_CheckAll) then registered = registered + 1 end
if IAEA_RegisterEvent("PlayerTurnActivated", IAEA_CheckAll) then registered = registered + 1 end
if IAEA_RegisterEvent("LocalPlayerTurnBegin", IAEA_CheckAll) then registered = registered + 1 end

local productionEvents = {
    "CityProductionChanged",
    "CityProductionCompleted",
    "CityProjectCompleted",
    "CityProductionQueueChanged",
    "CityBuildQueueChanged",
    "ProductionChanged"
}

for _, eventName in ipairs(productionEvents) do
    if IAEA_RegisterEvent(eventName, IAEA_OnProductionEvent) then registered = registered + 1 end
end

local nuclearUseEvents = {
    "WMDDetonated",
    "NuclearDetonation",
    "NukeDetonated",
    "NuclearWeaponDetonated",
    "WeaponOfMassDestructionDetonated",
    "WMDStrike",
    "NuclearStrike"
}

for _, eventName in ipairs(nuclearUseEvents) do
    if IAEA_RegisterEvent(eventName, IAEA_OnNuclearUseEvent) then registered = registered + 1 end
end

IAEA_Log("Stage 4P FINAL CRISIS initialized. Registered events: " .. tostring(registered) .. " debugForce=" .. tostring(DEBUG_FORCE_CRISIS_ON_LOAD) .. " debugEnd=" .. tostring(DEBUG_FORCE_CRISIS_END_AFTER_TURNS))
IAEA_CheckAll()