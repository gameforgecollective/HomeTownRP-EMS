Config = {}
Config.Debug = false
Config.EMSJobs = { ambulance = 0, doctor = 0 }
Config.RecruitmentCooldown = 300
Config.RequestCooldown = 60

Config.Locations = {
    {
        id = 'pillbox',
        label = 'Pillbox Medical Center',
        desk = vec4(308.12, -595.33, 43.28, 70.0),
        duty = vec3(311.16, -597.09, 43.28),
        ped = 's_m_m_doctor_01'
    }
}

Config.RequestTypes = {
    { id = 'non_emergency', label = 'Request non-emergency assistance', priority = 3 },
    { id = 'patient_transport', label = 'Request patient transport', priority = 2 },
    { id = 'recruitment', label = 'Ask about EMS recruitment', priority = 3 }
}
