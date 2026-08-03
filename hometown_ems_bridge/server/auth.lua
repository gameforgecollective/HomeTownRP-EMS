local sessions = {}

local function playerData(source)
    local player = exports.qbx_core:GetPlayer(source)
    return player and player.PlayerData, player
end

local function employedRole(job)
    if not job or (job.name ~= 'ambulance' and job.name ~= 'doctor') then return nil end
    local grade = tonumber(job.grade and job.grade.level) or 0
    if job.name == 'doctor' then return grade >= 4 and 'medical_director' or grade >= 2 and 'doctor' or 'nurse' end
    if grade >= 6 then return 'medical_director' end
    if grade >= 5 then return 'supervisor' end
    if grade >= 4 then return 'fto' end
    if grade >= 2 then return 'paramedic' end
    return 'emt'
end

local function profile(source)
    local data = playerData(source)
    if not data then return nil end
    local session = sessions[source]
    local role = session and session.role or employedRole(data.job)
    return { source = source, citizenid = data.citizenid, name = data.name,
        role = role, assignment = session and session.assignment,
        callsign = session and session.callsign, onDuty = session ~= nil or (data.job and data.job.onduty) }
end

exports('SetSession', function(source, value) sessions[source] = value end)
exports('GetMedicalProfile', profile)
exports('GetRoster', function() local out = {} for src in pairs(sessions) do out[#out + 1] = profile(src) end return out end)
exports('IsAuthorized', function(source, action, context)
    local p = profile(source)
    if not p or not p.onDuty or not p.role then return false, 'not_checked_in' end
    if action == 'command' and (HometownEMS.Roles[p.role] or 0) < HometownEMS.Roles.supervisor then return false, 'insufficient_rank' end
    if action == 'records' and (HometownEMS.Roles[p.role] or 0) < HometownEMS.Roles.emt then return false, 'insufficient_rank' end
    if action == 'treatment' and not HometownEMS.CanTreat(p.role, context and context.treatment) then return false, 'not_certified' end
    return true, nil, p
end)

AddEventHandler('playerDropped', function() sessions[source] = nil end)

