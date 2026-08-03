local registered = {}

local function normalizePlate(plate)
    if type(plate) ~= 'string' then return nil end
    local normalized = plate:gsub('%s+', ''):upper():sub(1, 12)
    if normalized == '' or not normalized:match('^[%w%-]+$') then return nil end
    return normalized
end

lib.callback.register('hometown_ems_equipment:server:authorize', function(source, rawPlate, netId)
    if not exports.hometown_ems_bridge:IsEMS(source, true) then return false end
    local plate = normalizePlate(rawPlate)
    if not plate or type(netId) ~= 'number' then return false end

    local vehicle = NetworkGetEntityFromNetworkId(netId)
    local ped = GetPlayerPed(source)
    if vehicle == 0 or ped == 0 or GetEntityType(vehicle) ~= 2 then return false end
    if #(GetEntityCoords(ped) - GetEntityCoords(vehicle)) > Config.ServerValidationDistance then return false end
    if normalizePlate(GetVehicleNumberPlateText(vehicle)) ~= plate then return false end

    local stashId = 'hometown_ems_vehicle_' .. plate
    if not registered[stashId] then
        exports.ox_inventory:RegisterStash(stashId, Config.LockboxLabel .. ' [' .. plate .. ']', Config.Slots, Config.MaxWeight, false, Config.EMSJobs)
        registered[stashId] = true
    end
    exports.hometown_ems_bridge:Audit('lockbox_open', source, ('plate=%s'):format(plate))
    return stashId
end)

