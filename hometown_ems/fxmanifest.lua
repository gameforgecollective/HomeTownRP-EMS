fx_version 'cerulean'
game 'gta5'
lua54 'yes'
author 'Home Town RP'
description 'Qbox-native EMS workforce, volunteers, shifts and records'
version '0.2.0'
license 'MIT'
shared_scripts { '@ox_lib/init.lua', 'config.lua', '@hometown_ems_bridge/shared/contracts.lua' }
client_script 'client.lua'
server_scripts { '@oxmysql/lib/MySQL.lua', 'server.lua', 'server/checkin.lua', 'server/records.lua' }
dependencies { 'qbx_core', 'ox_lib', 'ox_target', 'oxmysql', 'hometown_ems_bridge' }
