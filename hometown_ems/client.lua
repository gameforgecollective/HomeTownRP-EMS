local spawnedPeds = {}

local function openFrontDesk(location)
    local options = {}
    options[#options + 1] = {
        title = 'Check in for medical service',
        icon = 'user-doctor',
        onSelect = function()
            local input = lib.inputDialog('Home Town Medical Check-In', {
                { type = 'select', label = 'Role', required = true, options = {
                    { value = 'cfr', label = 'Community First Responder' },
                    { value = 'volunteer_emt', label = 'Volunteer EMT' },
                    { value = 'reserve_paramedic', label = 'Reserve Paramedic' },
                    { value = 'emt', label = 'EMT' }, { value = 'paramedic', label = 'Paramedic' },
                    { value = 'nurse', label = 'Nurse' }, { value = 'doctor', label = 'Doctor' },
                    { value = 'supervisor', label = 'Supervisor' }
                } },
                { type = 'select', label = 'Assignment', required = true, options = {
                    { value = 'field', label = 'Field EMS' }, { value = 'hospital', label = 'Hospital' }, { value = 'command', label = 'Command' }
                } },
                { type = 'input', label = 'Callsign', required = true, min = 2, max = 20 }
            })
            if input then TriggerServerEvent('hometown_ems:server:checkIn', location.id, input[1], input[2], input[3]) end
        end
    }
    options[#options + 1] = { title = 'End medical shift', icon = 'right-from-bracket', onSelect = function() TriggerServerEvent('hometown_ems:server:checkOut') end }
    for i = 1, #Config.RequestTypes do
        local request = Config.RequestTypes[i]
        options[#options + 1] = {
            title = request.label,
            icon = request.id == 'recruitment' and 'user-plus' or 'briefcase-medical',
            onSelect = function()
                TriggerServerEvent('hometown_ems:server:frontDeskRequest', location.id, request.id)
            end
        }
    end

    lib.registerContext({
        id = ('hometown_ems_desk_%s'):format(location.id),
        title = location.label,
        options = options
    })
    lib.showContext(('hometown_ems_desk_%s'):format(location.id))
end

CreateThread(function()
    for i = 1, #Config.Locations do
        local location = Config.Locations[i]
        lib.requestModel(location.ped)
        local ped = CreatePed(0, joaat(location.ped), location.desk.x, location.desk.y, location.desk.z - 1.0, location.desk.w, false, false)
        SetEntityInvincible(ped, true)
        FreezeEntityPosition(ped, true)
        SetBlockingOfNonTemporaryEvents(ped, true)
        spawnedPeds[#spawnedPeds + 1] = ped

        exports.ox_target:addLocalEntity(ped, {
            {
                name = ('hometown_ems_frontdesk_%s'):format(location.id),
                label = 'Speak to front desk',
                icon = 'fa-solid fa-hospital-user',
                distance = 2.0,
                onSelect = function() openFrontDesk(location) end
            }
        })

        exports.ox_target:addSphereZone({
            coords = location.duty,
            radius = 1.0,
            debug = Config.Debug,
            options = {
                {
                    name = ('hometown_ems_duty_%s'):format(location.id),
                    label = 'Toggle EMS duty',
                    icon = 'fa-solid fa-user-doctor',
                    groups = Config.EMSJobs,
                    onSelect = function()
                        TriggerServerEvent('hometown_ems:server:toggleDuty', location.id)
                    end
                }
            }
        })
    end
end)

AddEventHandler('onResourceStop', function(resource)
    if resource ~= GetCurrentResourceName() then return end
    for i = 1, #spawnedPeds do
        if DoesEntityExist(spawnedPeds[i]) then DeleteEntity(spawnedPeds[i]) end
    end
end)
