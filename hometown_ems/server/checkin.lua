local activeCallsigns = {}

local function nearDesk(source, locationId)
    local ped = GetPlayerPed(source)
    if ped == 0 then return false end
    for i = 1, #Config.Locations do
        local location = Config.Locations[i]
        if location.id == locationId then return #(GetEntityCoords(ped) - location.desk.xyz) <= 5.0 end
    end
    return false
end

RegisterNetEvent('hometown_ems:server:checkIn', function(locationId, role, assignment, callsign)
    local src = source
    if not nearDesk(src, locationId) or not HometownEMS.Roles[role] or not HometownEMS.Assignments[assignment] then return end
    callsign = tostring(callsign or ''):upper():sub(1, 20):gsub('[^A-Z0-9%-]', '')
    if #callsign < 2 or activeCallsigns[callsign] then return exports.hometown_ems_bridge:Notify(src, 'That callsign is unavailable.', 'error') end
    local data = exports.qbx_core:GetPlayer(src)
    if not data then return end
    local job = data.PlayerData.job
    local employed = job and (job.name == 'ambulance' or job.name == 'doctor')
    if employed then
        local grade = tonumber(job.grade and job.grade.level) or 0
        local maxRole = job.name == 'doctor' and (grade >= 4 and 'medical_director' or grade >= 2 and 'doctor' or 'nurse')
            or (grade >= 6 and 'medical_director' or grade >= 5 and 'supervisor' or grade >= 4 and 'fto' or grade >= 2 and 'paramedic' or 'emt')
        if HometownEMS.Roles[role] > HometownEMS.Roles[maxRole] then
            return exports.hometown_ems_bridge:Notify(src, 'Your employed grade does not authorize that role.', 'error')
        end
    end
    if not employed and role ~= 'cfr' then
        local rows = MySQL.query.await('SELECT certification FROM hometown_ems_certifications WHERE citizenid = ? AND status = ? AND (expires_at IS NULL OR expires_at > NOW())', { data.PlayerData.citizenid, 'active' })
        local certified = false for i = 1, #rows do if rows[i].certification == role then certified = true break end end
        if not certified then return exports.hometown_ems_bridge:Notify(src, 'That certification has not been approved.', 'error') end
    end
    activeCallsigns[callsign] = src
    exports.hometown_ems_bridge:SetSession(src, { role = role, assignment = assignment, callsign = callsign })
    if employed and not job.onduty then exports.qbx_core:SetJobDuty(src, true) end
    MySQL.insert('INSERT INTO hometown_ems_shifts (citizenid, role, assignment, callsign) VALUES (?, ?, ?, ?)', { data.PlayerData.citizenid, role, assignment, callsign })
    exports.hometown_ems_bridge:Notify(src, ('Checked in as %s (%s).'):format(role, callsign), 'success')
end)

RegisterNetEvent('hometown_ems:server:checkOut', function()
    local src = source
    local profile = exports.hometown_ems_bridge:GetMedicalProfile(src)
    if profile and profile.callsign then activeCallsigns[profile.callsign] = nil end
    exports.hometown_ems_bridge:SetSession(src, nil)
    if profile then MySQL.update('UPDATE hometown_ems_shifts SET ended_at = NOW() WHERE citizenid = ? AND ended_at IS NULL', { profile.citizenid }) end
end)

AddEventHandler('playerDropped', function()
    local profile = exports.hometown_ems_bridge:GetMedicalProfile(source)
    if profile and profile.callsign then activeCallsigns[profile.callsign] = nil end
end)
