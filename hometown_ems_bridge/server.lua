local RESOURCE = GetCurrentResourceName()

local function getPlayer(source)
    return exports.qbx_core:GetPlayer(source)
end

local function isEMS(source, requireDuty)
    local player = getPlayer(source)
    if not player then return false end

    local job = player.PlayerData and player.PlayerData.job
    if not job or not Config.EMSJobs[job.name] then return false end
    if requireDuty and not job.onduty then return false end
    return true, player, job
end
exports('IsEMS', isEMS)

local function notify(source, description, notificationType)
    TriggerClientEvent('ox_lib:notify', source, {
        description = description,
        type = notificationType or 'inform'
    })
end
exports('Notify', notify)

local function audit(action, source, details)
    local player = getPlayer(source)
    local citizenId = player and player.PlayerData and player.PlayerData.citizenid or 'unknown'
    local message = ('[%s] %s source=%s citizenid=%s %s'):format(RESOURCE, action, source, citizenId, details or '')
    print(message)

    if Config.AuditWebhook == '' then return end
    PerformHttpRequest(Config.AuditWebhook, function() end, 'POST', json.encode({
        username = 'Hometown EMS Audit',
        content = message
    }), { ['Content-Type'] = 'application/json' })
end
exports('Audit', audit)

local function dispatchCall(payload)
    if type(payload) ~= 'table' or type(payload.coords) ~= 'table' then return false end

    if Config.Dispatch == 'ps-dispatch' and GetResourceState('ps-dispatch') == 'started' then
        TriggerEvent('ps-dispatch:server:notify', {
            message = payload.message or 'Medical assistance requested',
            codeName = payload.codeName or 'emsassist',
            code = payload.code or '10-52',
            coords = vector3(payload.coords.x, payload.coords.y, payload.coords.z),
            priority = payload.priority or 2,
            jobs = payload.jobs or { 'ambulance' }
        })
        return true
    end

    if Config.Dispatch == 'custom' then
        TriggerEvent(Config.CustomDispatchEvent, payload)
        return true
    end

    for _, playerId in ipairs(GetPlayers()) do
        local target = tonumber(playerId)
        if isEMS(target, true) then
            TriggerClientEvent('hometown_ems_bridge:client:dispatch', target, payload)
        end
    end
    return true
end
exports('DispatchCall', dispatchCall)

