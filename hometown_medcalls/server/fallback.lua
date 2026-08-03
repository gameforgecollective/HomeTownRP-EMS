local activeFallback
local playerFallbacks = {}

local function closestPlayer(coords)
    local best, bestDistance
    for _, value in ipairs(GetPlayers()) do
        local src = tonumber(value)
        local ped = GetPlayerPed(src)
        if ped ~= 0 then
            local distance = #(GetEntityCoords(ped) - coords)
            if not bestDistance or distance < bestDistance then best, bestDistance = src, distance end
        end
    end
    return best
end

local function beginFallback(callId)
    if activeFallback or not Config.AIFallback.enabled then return end
    local call = exports.hometown_medcalls:GetCall(callId)
    if not call or call.state ~= 'offered' then return end
    activeFallback = callId
    exports.hometown_medcalls:SetCallState(callId, 'ai_dispatched')
    local controller = closestPlayer(call.coords.xyz)
    if not controller then activeFallback = nil return exports.hometown_medcalls:SetCallState(callId, 'offered') end
    TriggerClientEvent('hometown_medcalls:client:startFallback', controller, { id = call.id, coords = call.coords, hospital = Config.MainHospital, ambulance = Config.AIFallback.ambulance, medic = Config.AIFallback.medic })
end

AddEventHandler('hometown_medcalls:server:startFallbackInternal', beginFallback)

RegisterNetEvent('hometown_medcalls:server:fallbackComplete', function(callId)
    if activeFallback ~= tonumber(callId) then return end
    local call = exports.hometown_medcalls:GetCall(callId)
    if not call then return end
    exports.hometown_medcalls:SetCallState(callId, 'resolved')
    activeFallback = nil
end)

lib.addCommand('localmedic', { help = 'Request local medical transport when no EMS is available' }, function(source)
    if playerFallbacks[source] or exports.qbx_core:GetDutyCountType('ems') > 0 then
        return exports.qbx_core:Notify(source, 'Human EMS is available or local help is already responding.', 'error')
    end
    local ped = GetPlayerPed(source)
    if ped == 0 then return end
    playerFallbacks[source] = { startedAt = os.time(), coords = GetEntityCoords(ped) }
    TriggerClientEvent('hometown_medcalls:client:startPlayerFallback', source, {
        coords = GetEntityCoords(ped), hospital = Config.MainHospital,
        ambulance = Config.AIFallback.ambulance, medic = Config.AIFallback.medic
    })
end)

RegisterNetEvent('hometown_medcalls:server:playerFallbackComplete', function()
    local src, pending = source, playerFallbacks[source]
    if not pending or os.time() - pending.startedAt < 20 then return end
    local player = exports.qbx_core:GetPlayer(src)
    if not player then playerFallbacks[src] = nil return end
    local fee = Config.AIFallback.ambulanceFee + Config.AIFallback.hospitalFee
    player.Functions.RemoveMoney('bank', fee, 'hometown-local-medical')
    TriggerClientEvent('qbx_medical:client:playerRevived', src)
    TriggerClientEvent('hometown_medcalls:client:finishPlayerFallback', src, Config.MainHospital, fee)
    playerFallbacks[src] = nil
end)

AddEventHandler('playerDropped', function() playerFallbacks[source] = nil end)

RegisterNetEvent('hometown_medcalls:server:takeoverFallback', function(callId)
    if activeFallback ~= tonumber(callId) then return end
    local ok = exports.hometown_ems_bridge:IsAuthorized(source, 'treatment', { treatment = 'assess' })
    if not ok then return end
    TriggerClientEvent('hometown_medcalls:client:cancelFallback', -1, callId)
    exports.hometown_medcalls:SetCallState(callId, 'offered')
    activeFallback = nil
end)
