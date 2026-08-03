local fallback

local function cleanup()
    if not fallback then return end
    for _, entity in ipairs({ fallback.medic, fallback.ambulance }) do if entity and DoesEntityExist(entity) then DeleteEntity(entity) end end
    fallback = nil
end

RegisterNetEvent('hometown_medcalls:client:startFallback', function(data)
    if fallback then return end
    local ambulanceModel, medicModel = joaat(data.ambulance), joaat(data.medic)
    lib.requestModel(ambulanceModel); lib.requestModel(medicModel)
    local spawn = GetOffsetFromCoordAndHeadingInWorldCoords(data.coords.x, data.coords.y, data.coords.z, data.coords.w or 0.0, 0.0, -80.0, 0.0)
    local vehicle = CreateVehicle(ambulanceModel, spawn.x, spawn.y, spawn.z, data.coords.w or 0.0, true, true)
    local medic = CreatePedInsideVehicle(vehicle, 4, medicModel, -1, true, true)
    fallback = { id = data.id, ambulance = vehicle, medic = medic }
    TaskVehicleDriveToCoordLongrange(medic, vehicle, data.coords.x, data.coords.y, data.coords.z, 20.0, 786603, 8.0)
    CreateThread(function()
        local deadline = GetGameTimer() + 120000
        while fallback and GetGameTimer() < deadline and #(GetEntityCoords(vehicle) - data.coords.xyz) > 18.0 do Wait(2000) end
        if not fallback then return end
        TaskVehicleDriveToCoordLongrange(medic, vehicle, data.hospital.x, data.hospital.y, data.hospital.z, 22.0, 786603, 8.0)
        deadline = GetGameTimer() + 180000
        while fallback and GetGameTimer() < deadline and #(GetEntityCoords(vehicle) - data.hospital.xyz) > 20.0 do Wait(2500) end
        if fallback then TriggerServerEvent('hometown_medcalls:server:fallbackComplete', data.id); cleanup() end
    end)
end)

RegisterNetEvent('hometown_medcalls:client:cancelFallback', function(callId) if fallback and fallback.id == callId then cleanup() end end)
AddEventHandler('onResourceStop', function(resource) if resource == GetCurrentResourceName() then cleanup() end end)

RegisterNetEvent('hometown_medcalls:client:startPlayerFallback', function(data)
    if fallback then return end
    local ambulanceModel, medicModel = joaat(data.ambulance), joaat(data.medic)
    lib.requestModel(ambulanceModel); lib.requestModel(medicModel)
    local spawn = GetOffsetFromCoordAndHeadingInWorldCoords(data.coords.x, data.coords.y, data.coords.z, GetEntityHeading(cache.ped), 0.0, -80.0, 0.0)
    local vehicle = CreateVehicle(ambulanceModel, spawn.x, spawn.y, spawn.z, GetEntityHeading(cache.ped), true, true)
    local medic = CreatePedInsideVehicle(vehicle, 4, medicModel, -1, true, true)
    fallback = { id = 'player', ambulance = vehicle, medic = medic }
    TaskVehicleDriveToCoordLongrange(medic, vehicle, data.coords.x, data.coords.y, data.coords.z, 20.0, 786603, 8.0)
    CreateThread(function()
        local deadline = GetGameTimer() + 120000
        while fallback and GetGameTimer() < deadline and #(GetEntityCoords(vehicle) - data.coords.xyz) > 18.0 do Wait(2000) end
        if fallback then TriggerServerEvent('hometown_medcalls:server:playerFallbackComplete') end
    end)
end)

RegisterNetEvent('hometown_medcalls:client:finishPlayerFallback', function(hospital, fee)
    SetEntityCoords(cache.ped, hospital.x, hospital.y, hospital.z, false, false, false, false)
    SetEntityHeading(cache.ped, hospital.w)
    lib.notify({ title = 'Home Town Medical', description = ('Local transport and hospital care: $%s'):format(fee), type = 'success' })
    cleanup()
end)
