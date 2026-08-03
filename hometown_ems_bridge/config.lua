Config = {}

Config.Debug = false
Config.EMSJobs = {
    ambulance = true,
    doctor = true
}

-- Supported values: 'none', 'ps-dispatch', 'custom'.
Config.Dispatch = 'none'
Config.CustomDispatchEvent = 'hometown_ems:dispatch:custom'
Config.AuditWebhook = '' -- Keep blank to disable Discord audit logging.

