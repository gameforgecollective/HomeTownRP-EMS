local candidates, activeAI, nextId = {}, nil, 0
local function towWorker(src)
    local p = exports.qbx_core:GetPlayer(src)
    local job = p and p.PlayerData.job
    return job and Config.TowJobs[job.name] and job.onduty
end
RegisterNetEvent('hometown_roadside:server:observe', function(netId, lastUsedAt, destroyed)
    if type(netId) ~= 'number' or type(lastUsedAt) ~= 'number' then return end
    local vehicle = NetworkGetEntityFromNetworkId(netId)
    if vehicle == 0 or GetEntityType(vehicle) ~= 2 then return end
    local eligible = HometownRoadside.Evaluate({ occupied = GetPedInVehicleSeat(vehicle, -1) ~= 0, protected = Config.ProtectedClasses[GetVehicleClass(vehicle)], speed = GetEntitySpeed(vehicle), lastUsedAt = lastUsedAt, destroyed = destroyed == true }, os.time())
    if not eligible then return end
    for _, c in pairs(candidates) do if c.netId == netId then return end end
    local count = 0 for _ in pairs(candidates) do count = count + 1 end
    if count >= Config.MaxCandidates then return end
    nextId = nextId + 1
    local c = { id = nextId, netId = netId, coords = GetEntityCoords(vehicle) }
    candidates[c.id] = c
    TriggerClientEvent('hometown_roadside:client:offer', -1, c)
    local id = c.id
    SetTimeout(Config.HumanOfferSeconds * 1000, function()
        if candidates[id] and not candidates[id].owner and not activeAI then activeAI = id; TriggerClientEvent('hometown_roadside:client:startAI', -1, candidates[id]) end
    end)
end)
RegisterNetEvent('hometown_roadside:server:accept', function(id)
    local c = candidates[tonumber(id)]
    if not c or c.owner or not towWorker(source) then return end
    c.owner = source
    if activeAI == c.id then TriggerClientEvent('hometown_roadside:client:cancelAI', -1, c.id); activeAI = nil end
    TriggerClientEvent('hometown_roadside:client:assigned', source, c)
end)
RegisterNetEvent('hometown_roadside:server:completeAI', function(id)
    local c = candidates[tonumber(id)]
    if not c or activeAI ~= c.id then return end
    local vehicle = NetworkGetEntityFromNetworkId(c.netId)
    if vehicle ~= 0 and GetPedInVehicleSeat(vehicle, -1) == 0 and GetEntitySpeed(vehicle) < 1.0 then
        local plate = GetVehicleNumberPlateText(vehicle):gsub('^%s*(.-)%s*$', '%1')
        local owned = MySQL.scalar.await(('SELECT 1 FROM `%s` WHERE plate = ? LIMIT 1'):format(Config.OwnershipTable), { plate })
        if not owned then DeleteEntity(vehicle) else print(('[hometown_roadside] owned vehicle %s requires a garage impound adapter; cleanup cancelled'):format(plate)) end
    end
    candidates[c.id], activeAI = nil, nil
end)
AddEventHandler('playerDropped', function() for _, c in pairs(candidates) do if c.owner == source then c.owner = nil end end end)
