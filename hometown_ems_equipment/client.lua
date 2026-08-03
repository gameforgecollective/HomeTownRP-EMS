local function normalizePlate(vehicle)
    return (GetVehicleNumberPlateText(vehicle) or ''):gsub('%s+', ''):upper()
end

local function allowedVehicle(vehicle)
    if not next(Config.AllowedVehicles) then return true end
    local model = GetEntityModel(vehicle)
    for name in pairs(Config.AllowedVehicles) do
        if model == joaat(name) then return true end
    end
    return false
end

exports.ox_target:addGlobalVehicle({
    {
        name = 'hometown_ems_vehicle_lockbox',
        label = 'Open medical lockbox',
        icon = 'fa-solid fa-box-medical',
        distance = Config.InteractionDistance,
        bones = { 'boot' },
        groups = Config.EMSJobs,
        canInteract = function(entity)
            return allowedVehicle(entity) and normalizePlate(entity) ~= ''
        end,
        onSelect = function(data)
            local vehicle = data.entity
            local plate = normalizePlate(vehicle)
            local netId = NetworkGetNetworkIdFromEntity(vehicle)
            local stashId = lib.callback.await('hometown_ems_equipment:server:authorize', false, plate, netId)
            if stashId then exports.ox_inventory:openInventory('stash', stashId) end
        end
    }
})

