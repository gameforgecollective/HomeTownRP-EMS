fx_version 'cerulean'
game 'gta5'
lua54 'yes'
author 'Home Town RP'
description 'Shared Qbox bridge for the Home Town EMS suite'
version '0.2.0'
license 'MIT'
shared_scripts { '@ox_lib/init.lua', 'config.lua', 'shared/contracts.lua' }
client_script 'client.lua'
server_scripts { 'server.lua', 'server/auth.lua' }
dependencies { 'qbx_core', 'ox_lib' }
