fx_version 'cerulean'
game 'gta5'
lua54 'yes'

author 'MistGoat'
description 'PTFX Particle Placement & Tuning Tool'
version '1.0.0'

ui_page 'html/index.html'

files {
    'html/index.html',
    'html/index.js'
}

shared_scripts {
    '@ox_lib/init.lua',
    'cfg.lua'
}

client_scripts {
    'client.lua',
    'test_props2.lua',
}

dependency 'ox_lib'
