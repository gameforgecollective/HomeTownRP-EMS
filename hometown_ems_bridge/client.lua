RegisterNetEvent('hometown_ems_bridge:client:dispatch', function(payload)
    lib.notify({
        title = payload.code or 'EMS Dispatch',
        description = payload.message or 'Medical assistance requested',
        type = 'inform',
        duration = 8000
    })
end)
