Config = {}
Config.Debug = false
Config.EMSJobs = { ambulance = 0, doctor = 0 }
Config.LockboxLabel = 'Ambulance Medical Lockbox'
Config.Slots = 30
Config.MaxWeight = 100000
Config.InteractionDistance = 2.5
Config.ServerValidationDistance = 6.0

-- Empty means any vehicle may expose the target, while server-side EMS access still applies.
-- For production, list your ambulance model names.
Config.AllowedVehicles = {
    ambulance = true
}

