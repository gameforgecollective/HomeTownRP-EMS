local currentCall, patient, routeBlip
local function cleanup()
    if routeBlip then RemoveBlip(routeBlip); routeBlip = nil end
    if patient and DoesEntityExist(patient) then exports.ox_target:removeLocalEntity(patient); DeleteEntity(patient) end
    patient, currentCall = nil, nil
end
local function treatmentMenu()
    if not currentCall then return end
    local options = {}
    for _, treatment in ipairs({ 'assess', 'cpr', 'aed', 'first_aid', 'oxygen', 'splint', 'advanced_airway', 'transport' }) do
        options[#options + 1] = { title = treatment:gsub('_', ' '), onSelect = function()
            if lib.progressCircle({ duration = treatment == 'assess' and 5000 or 8000, label = 'Providing ' .. treatment:gsub('_', ' '), canCancel = true, disable = { move = true, car = true, combat = true } }) then
                TriggerServerEvent('hometown_medcalls:server:treat', currentCall.id, treatment)
            end
        end }
    end
    options[#options + 1] = { title = 'Complete patient care', icon = 'check', onSelect = function() TriggerServerEvent('hometown_medcalls:server:resolve', currentCall.id) end }
    lib.registerContext({ id = 'hometown_patient_treatment', title = currentCall.label, options = options })
    lib.showContext('hometown_patient_treatment')
end
RegisterNetEvent('hometown_medcalls:client:offer', function(call)
    lib.notify({ title = 'Home Town Medical', description = call.label .. ' available. Use /acceptmed ' .. call.id, type = 'inform' })
end)
RegisterCommand('acceptmed', function(_, args) TriggerServerEvent('hometown_medcalls:server:accept', tonumber(args[1])) end, false)
RegisterNetEvent('hometown_medcalls:client:start', function(call)
    cleanup(); currentCall = call
    lib.requestModel(call.model)
    patient = CreatePed(4, joaat(call.model), call.coords.x, call.coords.y, call.coords.z - 1.0, call.coords.w or 0.0, true, true)
    SetEntityAsMissionEntity(patient, true, true); SetBlockingOfNonTemporaryEvents(patient, true)
    TaskStartScenarioInPlace(patient, 'WORLD_HUMAN_SUNBATHE_BACK', 0, true)
    exports.ox_target:addLocalEntity(patient, { { name = 'hometown_patient_care', label = 'Open patient care', icon = 'fa-solid fa-kit-medical', distance = 2.0, onSelect = treatmentMenu } })
    routeBlip = AddBlipForCoord(call.coords.x, call.coords.y, call.coords.z)
    SetBlipSprite(routeBlip, 153); SetBlipColour(routeBlip, 1); SetBlipRoute(routeBlip, true)
    lib.notify({ description = call.label .. ' assigned to your unit.', type = 'inform' })
end)
RegisterNetEvent('hometown_medcalls:client:treatmentApplied', function(treatment) lib.notify({ description = treatment:gsub('_', ' ') .. ' completed.', type = 'success' }) end)
RegisterNetEvent('hometown_medcalls:client:finish', function(reward) cleanup(); lib.notify({ description = ('Patient stabilized. Shift credit: $%s'):format(reward), type = 'success' }) end)
AddEventHandler('onResourceStop', function(resource) if resource == GetCurrentResourceName() then cleanup() end end)
