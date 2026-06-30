include("InstanceManager")
include("SupportFunctions")

local m_isOpen = false
local m_rowIM = nil
local m_topButtonIM = nil
local m_initialized = false
local m_lastTopPanelPatchTurn = -1
local m_lastPanelLogTurn = -999
local m_lastPanelLogWatched = -1
local m_lastPopupAlertTurn = -999

local function IAEA_UI_Log(message)
    print("IAEA_Monitor_UI: " .. tostring(message))
end

local function IAEA_UI_SafeCall(fn, ...)
    if fn == nil then
        return false, nil
    end

    local ok, value = pcall(fn, ...)
    if ok then
        return true, value
    end

    IAEA_UI_Log("safe call failed: " .. tostring(value))
    return false, nil
end

local function IAEA_UI_Lookup(value)
    if value == nil then
        return ""
    end

    if Locale ~= nil and Locale.Lookup ~= nil then
        local ok, text = IAEA_UI_SafeCall(Locale.Lookup, value)
        if ok and text ~= nil and tostring(text) ~= "" then
            return tostring(text)
        end
    end

    return tostring(value)
end

local function IAEA_UI_GetGameProperty(key)
    if Game ~= nil and Game.GetProperty ~= nil then
        local ok, value = IAEA_UI_SafeCall(Game.GetProperty, Game, key)
        if ok then
            return value
        end
    end

    return nil
end

local function IAEA_UI_IsTruthy(value)
    return value == true or value == 1 or value == "1"
end

local function IAEA_UI_ParseStockpile(value)
    if value == nil then
        return 0, 0, 0
    end

    local nuclearText, thermoText = string.match(tostring(value), "^(%-?%d+)/(%-?%d+)$")
    local nuclear = tonumber(nuclearText) or 0
    local thermo = tonumber(thermoText) or 0
    return nuclear, thermo, nuclear + thermo
end

local function IAEA_UI_AddPlayerCandidate(result, seen, candidate)
    local playerID = nil

    if type(candidate) == "number" then
        playerID = candidate
    elseif candidate ~= nil then
        local getID = candidate.GetID
        if getID ~= nil then
            local okID, idValue = IAEA_UI_SafeCall(getID, candidate)
            if okID == true and idValue ~= nil then
                playerID = tonumber(idValue)
            end
        end
    end

    if playerID == nil then
        return false
    end

    if seen[playerID] == true then
        return false
    end

    if Players[playerID] == nil then
        return false
    end

    local isAlive = true
    if Players[playerID].IsAlive ~= nil then
        local okAlive, aliveValue = IAEA_UI_SafeCall(Players[playerID].IsAlive, Players[playerID])
        if okAlive == true then
            isAlive = aliveValue == true
        end
    elseif candidate ~= nil and type(candidate) ~= "number" and candidate.IsAlive ~= nil then
        local okAlive2, aliveValue2 = IAEA_UI_SafeCall(candidate.IsAlive, candidate)
        if okAlive2 == true then
            isAlive = aliveValue2 == true
        end
    end

    if isAlive ~= true then
        return false
    end

    seen[playerID] = true
    table.insert(result, playerID)
    return true
end

local function IAEA_UI_GetAliveMajorPlayers()
    local result = {}
    local seen = {}

    if PlayerManager ~= nil then
        local managerMethods = {
            "GetAliveMajors",
            "GetWasEverAliveMajors",
            "GetAliveMajorIDs",
            "GetMajorIDs"
        }

        for _, methodName in ipairs(managerMethods) do
            local method = PlayerManager[methodName]
            if method ~= nil then
                local ok, majors = IAEA_UI_SafeCall(method)
                if ok == true and majors ~= nil then
                    for _, candidate in ipairs(majors) do
                        IAEA_UI_AddPlayerCandidate(result, seen, candidate)
                    end
                end
            end
        end
    end

    local maxMajor = nil

    if GameConfiguration ~= nil and GameConfiguration.GetMaxMajorPlayers ~= nil then
        local okMax, maxValue = IAEA_UI_SafeCall(GameConfiguration.GetMaxMajorPlayers)
        if okMax == true and maxValue ~= nil then
            maxMajor = tonumber(maxValue)
        end
    end

    if maxMajor == nil and GameDefines ~= nil and GameDefines.MAX_MAJOR_CIVS ~= nil then
        maxMajor = tonumber(GameDefines.MAX_MAJOR_CIVS)
    end

    if maxMajor == nil then
        maxMajor = 64
    end

    for playerID = 0, maxMajor - 1 do
        IAEA_UI_AddPlayerCandidate(result, seen, playerID)
    end

    table.sort(result)
    return result
end

local function IAEA_UI_GetPlayerName(playerID)
    local config = nil

    if PlayerConfigurations ~= nil then
        config = PlayerConfigurations[playerID]
    end

    local civName = "Игрок " .. tostring(playerID)
    local leaderName = ""

    if config ~= nil then
        if config.GetCivilizationShortDescription ~= nil then
            local ok, value = IAEA_UI_SafeCall(config.GetCivilizationShortDescription, config)
            if ok and value ~= nil then
                civName = IAEA_UI_Lookup(value)
            end
        elseif config.GetCivilizationDescription ~= nil then
            local ok2, value2 = IAEA_UI_SafeCall(config.GetCivilizationDescription, config)
            if ok2 and value2 ~= nil then
                civName = IAEA_UI_Lookup(value2)
            end
        end

        if config.GetLeaderName ~= nil then
            local ok3, value3 = IAEA_UI_SafeCall(config.GetLeaderName, config)
            if ok3 and value3 ~= nil then
                leaderName = IAEA_UI_Lookup(value3)
            end
        end
    end

    if leaderName ~= nil and leaderName ~= "" then
        return civName .. " / " .. leaderName
    end

    return civName
end

local function IAEA_UI_LevelName(level, isolation)
    level = tonumber(level) or 0

    if isolation == true or level >= 6 then
        return "Уровень 6 — тотальная изоляция"
    elseif level == 5 then
        return "Уровень 5 — термоядерные санкции"
    elseif level == 4 then
        return "Уровень 4 — экономические санкции"
    elseif level == 3 then
        return "Уровень 3 — мировой кризис"
    elseif level == 2 then
        return "Уровень 2 — дипломатическое предупреждение"
    elseif level == 1 then
        return "Уровень 1 — наблюдение МАГАТЭ"
    end

    return "Нет ядерного статуса"
end

local function IAEA_UI_SanctionText(level, nuclear, thermo, total, isolation)
    level = tonumber(level) or 0

    if isolation == true or level >= 6 then
        return "Санкции: тотальная изоляция (-25% золота, науки и культуры)"
    elseif thermo > 0 or level == 5 then
        return "Санкции: усиленные, термоядерный уровень"
    elseif total > 0 or level == 4 then
        return "Санкции: активны"
    end

    return "Санкции: нет"
end

local function IAEA_UI_StatusText(level, nuclear, thermo, total, isolation)
    level = tonumber(level) or 0

    if isolation == true or level >= 6 then
        return "Статус: нарушитель, тотальная изоляция"
    elseif thermo > 0 or level == 5 then
        return "Статус: термоядерная эскалация"
    elseif total > 0 or level == 4 then
        return "Статус: нарушитель"
    elseif level == 3 then
        return "Статус: мировой кризис"
    elseif level == 2 then
        return "Статус: дипломатическое предупреждение"
    elseif level == 1 then
        return "Статус: под наблюдением"
    end

    return "Статус: обычный"
end

local function IAEA_UI_FissionText(level)
    level = tonumber(level) or 0

    if level >= 1 then
        return "Расщепление атома: изучается / изучено"
    end

    return "Расщепление атома: нет данных"
end

local function IAEA_UI_WeaponText(nuclear, thermo, total)
    if thermo > 0 then
        return "Ядерное оружие: " .. tostring(total) .. " всего, термоядерных: " .. tostring(thermo)
    end

    return "Ядерное оружие: " .. tostring(total)
end

local function IAEA_UI_GetPlayerData(playerID)
    local level = tonumber(IAEA_UI_GetGameProperty("IAEA_PLAYER_NUCLEAR_LEVEL_" .. tostring(playerID))) or 0
    local nuclear, thermo, total = IAEA_UI_ParseStockpile(IAEA_UI_GetGameProperty("IAEA_WMD_STOCKPILE_" .. tostring(playerID)))
    local isolation = IAEA_UI_IsTruthy(IAEA_UI_GetGameProperty("IAEA_NUCLEAR_WEAPON_USED_" .. tostring(playerID)))
    local sanctions = IAEA_UI_IsTruthy(IAEA_UI_GetGameProperty("IAEA_NUCLEAR_SANCTIONS_ARMED_" .. tostring(playerID)))
    local thermoSanctions = IAEA_UI_IsTruthy(IAEA_UI_GetGameProperty("IAEA_THERMONUCLEAR_SANCTIONS_ARMED_" .. tostring(playerID)))
    local lastGoldTax = tonumber(IAEA_UI_GetGameProperty("IAEA_LAST_GOLD_TAX_" .. tostring(playerID))) or 0
    local lastGoldPercent = tonumber(IAEA_UI_GetGameProperty("IAEA_LAST_GOLD_SANCTION_PERCENT_" .. tostring(playerID))) or 0
    local lastInfluenceBonus = tonumber(IAEA_UI_GetGameProperty("IAEA_LAST_INFLUENCE_BONUS_" .. tostring(playerID))) or 0
    local lastSciencePenalty = tonumber(IAEA_UI_GetGameProperty("IAEA_LAST_SCIENCE_PENALTY_" .. tostring(playerID))) or 0
    local lastCulturePenalty = tonumber(IAEA_UI_GetGameProperty("IAEA_LAST_CULTURE_PENALTY_" .. tostring(playerID))) or 0
    local lastFavorPenalty = tonumber(IAEA_UI_GetGameProperty("IAEA_LAST_DIPLO_FAVOR_PENALTY_" .. tostring(playerID))) or 0
    local lastWMDMaintenance = tonumber(IAEA_UI_GetGameProperty("IAEA_LAST_WMD_MAINTENANCE_" .. tostring(playerID))) or 0
    local lastWMDNuclearMaintenance = tonumber(IAEA_UI_GetGameProperty("IAEA_LAST_WMD_NUCLEAR_MAINTENANCE_" .. tostring(playerID))) or 0
    local lastWMDThermoMaintenance = tonumber(IAEA_UI_GetGameProperty("IAEA_LAST_WMD_THERMO_MAINTENANCE_" .. tostring(playerID))) or 0
    local lastWMDMaintenanceSource = tostring(IAEA_UI_GetGameProperty("IAEA_LAST_WMD_MAINTENANCE_SOURCE_" .. tostring(playerID)) or "none")
    local lastGoldNuclearLoad = tonumber(IAEA_UI_GetGameProperty("IAEA_LAST_GOLD_NUCLEAR_LOAD_" .. tostring(playerID))) or 0

    if isolation == true and level < 6 then
        level = 6
    elseif thermoSanctions == true and level < 5 then
        level = 5
    elseif sanctions == true and level < 4 then
        level = 4
    end

    return {
        playerID = playerID,
        name = IAEA_UI_GetPlayerName(playerID),
        level = level,
        nuclear = nuclear,
        thermo = thermo,
        total = total,
        isolation = isolation,
        lastGoldTax = lastGoldTax,
        lastGoldPercent = lastGoldPercent,
        lastInfluenceBonus = lastInfluenceBonus,
        lastSciencePenalty = lastSciencePenalty,
        lastCulturePenalty = lastCulturePenalty,
        lastFavorPenalty = lastFavorPenalty,
        lastWMDMaintenance = lastWMDMaintenance,
        lastWMDNuclearMaintenance = lastWMDNuclearMaintenance,
        lastWMDThermoMaintenance = lastWMDThermoMaintenance,
        lastWMDMaintenanceSource = lastWMDMaintenanceSource,
        lastGoldNuclearLoad = lastGoldNuclearLoad
    }
end

local function IAEA_UI_GetLocalPlayerID()
    if Game ~= nil and Game.GetLocalPlayer ~= nil then
        local ok, value = IAEA_UI_SafeCall(Game.GetLocalPlayer)
        if ok == true and value ~= nil then
            return value
        end
    end

    return 0
end

local function IAEA_UI_TryShowPopup(title, message, alertTurn)
    if title == nil then
        return false
    end

    if PopupDialog ~= nil and type(PopupDialog) == "table" and PopupDialog.new ~= nil then
        local okPopup, popup = pcall(PopupDialog.new, "IAEA_Alert_Popup")
        if okPopup == true and popup ~= nil then
            if popup.AddTitle ~= nil then pcall(popup.AddTitle, popup, tostring(title)) end
            if popup.AddText ~= nil then pcall(popup.AddText, popup, tostring(message or "")) end
            if popup.AddButton ~= nil then pcall(popup.AddButton, popup, "OK", nil) end
            if popup.Open ~= nil then
                local okOpen = pcall(popup.Open, popup)
                if okOpen == true then
                    IAEA_UI_Log("popup opened turn=" .. tostring(alertTurn) .. " title=" .. tostring(title))
                    return true
                end
            end
        end
    end

    IAEA_UI_Log("popup not available turn=" .. tostring(alertTurn) .. " title=" .. tostring(title))
    return false
end

local function IAEA_UI_BuildGoldTooltip(data)
    if data == nil then
        return "МАГАТЭ: нет данных по золоту."
    end

    local percentText = tostring(math.floor((tonumber(data.lastGoldPercent) or 0) * 100))
    local text = "Золото — ядерные расходы"

    text = text .. "[NEWLINE]Удержание ОМП: -" .. tostring(data.lastWMDMaintenance or 0) .. " золота/ход."
    text = text .. "[NEWLINE]  Ядерные боеголовки: -" .. tostring(data.lastWMDNuclearMaintenance or 0) .. " золота/ход."
    text = text .. "[NEWLINE]  Термоядерные боеголовки: -" .. tostring(data.lastWMDThermoMaintenance or 0) .. " золота/ход."

    if data.lastGoldTax ~= nil and data.lastGoldTax > 0 then
        text = text .. "[NEWLINE]Санкции МАГАТЭ: -" .. tostring(data.lastGoldTax) .. " золота/ход (" .. percentText .. "% от положительного дохода)."
    else
        text = text .. "[NEWLINE]Санкции МАГАТЭ: 0 золота/ход."
    end

    text = text .. "[NEWLINE]Итого ядерная нагрузка: -" .. tostring(data.lastGoldNuclearLoad or 0) .. " золота/ход."
    text = text .. "[NEWLINE]Источник удержания ОМП: " .. tostring(data.lastWMDMaintenanceSource or "unknown")

    return text
end

local function IAEA_UI_BuildInfluenceTooltip(data)
    if data == nil then
        return "МАГАТЭ: нет данных по мировому влиянию."
    end

    local net = (tonumber(data.lastInfluenceBonus) or 0) - (tonumber(data.lastFavorPenalty) or 0)
    local sign = ""
    if net > 0 then sign = "+" end

    local text = "Мировое влияние / дипломатическая благосклонность"
    text = text .. "[NEWLINE]Бонус ядерного статуса МАГАТЭ: +" .. tostring(data.lastInfluenceBonus or 0) .. "/ход."
    text = text .. "[NEWLINE]Штраф санкций МАГАТЭ: -" .. tostring(data.lastFavorPenalty or 0) .. "/ход."
    text = text .. "[NEWLINE]Чистый эффект МАГАТЭ: " .. sign .. tostring(net) .. "/ход."

    if data.level ~= nil and data.level >= 5 then
        text = text .. "[NEWLINE]Причина штрафа: термоядерная эскалация / тотальная изоляция."
    else
        text = text .. "[NEWLINE]Штрафа по благосклонности пока нет."
    end

    return text
end

local function IAEA_UI_BuildSanctionTooltip(data)
    if data == nil then
        return "МАГАТЭ: нет данных."
    end

    return IAEA_UI_BuildGoldTooltip(data) .. "[NEWLINE][NEWLINE]" .. IAEA_UI_BuildInfluenceTooltip(data)
end

local function IAEA_UI_TryPatchControlTooltip(path, tooltip)
    if ContextPtr == nil or ContextPtr.LookUpControl == nil then
        return false
    end

    local control = ContextPtr:LookUpControl(path)
    if control ~= nil and control.SetToolTipString ~= nil then
        control:SetToolTipString(tooltip)
        IAEA_UI_Log("patched top panel tooltip: " .. tostring(path))
        return true
    end

    return false
end

local function IAEA_UI_AttemptPatchTopPanelTooltips(localData)
    if localData == nil then
        return false
    end

    local goldTooltip = IAEA_UI_BuildGoldTooltip(localData)
    local influenceTooltip = IAEA_UI_BuildInfluenceTooltip(localData)
    local patched = false

    local goldCandidates = {
        "/InGame/TopPanel/GoldStack",
        "/InGame/TopPanel/GoldButton",
        "/InGame/TopPanel/GoldContainer",
        "/InGame/TopPanel/GoldBacking",
        "/InGame/TopPanel/GoldInfo",
        "/InGame/TopPanel/GoldLabel",
        "/InGame/TopPanel/GoldPerTurn",
        "/InGame/TopPanel/GoldIncome",
        "/InGame/TopPanel/TopPanelInfoStack/GoldStack",
        "/InGame/TopPanel/TopPanelInfoStack/GoldButton",
        "/InGame/TopPanel/RightContents/GoldStack",
        "/InGame/TopPanel/LeftContents/GoldStack"
    }

    for _, path in ipairs(goldCandidates) do
        if IAEA_UI_TryPatchControlTooltip(path, goldTooltip) then
            patched = true
        end
    end

    local influenceCandidates = {
        "/InGame/TopPanel/FavorStack",
        "/InGame/TopPanel/DiplomaticFavorStack",
        "/InGame/TopPanel/DiplomaticFavorButton",
        "/InGame/TopPanel/FavorButton",
        "/InGame/TopPanel/FavorLabel",
        "/InGame/TopPanel/DiplomaticFavorLabel",
        "/InGame/TopPanel/InfluenceStack",
        "/InGame/TopPanel/InfluenceButton",
        "/InGame/TopPanel/TopPanelInfoStack/FavorStack",
        "/InGame/TopPanel/TopPanelInfoStack/DiplomaticFavorStack",
        "/InGame/TopPanel/RightContents/FavorStack",
        "/InGame/TopPanel/LeftContents/FavorStack"
    }

    for _, path in ipairs(influenceCandidates) do
        if IAEA_UI_TryPatchControlTooltip(path, influenceTooltip) then
            patched = true
        end
    end

    if patched == true then
        IAEA_UI_Log("top panel resource tooltips patched")
    end

    return patched
end

function IAEA_Monitor_Refresh()
    if m_rowIM == nil then
        return
    end

    m_rowIM:ResetInstances()

    local players = IAEA_UI_GetAliveMajorPlayers()
    local localPlayerID = IAEA_UI_GetLocalPlayerID()
    local localData = nil
    local watched = 0
    local sanctioned = 0
    local isolated = 0

    for _, playerID in ipairs(players) do
        local data = IAEA_UI_GetPlayerData(playerID)
        if playerID == localPlayerID then
            localData = data
        end

        if data.level > 0 or data.total > 0 or data.isolation == true then
            watched = watched + 1
        end

        if data.level >= 4 or data.total > 0 then
            sanctioned = sanctioned + 1
        end

        if data.isolation == true or data.level >= 6 then
            isolated = isolated + 1
        end

        local inst = m_rowIM:GetInstance()

        if inst ~= nil then
            inst.PlayerName:SetText(data.name)
            inst.StatusLine:SetText(IAEA_UI_StatusText(data.level, data.nuclear, data.thermo, data.total, data.isolation))
            inst.FissionLine:SetText(IAEA_UI_FissionText(data.level))
            inst.WeaponLine:SetText(IAEA_UI_WeaponText(data.nuclear, data.thermo, data.total))
            inst.SanctionLine:SetText(IAEA_UI_SanctionText(data.level, data.nuclear, data.thermo, data.total, data.isolation))
        end
    end

    if Controls.SummaryLabel ~= nil then
        Controls.SummaryLabel:SetText("Под наблюдением: " .. tostring(watched) .. " | Санкции: " .. tostring(sanctioned) .. " | Тотальная изоляция: " .. tostring(isolated))
    end

    local lastTitle = tostring(IAEA_UI_GetGameProperty("IAEA_LAST_ALERT_TITLE") or "МАГАТЭ: система активна")
    local lastMessage = tostring(IAEA_UI_GetGameProperty("IAEA_LAST_ALERT_MESSAGE") or "Ожидание ядерных событий.")
    local lastAlertTurn = tonumber(IAEA_UI_GetGameProperty("IAEA_LAST_ALERT_TURN")) or -1
    local lastAlertText = lastTitle .. " — " .. lastMessage

    if lastAlertTurn >= 0 and lastAlertTurn ~= m_lastPopupAlertTurn then
        m_lastPopupAlertTurn = lastAlertTurn
        IAEA_UI_TryShowPopup(lastTitle, lastMessage, lastAlertTurn)
    end

    if Controls.LastAlertLabel ~= nil then
        Controls.LastAlertLabel:SetText("Последнее сообщение: " .. lastAlertText)
        Controls.LastAlertLabel:SetToolTipString(lastAlertText)
    end

    if Controls.HudAlertLabel ~= nil then
        Controls.HudAlertLabel:SetText(lastTitle)
        Controls.HudAlertLabel:SetToolTipString(lastMessage)
    end

    if localData ~= nil then
        local localText = "ОМП -" .. tostring(localData.lastWMDMaintenance) .. "/ход | МАГАТЭ -" .. tostring(localData.lastGoldTax) .. " золота/ход"
        if localData.lastInfluenceBonus > 0 or localData.lastFavorPenalty > 0 then
            local localNetInfluence = (tonumber(localData.lastInfluenceBonus) or 0) - (tonumber(localData.lastFavorPenalty) or 0)
            local netSign = ""
            if localNetInfluence > 0 then netSign = "+" end
            localText = localText .. " | влияние " .. netSign .. tostring(localNetInfluence) .. "/ход"
        end
        if localData.lastSciencePenalty > 0 then
            localText = localText .. " | наука -" .. tostring(localData.lastSciencePenalty) .. "/ход"
        end
        if localData.lastCulturePenalty > 0 then
            localText = localText .. " | культура -" .. tostring(localData.lastCulturePenalty) .. "/ход"
        end
        if localData.lastFavorPenalty > 0 then
            localText = localText .. " | дип. благосклонность -" .. tostring(localData.lastFavorPenalty) .. "/ход"
        end

        if Controls.LocalSanctionLabel ~= nil then
            Controls.LocalSanctionLabel:SetText("Санкции игрока: " .. localText)
            Controls.LocalSanctionLabel:SetToolTipString(IAEA_UI_BuildSanctionTooltip(localData))
        end

        if Controls.HudSanctionLabel ~= nil then
            Controls.HudSanctionLabel:SetText(localText)
            Controls.HudSanctionLabel:SetToolTipString(IAEA_UI_BuildSanctionTooltip(localData))
        end

        if Controls.HudGoldButton ~= nil then
            Controls.HudGoldButton:SetText("☢ Золото: ОМП -" .. tostring(localData.lastWMDMaintenance) .. " | МАГАТЭ -" .. tostring(localData.lastGoldTax))
            Controls.HudGoldButton:SetToolTipString(IAEA_UI_BuildGoldTooltip(localData))
        end

        if Controls.HudInfluenceButton ~= nil then
            local localNetInfluence = (tonumber(localData.lastInfluenceBonus) or 0) - (tonumber(localData.lastFavorPenalty) or 0)
            local netSign = ""
            if localNetInfluence > 0 then netSign = "+" end
            Controls.HudInfluenceButton:SetText("☢ Влияние: " .. netSign .. tostring(localNetInfluence) .. "/ход")
            Controls.HudInfluenceButton:SetToolTipString(IAEA_UI_BuildInfluenceTooltip(localData))
        end

        IAEA_UI_AttemptPatchTopPanelTooltips(localData)
    else
        if Controls.HudSanctionLabel ~= nil then
            Controls.HudSanctionLabel:SetText("Санкции: локальный игрок не найден")
        end
    end

    local currentTurn = 0
    if Game ~= nil and Game.GetCurrentGameTurn ~= nil then
        local okTurn, turnValue = IAEA_UI_SafeCall(Game.GetCurrentGameTurn, Game)
        if okTurn == true and turnValue ~= nil then
            currentTurn = tonumber(turnValue) or 0
        end
    end

    if currentTurn ~= m_lastPanelLogTurn or watched ~= m_lastPanelLogWatched then
        m_lastPanelLogTurn = currentTurn
        m_lastPanelLogWatched = watched
        IAEA_UI_Log("panel refreshed players=" .. tostring(#players) .. " watched=" .. tostring(watched) .. " sanctioned=" .. tostring(sanctioned) .. " isolated=" .. tostring(isolated))
    end
end

local function IAEA_Monitor_SetOpen(open)
    m_isOpen = open == true

    if Controls.IAEAPanel ~= nil then
        Controls.IAEAPanel:SetHide(not m_isOpen)
    end

    if Controls.IAEAHudContainer ~= nil then
        Controls.IAEAHudContainer:SetHide(false)
    end

    if m_isOpen then
        if UIManager ~= nil and UIManager.QueuePopup ~= nil and ContextPtr ~= nil then
            local priority = nil
            if PopupPriority ~= nil then
                priority = PopupPriority.Current or PopupPriority.Low
            end
            pcall(UIManager.QueuePopup, ContextPtr, priority)
            IAEA_UI_Log("QueuePopup requested for IAEA panel")
        end
        IAEA_Monitor_Refresh()
    end
end

local function IAEA_Monitor_Toggle()
    IAEA_Monitor_SetOpen(not m_isOpen)
end

local function IAEA_Monitor_RegisterButton(button)
    if button == nil then
        return false
    end

    button:RegisterCallback(Mouse.eLClick, IAEA_Monitor_Toggle)
    button:SetToolTipString("Открыть глобальный ядерный мониторинг МАГАТЭ")
    return true
end

local function IAEA_Monitor_Init()
    if m_initialized == true then
        return
    end

    m_initialized = true
    IAEA_UI_Log("initializing panel")

    if Controls.IAEAPanel ~= nil then
        Controls.IAEAPanel:SetHide(true)
    end

    if Controls.IAEAHudContainer ~= nil then
        Controls.IAEAHudContainer:SetHide(false)
    end

    if Controls.CloseButton ~= nil then
        Controls.CloseButton:RegisterCallback(Mouse.eLClick, function() IAEA_Monitor_SetOpen(false) end)
    end

    if Controls.RefreshButton ~= nil then
        Controls.RefreshButton:RegisterCallback(Mouse.eLClick, IAEA_Monitor_Refresh)
    end

    if Controls.FallbackIAEAButton ~= nil then
        IAEA_Monitor_RegisterButton(Controls.FallbackIAEAButton)
    end

    if Controls.HudToggleButton ~= nil then
        IAEA_Monitor_RegisterButton(Controls.HudToggleButton)
    end

    if Controls.IAEAHudContainer ~= nil then
        Controls.IAEAHudContainer:SetHide(false)
    end

    if Controls.PlayerStack ~= nil then
        m_rowIM = InstanceManager:new("IAEAPlayerRow", "RowRoot", Controls.PlayerStack)
    end

    local injected = false
    local rightContents = nil

    if ContextPtr ~= nil and ContextPtr.LookUpControl ~= nil then
        rightContents = ContextPtr:LookUpControl("/InGame/TopPanel/RightContents")
    end

    if rightContents ~= nil then
        m_topButtonIM = InstanceManager:new("IAEAButtonInstance", "IAEAButton", rightContents)
        local inst = m_topButtonIM:GetInstance()
        if inst ~= nil and inst.IAEAButton ~= nil then
            injected = IAEA_Monitor_RegisterButton(inst.IAEAButton)
        end
    end

    if Controls.FallbackButtonContainer ~= nil then
        Controls.FallbackButtonContainer:SetHide(injected == true)
    end

    IAEA_Monitor_Refresh()
    IAEA_UI_Log("initialized injected=" .. tostring(injected) .. " forcedOpen=false")
end


local function IAEA_Monitor_InputHandler(input)
    if input == nil then
        return false
    end

    local uiMsg = nil
    local key = nil

    if input.GetMessageType ~= nil then
        local okMsg, msgValue = IAEA_UI_SafeCall(input.GetMessageType, input)
        if okMsg == true then
            uiMsg = msgValue
        end
    end

    if input.GetKey ~= nil then
        local okKey, keyValue = IAEA_UI_SafeCall(input.GetKey, input)
        if okKey == true then
            key = keyValue
        end
    end

    if KeyEvents ~= nil and Keys ~= nil and uiMsg == KeyEvents.KeyUp and key == Keys.VK_F8 then
        IAEA_Monitor_Toggle()
        IAEA_UI_Log("F8 toggle panel open=" .. tostring(m_isOpen))
        return true
    end

    return false
end

if ContextPtr ~= nil and ContextPtr.SetInputHandler ~= nil then
    ContextPtr:SetInputHandler(IAEA_Monitor_InputHandler, true)
end

if Events ~= nil then
    if Events.LoadGameViewStateDone ~= nil then
        Events.LoadGameViewStateDone.Add(IAEA_Monitor_Init)
    end
    if Events.TurnBegin ~= nil then
        Events.TurnBegin.Add(IAEA_Monitor_Refresh)
    end
    if Events.LocalPlayerTurnBegin ~= nil then
        Events.LocalPlayerTurnBegin.Add(IAEA_Monitor_Refresh)
    end
    if Events.PlayerTurnActivated ~= nil then
        Events.PlayerTurnActivated.Add(IAEA_Monitor_Refresh)
    end
end

if LuaEvents ~= nil then
    LuaEvents.IAEA_MonitorRefresh = IAEA_Monitor_Refresh
end

IAEA_Monitor_Init()
