Config = {}
Config.Debug = false
Config.EMSJobs = { ambulance = true, doctor = true }
Config.CallCooldown = 180
Config.MinimumTreatmentSeconds = 20
Config.CompletionDistance = 12.0
Config.PaymentAccount = 'bank'
Config.DirectorInterval = 60
Config.MaxActiveCalls = 3
Config.AcceptanceTimeout = 90
Config.MainHospital = vec4(307.22, -595.31, 43.28, 70.0)
Config.AIFallback = { enabled = true, ambulance = 'ambulance', medic = 's_m_m_paramedic_01', ambulanceFee = 350, hospitalFee = 250 }

Config.Scenarios = {
    { label = 'Unconscious civilian', model = 'a_m_m_business_01', animation = 'dead', reward = { 250, 400 } },
    { label = 'Injured construction worker', model = 's_m_y_construct_01', animation = 'WORLD_HUMAN_SUNBATHE_BACK', reward = { 300, 450 } },
    { label = 'Collapsed pedestrian', model = 'a_f_y_business_02', animation = 'dead', reward = { 250, 400 } }
}

Config.CallLocations = {
    vec4(267.85, -1032.10, 29.37, 70.0),
    vec4(-544.48, -204.12, 38.22, 210.0),
    vec4(1153.73, -1527.01, 34.84, 330.0),
    vec4(-1247.14, -1475.16, 4.35, 125.0),
    vec4(1690.62, 3581.32, 35.62, 210.0)
}
