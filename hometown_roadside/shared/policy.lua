HometownRoadside = HometownRoadside or {}
function HometownRoadside.Evaluate(s, now)
    if s.occupied then return false, 'occupied' end
    if s.protected then return false, 'protected' end
    if s.assigned then return false, 'assigned' end
    if (s.speed or 0) > 1.0 then return false, 'moving' end
    local age = now - (s.lastUsedAt or now)
    if age < (s.destroyed and Config.DestroyedSeconds or Config.AbandonedSeconds) then return false, 'recently_used' end
    return true
end
