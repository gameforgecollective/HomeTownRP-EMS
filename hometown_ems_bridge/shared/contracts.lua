HometownEMS = HometownEMS or {}
HometownEMS.Roles = {
    cfr = 1, volunteer_emt = 2, reserve_paramedic = 3, emt = 4,
    paramedic = 5, fto = 6, nurse = 6, doctor = 7, supervisor = 8, medical_director = 9
}
HometownEMS.Assignments = { field = true, hospital = true, command = true }
HometownEMS.TreatmentLevel = {
    cpr = 1, aed = 1, first_aid = 1, assess = 2, splint = 2,
    oxygen = 2, transport = 2, iv = 3, medication = 3, advanced_airway = 3
}

function HometownEMS.CanTreat(role, treatment)
    local roleLevel = HometownEMS.Roles[role] or 0
    local required = HometownEMS.TreatmentLevel[treatment]
    return required ~= nil and roleLevel >= required
end

