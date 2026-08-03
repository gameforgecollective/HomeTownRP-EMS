fx_version 'cerulean'
game 'gta5'
lua54 'yes'
author 'Home Town RP'
description 'Population-aware medical calls and local ambulance fallback'
version '0.2.0'
license 'MIT'
shared_scripts { '@ox_lib/init.lua', 'config.lua', '@hometown_ems_bridge/shared/contracts.lua', 'shared/scenarios.lua' }
client_scripts { 'client.lua', 'client/fallback.lua' }
server_scripts { '@oxmysql/lib/MySQL.lua', 'server/director.lua', 'server/fallback.lua' }
dependencies { 'qbx_core', 'ox_lib', 'ox_target', 'oxmysql', 'hometown_ems_bridge' }
