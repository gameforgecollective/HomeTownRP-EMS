lib.callback.register('hometown_ems:server:getRecord', function(source, citizenid)
    local ok = exports.hometown_ems_bridge:IsAuthorized(source, 'records')
    if not ok then return nil end
    local actor = exports.hometown_ems_bridge:GetMedicalProfile(source)
    local profile = MySQL.single.await('SELECT * FROM hometown_medical_profiles WHERE citizenid = ?', { citizenid })
    local encounters = MySQL.query.await('SELECT * FROM hometown_medical_encounters WHERE patient_citizenid = ? ORDER BY created_at DESC LIMIT 25', { citizenid })
    MySQL.insert('INSERT INTO hometown_medical_audit (actor_citizenid, patient_citizenid, action) VALUES (?, ?, ?)', { actor.citizenid, citizenid, 'view_record' })
    return { profile = profile, encounters = encounters }
end)

RegisterNetEvent('hometown_ems:server:updateProfile', function(citizenid, field, value)
    local src = source
    local ok, _, actor = exports.hometown_ems_bridge:IsAuthorized(src, 'records')
    if not ok or HometownEMS.Roles[actor.role] < HometownEMS.Roles.doctor then return end
    local columns = { allergies = true, conditions = true, prescriptions = true, alerts = true }
    if not columns[field] or type(value) ~= 'table' then return end
    MySQL.prepare(('INSERT INTO hometown_medical_profiles (citizenid, `%s`) VALUES (?, ?) ON DUPLICATE KEY UPDATE `%s` = VALUES(`%s`)'):format(field, field, field), { citizenid, json.encode(value) })
    MySQL.insert('INSERT INTO hometown_medical_audit (actor_citizenid, patient_citizenid, action, details) VALUES (?, ?, ?, ?)', { actor.citizenid, citizenid, 'update_profile', field })
end)

