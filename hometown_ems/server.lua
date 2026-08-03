local cooldowns = {}

local function getLocation(id)
    for i = 1, #Config.Locations do
        if Config.Locations[i].id == id then return Config.Locations[i] end
    end
end

local function isNear(source, coords, maxDistance)
    local ped = GetPlayerPed(source)
    if ped == 0 then return false end
    return #(GetEntityCoords(ped) - vector3(coords.x, coords.y, coords.z)) <= maxDistance
end

local function onCooldown(source, key, seconds)
    cooldowns[source] = cooldowns[source] or {}
    local expires = cooldowns[source][key] or 0
    if os.time() < expires then return true end
    cooldowns[source][key] = os.time() + seconds
    return false
end

RegisterNetEvent('hometown_ems:server:toggleDuty', function(locationId)
    local source = source
    local location = getLocation(locationId)
    if not location or not isNear(source, location.duty, 4.0) then return end

    local allowed, player, job = exports.hometown_ems_bridge:IsEMS(source, false)
    if not allowed then return end

    exports.qbx_core:SetJobDuty(source, not job.onduty)
    exports.hometown_ems_bridge:Notify(source, job.onduty and 'You are now off duty.' or 'You are now on duty.', 'success')
    exports.hometown_ems_bridge:Audit('duty_toggle', source, ('new_state=%s'):format(tostring(not job.onduty)))
end)

RegisterNetEvent('hometown_ems:server:frontDeskRequest', function(locationId, requestId)
    local source = source
    local location = getLocation(locationId)
    if not location or not isNear(source, location.desk, 4.0) then return end

    local selected
    for i = 1, #Config.RequestTypes do
        if Config.RequestTypes[i].id == requestId then selected = Config.RequestTypes[i] break end
    end
    if not selected then return end

    local cooldown = requestId == 'recruitment' and Config.RecruitmentCooldown or Config.RequestCooldown
    if onCooldown(source, requestId, cooldown) then
        exports.hometown_ems_bridge:Notify(source, 'Please wait before submitting that request again.', 'error')
        return
    end

    local coords = GetEntityCoords(GetPlayerPed(source))
    exports.hometown_ems_bridge:DispatchCall({
        codeName = 'hospital_frontdesk', code = 'MED-DESK',
        message = selected.label .. ' at ' .. location.label,
        priority = selected.priority,
        coords = { x = coords.x, y = coords.y, z = coords.z },
        jobs = { 'ambulance', 'doctor' }
    })
    exports.hometown_ems_bridge:Notify(source, 'Your request was sent to on-duty medical staff.', 'success')
    exports.hometown_ems_bridge:Audit('frontdesk_request', source, ('location=%s request=%s'):format(locationId, requestId))
end)

AddEventHandler('playerDropped', function() cooldowns[source] = nil end)

