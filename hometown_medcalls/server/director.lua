local calls, nextId, nextOfferAt = {}, 0, 0

local function responderCount()
    local roster = exports.hometown_ems_bridge:GetRoster()
    local count = 0 for i = 1, #roster do if roster[i].assignment == 'field' and roster[i].onDuty then count = count + 1 end end
    return count
end

local function chooseScenario(count)
    local eligible = {}
    for id, scenario in pairs(HometownScenarios) do if scenario.minResponders <= math.max(count, 1) then eligible[#eligible + 1] = id end end
    return eligible[math.random(1, #eligible)]
end

local function offerCall()
    if #Config.CallLocations == 0 then return end
    local count = responderCount()
    if count == 0 and not Config.AIFallback.enabled then return end
    local scenarioId = chooseScenario(count)
    local location = Config.CallLocations[math.random(1, #Config.CallLocations)]
    nextId = nextId + 1
    calls[nextId] = { id = nextId, scenarioId = scenarioId, coords = location, state = 'offered', createdAt = os.time(), treatments = {}, owner = nil }
    TriggerClientEvent('hometown_medcalls:client:offer', -1, { id = nextId, label = HometownScenarios[scenarioId].label, coords = location })
    SetTimeout(Config.AcceptanceTimeout * 1000, function()
        local call = calls[nextId]
        if call and call.state == 'offered' then TriggerEvent('hometown_medcalls:server:startFallbackInternal', call.id) end
    end)
end

CreateThread(function()
    while true do
        Wait(Config.DirectorInterval * 1000)
        local active = 0 for _, call in pairs(calls) do if call.state ~= 'resolved' and call.state ~= 'cancelled' then active = active + 1 end end
        if active < Config.MaxActiveCalls and os.time() >= nextOfferAt then offerCall(); nextOfferAt = os.time() + Config.CallCooldown end
    end
end)

RegisterNetEvent('hometown_medcalls:server:accept', function(callId)
    local src, call = source, calls[tonumber(callId)]
    local ok, _, profile = exports.hometown_ems_bridge:IsAuthorized(src, 'treatment', { treatment = 'assess' })
    if not ok or not call or call.state ~= 'offered' or profile.assignment ~= 'field' then return end
    call.owner, call.state = src, 'assigned'
    TriggerClientEvent('hometown_medcalls:client:start', src, { id = call.id, label = HometownScenarios[call.scenarioId].label, model = HometownScenarios[call.scenarioId].model, coords = call.coords, vitals = HometownScenarios[call.scenarioId].vitals })
end)

RegisterNetEvent('hometown_medcalls:server:treat', function(callId, treatment)
    local src, call = source, calls[tonumber(callId)]
    if not call or call.owner ~= src or (call.state ~= 'assigned' and call.state ~= 'treating') then return end
    local ok = exports.hometown_ems_bridge:IsAuthorized(src, 'treatment', { treatment = tostring(treatment) })
    if not ok then return end
    local ped = GetPlayerPed(src)
    if ped == 0 or #(GetEntityCoords(ped) - call.coords.xyz) > Config.CompletionDistance then return end
    call.state, call.treatments[treatment] = 'treating', true
    TriggerClientEvent('hometown_medcalls:client:treatmentApplied', src, treatment)
end)

RegisterNetEvent('hometown_medcalls:server:resolve', function(callId)
    local src, call = source, calls[tonumber(callId)]
    if not call or call.owner ~= src or call.state ~= 'treating' then return end
    local scenario = HometownScenarios[call.scenarioId]
    local score = 0 for i = 1, #scenario.treatments do if call.treatments[scenario.treatments[i]] then score = score + 1 end end
    if score == 0 then return end
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end
    local reward = math.floor(scenario.reward[1] + ((scenario.reward[2] - scenario.reward[1]) * score / #scenario.treatments))
    call.state = 'resolved'
    player.Functions.AddMoney(Config.PaymentAccount, reward, 'hometown-ems-medcall')
    TriggerClientEvent('hometown_medcalls:client:finish', src, reward)
end)

exports('GetCall', function(id) return calls[tonumber(id)] end)
exports('SetCallState', function(id, state) if calls[tonumber(id)] then calls[tonumber(id)].state = state return true end return false end)

AddEventHandler('playerDropped', function() for _, call in pairs(calls) do if call.owner == source and call.state ~= 'resolved' then call.owner = nil; call.state = 'offered' end end end)

