fx_version 'cerulean'
game 'gta5'
lua54 'yes'

author 'Mist & Gemini 🦾🤖'
description 'Advanced Object-to-Object Relative Layout & Attachment Tool'
version '1.0.0'

-- We use the same UI bridge for clipboard support
ui_page 'html/index.html'

files {
    'html/index.html',
    'html/index.js'
}

shared_scripts {
    "@ox_lib/init.lua",
    'cfg.lua'
}

client_scripts {
    'client.lua',
    'toaster.lua',
    'rampa_low.lua',
    -- 'test.lua',
}

dependency 'ox_lib'