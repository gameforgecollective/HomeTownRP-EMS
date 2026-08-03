fx_version 'cerulean'
game 'gta5'
lua54 'yes'
author 'Home Town RP'
description 'Human-first roadside cleanup with local tow fallback'
version '0.1.0'
license 'MIT'
shared_scripts { '@ox_lib/init.lua', 'config.lua', 'shared/policy.lua' }
client_script 'client/main.lua'
server_scripts { '@oxmysql/lib/MySQL.lua', 'server/main.lua' }
dependencies { 'qbx_core', 'ox_lib', 'oxmysql' }
