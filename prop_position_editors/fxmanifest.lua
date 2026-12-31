fx_version 'cerulean'
game 'gta5'
lua54 'yes'

author 'Your Name'
description 'Advanced Prop Position Editor for FiveM - Visual tool for positioning props on vehicles with multi-language support'
version '2.1.0'
shared_scripts {
  "@ox_lib/init.lua",
  "@es_extended/imports.lua",
}
client_scripts {
    'config.lua',
    'client.lua',
    'test_spawn.lua'
}

ui_page 'html/index.html'

files {
    'html/index.html'
}

exports {
    'openEditor',
    'closeEditor',
    'getCurrentPosition',
    'getAllProps',
    'getSelectedProp'
}
