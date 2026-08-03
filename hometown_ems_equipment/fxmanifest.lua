fx_version 'cerulean'
game 'gta5'
lua54 'yes'
author 'Home Town RP'
description 'Secure certification-aware EMS equipment and vehicle lockboxes'
version '0.2.0'
license 'MIT'
shared_scripts { '@ox_lib/init.lua', 'config.lua', '@hometown_ems_bridge/shared/contracts.lua', 'shared/catalog.lua' }
client_script 'client.lua'
server_script 'server.lua'
dependencies { 'qbx_core', 'ox_lib', 'ox_target', 'ox_inventory', 'hometown_ems_bridge' }
