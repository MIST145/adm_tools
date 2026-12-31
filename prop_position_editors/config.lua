-- config.lua
-- Configurações centralizadas para o Prop Position Editor
-- Centralized configuration for Prop Position Editor

Config = {}

-- =====================================================
-- CONFIGURAÇÕES GERAIS / GENERAL SETTINGS
-- =====================================================
Config.Debug = false
Config.DefaultPropModel = "prop_money_bag_01"
Config.DefaultVehicleModel = "stockade"
Config.Language = 'en' -- 'pt' para português, 'en' para inglês

-- =====================================================
-- CONTROLES E TECLAS / CONTROLS AND KEYS
-- =====================================================
Config.Keybinding = {
    key = 'F7',
    command = 'proped',
    description = 'Toggle Prop Position Editor'
}

-- =====================================================
-- LIMITES E VALORES / LIMITS AND VALUES
-- =====================================================
Config.Limits = {
    position = {min = -15.0, max = 15.0},
    rotation = {min = -180.0, max = 180.0},
    modelRequestTimeout = 50,
    modelRequestDelay = 100,
    extrasRange = {min = 0, max = 20}
}

-- =====================================================
-- CONFIGURAÇÕES DE ATTACHMENT / ATTACHMENT SETTINGS
-- =====================================================
Config.AttachmentSettings = {
    boneIndex = 0,
    useSoftPinning = false,
    collision = false,
    isPed = true,
    vertexIndex = false,
    fixedRot = 2,
    p9 = true
}

-- =====================================================
-- MODELOS DE VEÍCULOS / VEHICLE MODELS
-- =====================================================
Config.VehicleModels = {
    {name = "Blockade", hash = "blockade"},
    {name = "G6 Stockade", hash = "g6stockade"},
    {name = "G6 Speedo", hash = "g6speedo"},
    {name = "Stockade 2", hash = "stockade2"},
    {name = "CHF Brick", hash = "chfbrick"},
    {name = "LL Steed", hash = "llsteed"},
    {name = "LL Securicar", hash = "llsecuricar"},
    {name = "Stockade", hash = "stockade"},
    {name = "Mule", hash = "mule"},
    {name = "Pounder", hash = "pounder"},
    {name = "Benson", hash = "benson"},
    {name = "Phantom", hash = "phantom"}
}

-- =====================================================
-- MODELOS DE PROPS / PROP MODELS
-- =====================================================
Config.PropModels = {
    {name = "Gruppe6 Case", hash = "m23_1_prop_m31_cashbox_01a"},
    {name = "Cashpile", hash = "bkr_prop_moneypack_01a"},
    {name = "Cashpile1", hash = "bkr_prop_moneypack_02a"},
    {name = "Cashpile2", hash = "bkr_prop_moneypack_03a"},
    {name = "Cashpile3", hash = "ex_prop_exec_cashpile"},
    {name = "Money Bag", hash = "prop_money_bag_01"},
    {name = "Cardboard Box", hash = "prop_cardbordbox_01a"},
    {name = "Metal Box", hash = "prop_toolchest_01"},
    {name = "Barrel", hash = "prop_barrel_01a"},
    {name = "Crate", hash = "prop_fruit_crepe_01"},
    {name = "steak", hash = "steak"},
    {name = "bacon", hash = "sandwich_bacon"},
    {name = "bread", hash = "sandwich_bread"},
    {name = "cheese", hash = "sandwich_cheese"},
    {name = "egg", hash = "sandwich_egg"},
    {name = "lettuce", hash = "sandwich_lettuce"},
    {name = "mush", hash = "sandwich_mush"},
    {name = "onion", hash = "sandwich_onion"},
    {name = "sandwich small", hash = "sandwich_small"}
    -- {name = "🥩", hash = "steak"},
    -- {name = "🥓", hash = "sandwich_bacon"},
    -- {name = "🍞", hash = "sandwich_bread"},
    -- {name = "🧀", hash = "sandwich_cheese"},
    -- {name = "🍳", hash = "sandwich_egg"},
    -- {name = "🥬", hash = "sandwich_lettuce"},
    -- {name = "🍄", hash = "sandwich_mush"},
    -- {name = "🧅", hash = "sandwich_onion"},
    -- {name = "🥪", hash = "sandwich_small"},
}

-- =====================================================
-- CONFIGURAÇÕES DE SLIDER / SLIDER SETTINGS
-- =====================================================
Config.Sliders = {
    position = {
        min = -15,
        max = 15,
        step = 0.01
    },
    rotation = {
        min = -180,
        max = 180,
        step = 0.1
    }
}

-- =====================================================
-- CONFIGURAÇÕES DE NOTIFICAÇÃO / NOTIFICATION SETTINGS
-- =====================================================
Config.Notifications = {
    duration = 3000, -- milliseconds
    types = {
        success = 'success',
        error = 'error',
        info = 'info'
    }
}

-- =====================================================
-- CONFIGURAÇÕES DE ESTILO / STYLE SETTINGS
-- =====================================================
Config.Style = {
    colors = {
        primary = "#0026fd",
        secondary = "#04f072",
        danger = "#f10606",
        warning = "#d69e2e",
        success = "#04f072"
    },
    container = {
        fullWidth = "900px",
        minimizedWidth = "420px"
    }
}

-- =====================================================
-- TEXTOS MULTI-IDIOMA / MULTI-LANGUAGE TEXTS
-- =====================================================
Config.Languages = {
    pt = {
        -- Mensagens de erro
        errors = {
            noVehicleFirst = "Crie um veículo primeiro!",
            modelNotFound = "Modelo não encontrado: %s",
            vehicleModelNotFound = "Modelo de veículo não encontrado: %s",
            propModelNotFound = "Modelo de prop não encontrado: %s",
            noVehicleAvailable = "Nenhum veículo disponível",
            selectVehicleFirst = "Selecciona um modelo de veículo primeiro!",
            selectPropFirst = "Selecciona um modelo de prop primeiro!",
            validVehicleModel = "Digite um modelo de veículo válido!",
            validPropModel = "Digite um modelo de prop válido!",
            noPropSelected = "Nenhum prop selecionado!",
            propNotFound = "Prop selecionado não encontrado",
            failedToSelect = "Falha ao selecionar prop",
            errorDeleting = "Erro ao apagar prop",
            invalidIndex = "invalid_index"
        },
        -- Mensagens de sucesso
        success = {
            vehicleCreated = "Veículo %s criado!",
            propCreated = "Prop criado: %s (índice %s)",
            propSelected = "Prop %s selecionado (índice %s)",
            customVehicleAdded = "Modelo personalizado \"%s\" adicionado!",
            customPropAdded = "Modelo personalizado \"%s\" adicionado!",
            codeGenerated = "Código gerado e copiado para a área de transferência!",
            positionReset = "Posição reiniciada!"
        },
        -- Mensagens informativas
        info = {
            doorsOpen = "Portas abertas",
            doorsClosed = "Portas fechadas",
            vehicleDeleted = "Veículo apagado!",
            propDeleted = "Prop apagado",
            allDeleted = "Tudo apagado!",
            movementToggle = "Prima Left Shift para alternar entre interface e movimento",
            movementEnabled = "Modo de movimento ativado - prima Left Shift novamente para voltar à interface",
            interfaceEnabled = "Modo de interface ativado"
        },
        -- Geração de código
        generation = {
            noData = "Sem props ou veículo para gerar código.",
            comment = "Generated by Prop Position Editor (multi-prop)",
            functionName = "AttachPropsToVehicle",
            propComment = "Prop %d: %s",
            vehicleComment = "Vehicle Model: %s (Hash: %d)",
            nothingToGenerate = "Nada para gerar."
        },
        -- Interface do utilizador
        ui = {
            title = "Configurador de Posição de Props",
            buttons = {
                minimize = "Minimizar",
                maximize = "Maximizar",
                close = "Fechar"
            },
            sections = {
                vehicle = "🚛 Veículo",
                prop = "📦 Prop",
                position = "📍 Posição",
                rotation = "🔄 Rotação",
                deleteAll = "🗑️ Apagar Tudo",
                codeGeneration = "💻 Código Gerado"
            },
            labels = {
                vehicleModel = "Modelo do Veículo:",
                propModel = "Modelo do Prop:",
                propsCreated = "Props Criados:",
                customVehicle = "Modelo personalizado",
                customProp = "Modelo personalizado",
                selectVehicle = "Selecionar veículo...",
                selectProp = "Selecionar prop...",
                noProps = "Nenhum prop",
                xPos = "X-Pos:",
                yPos = "Y-Pos:",
                zPos = "Z-Pos:",
                xRot = "X-Rot:",
                yRot = "Y-Rot:",
                zRot = "Z-Rot:"
            },
            buttons_text = {
                createVehicle = "Criar Veículo",
                deleteVehicle = "Apagar",
                openCloseDoors = "Abrir/Fechar Portas",
                createProp = "Criar Prop",
                deleteSelectedProp = "Apagar Prop Selecionado",
                duplicateProp = "Duplicar Prop",
                resetPosition = "🔄 Reiniciar Posição",
                generateCode = "Gerar Código",
                deleteAll = "🗑️ Apagar Tudo (Veículo + Props)",
                use = "Usar"
            },
            placeholders = {
                customVehicle = "Modelo personalizado",
                customProp = "Modelo personalizado"
            },
            codeOutput = "-- O código será gerado aqui..."
        }
    },
    en = {
        -- Error messages
        errors = {
            noVehicleFirst = "Create a vehicle first!",
            modelNotFound = "Model not found: %s",
            vehicleModelNotFound = "Vehicle model not found: %s",
            propModelNotFound = "Prop model not found: %s",
            noVehicleAvailable = "No vehicle available",
            selectVehicleFirst = "Select a vehicle model first!",
            selectPropFirst = "Select a prop model first!",
            validVehicleModel = "Enter a valid vehicle model!",
            validPropModel = "Enter a valid prop model!",
            noPropSelected = "No prop selected!",
            propNotFound = "Selected prop not found",
            failedToSelect = "Failed to select prop",
            errorDeleting = "Error deleting prop",
            invalidIndex = "invalid_index"
        },
        -- Success messages
        success = {
            vehicleCreated = "Vehicle %s created!",
            propCreated = "Prop created: %s (index %s)",
            propSelected = "Prop %s selected (index %s)",
            customVehicleAdded = "Custom model \"%s\" added!",
            customPropAdded = "Custom model \"%s\" added!",
            codeGenerated = "Code generated and copied to clipboard!",
            positionReset = "Position reset!"
        },
        -- Info messages
        info = {
            doorsOpen = "Doors opened",
            doorsClosed = "Doors closed",
            vehicleDeleted = "Vehicle deleted!",
            propDeleted = "Prop deleted",
            allDeleted = "Everything deleted!",
            movementToggle = "Press Left Shift to toggle between interface and movement",
            movementEnabled = "Movement mode enabled - press Left Shift again to return to interface",
            interfaceEnabled = "Interface mode enabled"
        },
        -- Code generation
        generation = {
            noData = "No props or vehicle to generate code.",
            comment = "Generated by Prop Position Editor (multi-prop)",
            functionName = "AttachPropsToVehicle",
            propComment = "Prop %d: %s",
            vehicleComment = "Vehicle Model: %s (Hash: %d)",
            nothingToGenerate = "Nothing to generate."
        },
        -- User interface
        ui = {
            title = "Prop Position Editor",
            buttons = {
                minimize = "Minimize",
                maximize = "Maximize",
                close = "Close"
            },
            sections = {
                vehicle = "🚛 Vehicle",
                prop = "📦 Prop",
                position = "📍 Position",
                rotation = "🔄 Rotation",
                deleteAll = "🗑️ Delete All",
                codeGeneration = "💻 Generated Code"
            },
            labels = {
                vehicleModel = "Vehicle Model:",
                propModel = "Prop Model:",
                propsCreated = "Created Props:",
                customVehicle = "Custom model",
                customProp = "Custom model",
                selectVehicle = "Select vehicle...",
                selectProp = "Select prop...",
                noProps = "No props",
                xPos = "X-Pos:",
                yPos = "Y-Pos:",
                zPos = "Z-Pos:",
                xRot = "X-Rot:",
                yRot = "Y-Rot:",
                zRot = "Z-Rot:"
            },
            buttons_text = {
                createVehicle = "Create Vehicle",
                deleteVehicle = "Delete",
                openCloseDoors = "Open/Close Doors",
                createProp = "Create Prop",
                deleteSelectedProp = "Delete Selected Prop",
                duplicateProp = "Duplicate Prop",
                resetPosition = "🔄 Reset Position",
                generateCode = "Generate Code",
                deleteAll = "🗑️ Delete All (Vehicle + Props)",
                use = "Use"
            },
            placeholders = {
                customVehicle = "Custom model",
                customProp = "Custom model"
            },
            codeOutput = "-- Code will be generated here..."
        }
    }
}

-- =====================================================
-- FUNÇÃO AUXILIAR PARA OBTER TEXTOS / HELPER FUNCTION TO GET TEXTS
-- =====================================================
function Config.GetText(category, key, ...)
    local lang = Config.Languages[Config.Language] or Config.Languages['en']
    local text = lang[category] and lang[category][key] or (Config.Languages['en'][category] and Config.Languages['en'][category][key]) or key
    
    if ... then
        return string.format(text, ...)
    end
    return text
end

-- Função para obter todos os textos da UI
function Config.GetUITexts()
    local lang = Config.Languages[Config.Language] or Config.Languages['en']
    return lang.ui or Config.Languages['en'].ui
end