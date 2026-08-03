local ai
local firstSeenEmpty = {}
local function cleanup()
    if not ai then return end
    if DoesEntityExist(ai.driver) then DeleteEntity(ai.driver) end
    if DoesEntityExist(ai.truck) then DeleteEntity(ai.truck) end
    ai = nil
end
RegisterNetEvent('hometown_roadside:client:offer', function(c)
    local data = exports.qbx_core:GetPlayerData()
    if data.job and Config.TowJobs[data.job.name] and data.job.onduty then lib.notify({ title = 'Home Town Tow', description = 'Road cleanup available: /accepttow ' .. c.id, type = 'inform' }) end
end)
RegisterCommand('accepttow', function(_, args) TriggerServerEvent('hometown_roadside:server:accept', tonumber(args[1])) end, false)
RegisterNetEvent('hometown_roadside:client:startAI', function(c)
    if ai then return end
    local target = NetworkGetEntityFromNetworkId(c.netId)
    if target == 0 then return end
    local truckModel, driverModel = joaat(Config.AITruck), joaat(Config.AIDriver)
    lib.requestModel(truckModel); lib.requestModel(driverModel)
    local coords, spawn = GetEntityCoords(target), GetOffsetFromEntityInWorldCoords(target, 0.0, -90.0, 0.0)
    local truck = CreateVehicle(truckModel, spawn.x, spawn.y, spawn.z, GetEntityHeading(target), true, true)
    local driver = CreatePedInsideVehicle(truck, 4, driverModel, -1, true, true)
    ai = { id = c.id, truck = truck, driver = driver }
    TaskVehicleDriveToCoordLongrange(driver, truck, coords.x, coords.y, coords.z, 18.0, 786603, 8.0)
    CreateThread(function()
        local deadline = GetGameTimer() + 120000
        while ai and GetGameTimer() < deadline and #(GetEntityCoords(truck) - coords) > 15.0 do Wait(2500) end
        if ai then TriggerServerEvent('hometown_roadside:server:completeAI', c.id); cleanup() end
    end)
end)
RegisterNetEvent('hometown_roadside:client:cancelAI', function(id) if ai and ai.id == id then cleanup() end end)
AddEventHandler('onResourceStop', function(r) if r == GetCurrentResourceName() then cleanup() end end)

CreateThread(function()
    while true do
        Wait(Config.ScanInterval * 1000)
        local now = os.time()
        for _, vehicle in ipairs(GetGamePool('CVehicle')) do
            if NetworkGetEntityIsNetworked(vehicle) and GetPedInVehicleSeat(vehicle, -1) == 0 then
                local netId = NetworkGetNetworkIdFromEntity(vehicle)
                firstSeenEmpty[netId] = firstSeenEmpty[netId] or now
                local destroyed = GetEntityHealth(vehicle) <= 0 or GetVehicleEngineHealth(vehicle) <= -4000.0
                TriggerServerEvent('hometown_roadside:server:observe', netId, firstSeenEmpty[netId], destroyed)
            end
        end
    end
end)
