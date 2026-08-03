local active = {}
local cooldowns = {}
local nextCallId = 0

local function makeCall(source)
    local locationIndex = math.random(1, #Config.CallLocations)
    local scenarioIndex = math.random(1, #Config.Scenarios)
    local location = Config.CallLocations[locationIndex]
    local scenario = Config.Scenarios[scenarioIndex]
    nextCallId = nextCallId + 1

    active[source] = {
        id = nextCallId,
        startedAt = os.time(),
        locationIndex = locationIndex,
        scenarioIndex = scenarioIndex,
        reward = math.random(scenario.reward[1], scenario.reward[2])
    }

    TriggerClientEvent('hometown_medcalls:client:start', source, {
        id = nextCallId,
        label = scenario.label,
        model = scenario.model,
        animation = scenario.animation,
        coords = { x = location.x, y = location.y, z = location.z, w = location.w }
    })
    exports.hometown_ems_bridge:Audit('medcall_start', source, ('call=%s'):format(nextCallId))
end

RegisterNetEvent('hometown_medcalls:server:request', function()
    local source = source
    if not exports.hometown_ems_bridge:IsEMS(source, true) then return end
    if active[source] then
        exports.hometown_ems_bridge:Notify(source, 'You already have an active medical call.', 'error')
        return
    end
    if os.time() < (cooldowns[source] or 0) then
        exports.hometown_ems_bridge:Notify(source, 'No calls are currently available for your unit.', 'error')
        return
    end
    cooldowns[source] = os.time() + Config.CallCooldown
    makeCall(source)
end)

RegisterNetEvent('hometown_medcalls:server:complete', function(callId)
    local source = source
    local call = active[source]
    if not call or call.id ~= tonumber(callId) then return end
    local allowed, player = exports.hometown_ems_bridge:IsEMS(source, true)
    if not allowed then active[source] = nil return end
    if os.time() - call.startedAt < Config.MinimumTreatmentSeconds then return end

    local location = Config.CallLocations[call.locationIndex]
    local ped = GetPlayerPed(source)
    if ped == 0 or #(GetEntityCoords(ped) - vector3(location.x, location.y, location.z)) > Config.CompletionDistance then return end

    local reward = call.reward
    active[source] = nil
    player.Functions.AddMoney(Config.PaymentAccount, reward, 'hometown-ems-medcall')
    TriggerClientEvent('hometown_medcalls:client:finish', source, reward)
    exports.hometown_ems_bridge:Audit('medcall_complete', source, ('call=%s reward=%s'):format(callId, reward))
end)

RegisterNetEvent('hometown_medcalls:server:cancel', function(callId)
    local source = source
    local call = active[source]
    if call and call.id == tonumber(callId) then
        active[source] = nil
        exports.hometown_ems_bridge:Audit('medcall_cancel', source, ('call=%s'):format(callId))
    end
end)

AddEventHandler('playerDropped', function()
    active[source] = nil
    cooldowns[source] = nil
end)

