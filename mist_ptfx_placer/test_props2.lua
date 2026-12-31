local ESX = exports['es_extended']:getSharedObject()

-- ─────────────────────────────────────────────
--  Estado dos props
-- ─────────────────────────────────────────────
local props = {
    mesa    = nil,
    maquina = nil,
    copo    = nil,
    chavena = nil,
}

local fx = {
    sumo_active   = false,
    cafe_active   = false,
    fanta_active  = false,
    sprite_active = false,
}

-- ─────────────────────────────────────────────
--  Utilitários
-- ─────────────────────────────────────────────

--- Faz spawn de um prop estático nas coordenadas indicadas.
---@param model string  Nome do modelo
---@param coords vector3
---@param heading? number  Heading em graus (default 0.0)
---@return number  Handle da entidade criada
local function SpawnProp(model, coords, heading)
    local hash = GetHashKey(model)
    RequestModel(hash)
    while not HasModelLoaded(hash) do
        Wait(10)
    end
    local obj = CreateObject(hash, coords.x, coords.y, coords.z, true, true, false)
    SetEntityHeading(obj, heading or 0.0)
    FreezeEntityPosition(obj, true)
    PlaceObjectOnGroundProperly(obj)
    SetModelAsNoLongerNeeded(hash)
    return obj
end

--- Spawn de um prop sem posição fixa (para depois ser attached).
---@param model string
---@return number
local function SpawnPropForAttach(model)
    local hash = GetHashKey(model)
    RequestModel(hash)
    while not HasModelLoaded(hash) do
        Wait(10)
    end
    local obj = CreateObject(hash, 0.0, 0.0, 0.0, true, true, false)
    SetModelAsNoLongerNeeded(hash)
    return obj
end

--- Apaga um prop se existir e devolve nil.
---@param handle number|nil
---@return nil
local function RemoveProp(handle)
    if handle and DoesEntityExist(handle) then
        DeleteObject(handle)
    end
    return nil
end

-- ─────────────────────────────────────────────
--  Handlers de cada opção
-- ─────────────────────────────────────────────

local function ToggleMesa()
    if props.mesa then
        props.mesa = RemoveProp(props.mesa)
        lib.notify({ title = 'Mesa', description = 'Mesa removida.', type = 'info' })
    else
        props.mesa = SpawnProp('prop_table_03b', vec3(1763.264526, 3013.414307, 63.634251))
        lib.notify({ title = 'Mesa', description = 'Mesa criada.', type = 'success' })
    end
end

local function ToggleMaquina()
    if props.maquina then
        -- Ao remover a máquina, remove também o que está preso a ela
        props.copo    = RemoveProp(props.copo)
        props.chavena = RemoveProp(props.chavena)
        props.maquina = RemoveProp(props.maquina)
        lib.notify({ title = 'Máquina', description = 'Máquina (e acessórios) removida.', type = 'info' })
    else
        if not (props.mesa and DoesEntityExist(props.mesa)) then
            lib.notify({ title = 'Máquina', description = 'Tens de criar a Mesa primeiro!', type = 'error' })
            return
        end
        local maquina = SpawnPropForAttach('prop_juice_dispenser')
        AttachEntityToEntity(
            maquina, props.mesa,
            0,
             0.0450, -0.3300, 0.4000,
             0.30,    0.00,   -2.60,
            false, false, false, false, 2, true
        )
        props.maquina = maquina
        lib.notify({ title = 'Máquina', description = 'Máquina colocada na mesa.', type = 'success' })
    end
end

local function ToggleCopo()
    if props.copo then
        props.copo = RemoveProp(props.copo)
        lib.notify({ title = 'Copo', description = 'Copo removido.', type = 'info' })
    else
        if not (props.maquina and DoesEntityExist(props.maquina)) then
            lib.notify({ title = 'Copo', description = 'Tens de criar a Máquina primeiro!', type = 'error' })
            return
        end
        local copo = SpawnPropForAttach('prop_food_juice02')
        AttachEntityToEntity(
            copo, props.maquina,
            0,
            -0.1150, -0.2100, 0.1000,
             0.00,    0.00,  -16.20,
            false, false, false, false, 2, true
        )
        props.copo = copo
        lib.notify({ title = 'Copo', description = 'Copo colocado na máquina.', type = 'success' })
    end
end

local function ToggleChavena()
    if props.chavena then
        props.chavena = RemoveProp(props.chavena)
        lib.notify({ title = 'Chávena', description = 'Chávena removida.', type = 'info' })
    else
        if not (props.maquina and DoesEntityExist(props.maquina)) then
            lib.notify({ title = 'Chávena', description = 'Tens de criar a Máquina primeiro!', type = 'error' })
            return
        end
        local chavena = SpawnPropForAttach('v_res_mcofcupdirt')
        AttachEntityToEntity(
            chavena, props.maquina,
            0,
             0.1350, -0.1750, 0.1000,
             2.00,    0.00,  -186.60,
            false, false, false, false, 2, true
        )
        props.chavena = chavena
        lib.notify({ title = 'Chávena', description = 'Chávena colocada na máquina.', type = 'success' })
    end
end

local function SpawnSumoFx()
    if not HasNamedPtfxAssetLoaded("cut_family4") then
        RequestNamedPtfxAsset("cut_family4")
        while not HasNamedPtfxAssetLoaded("cut_family4") do Wait(0) end
    end
    UseParticleFxAssetNextCall("cut_family4")
    local handle = StartParticleFxLoopedAtCoord(
        "cs_fam4_juice_pour",
        1763.2220, 3012.9495, 64.3515,
        -17.0000, 80.5000, -1.0000,
        2.78,
        false, false, false, false
    )
    SetParticleFxLoopedColour(handle, 1.0000, 1.0000, 1.0000, false)
    SetParticleFxLoopedAlpha(handle, 1.0000)
    return handle
end

local function SpawnCafeFx()
    if not HasNamedPtfxAssetLoaded("core") then
        RequestNamedPtfxAsset("core")
        while not HasNamedPtfxAssetLoaded("core") do Wait(0) end
    end
    UseParticleFxAssetNextCall("core")
    local handle = StartParticleFxLoopedAtCoord(
        "ent_sht_oil",
        1763.4592, 3012.9561, 64.4287,
        0.0000, 0.0000, 0.0000,
        0.13,
        false, false, false, false
    )
    SetParticleFxLoopedColour(handle, 1.0000, 1.0000, 1.0000, false)
    SetParticleFxLoopedAlpha(handle, 1.0000)
    return handle
end

local function ToggleSumo()
    if fx.sumo_active then
        fx.sumo_active = false
        -- a thread vai parar sozinha e limpar o handle
        lib.notify({ title = 'Sumo', description = 'Efeito de sumo desativado.', type = 'info' })
    else
        fx.sumo_active = true
        lib.notify({ title = 'Sumo', description = 'Efeito de sumo ativado.', type = 'success' })
        CreateThread(function()
            local handle = nil
            while fx.sumo_active do
                -- se o handle morreu (efeito terminou), reinicia
                if not handle or not DoesParticleFxLoopedExist(handle) then
                    if handle then StopParticleFxLooped(handle, false) end
                    handle = SpawnSumoFx()
                end
                Wait(500)
            end
            -- saiu do loop → limpa
            if handle and DoesParticleFxLoopedExist(handle) then
                StopParticleFxLooped(handle, false)
            end
        end)
    end
end

local function ToggleCafe()
    if fx.cafe_active then
        fx.cafe_active = false
        lib.notify({ title = 'Café', description = 'Efeito de café desativado.', type = 'info' })
    else
        fx.cafe_active = true
        lib.notify({ title = 'Café', description = 'Efeito de café ativado.', type = 'success' })
        CreateThread(function()
            local handle = nil
            while fx.cafe_active do
                if not handle or not DoesParticleFxLoopedExist(handle) then
                    if handle then StopParticleFxLooped(handle, false) end
                    handle = SpawnCafeFx()
                end
                Wait(500)
            end
            if handle and DoesParticleFxLoopedExist(handle) then
                StopParticleFxLooped(handle, false)
            end
        end)
    end
end

local function SpawnFantaFx()
    if not HasNamedPtfxAssetLoaded("scr_carwash") then
        RequestNamedPtfxAsset("scr_carwash")
        while not HasNamedPtfxAssetLoaded("scr_carwash") do Wait(0) end
    end
    UseParticleFxAssetNextCall("scr_carwash")
    local handle = StartParticleFxLoopedAtCoord(
        "ent_amb_car_wash_jet_soap",
        1763.4607, 3012.9634, 64.4294,
        0.0000, 179.0000, 0.0000,
        0.40,
        false, false, false, false
    )
    SetParticleFxLoopedColour(handle, 1.7000, 0.5000, 0.0000, false)
    SetParticleFxLoopedAlpha(handle, 0.4000)
    return handle
end

local function SpawnSpriteFx()
    if not HasNamedPtfxAssetLoaded("scr_carwash") then
        RequestNamedPtfxAsset("scr_carwash")
        while not HasNamedPtfxAssetLoaded("scr_carwash") do Wait(0) end
    end
    UseParticleFxAssetNextCall("scr_carwash")
    local handle = StartParticleFxLoopedAtCoord(
        "ent_amb_car_wash_jet",
        1763.2140, 3012.9255, 64.3987,
        0.0000, 180.0000, 0.0000,
        0.30,
        false, false, false, false
    )
    SetParticleFxLoopedColour(handle, 1.0000, 1.0000, 1.0000, false)
    SetParticleFxLoopedAlpha(handle, 1.0000)
    return handle
end

local function ToggleFanta()
    if fx.fanta_active then
        fx.fanta_active = false
        lib.notify({ title = 'Fanta', description = 'Efeito de Fanta desativado.', type = 'info' })
    else
        fx.fanta_active = true
        lib.notify({ title = 'Fanta', description = 'Efeito de Fanta ativado.', type = 'success' })
        CreateThread(function()
            local handle = nil
            while fx.fanta_active do
                if not handle or not DoesParticleFxLoopedExist(handle) then
                    if handle then StopParticleFxLooped(handle, false) end
                    handle = SpawnFantaFx()
                end
                Wait(500)
            end
            if handle and DoesParticleFxLoopedExist(handle) then
                StopParticleFxLooped(handle, false)
            end
        end)
    end
end

local function ToggleSprite()
    if fx.sprite_active then
        fx.sprite_active = false
        lib.notify({ title = 'Sprite', description = 'Efeito de Sprite desativado.', type = 'info' })
    else
        fx.sprite_active = true
        lib.notify({ title = 'Sprite', description = 'Efeito de Sprite ativado.', type = 'success' })
        CreateThread(function()
            local handle = nil
            while fx.sprite_active do
                if not handle or not DoesParticleFxLoopedExist(handle) then
                    if handle then StopParticleFxLooped(handle, false) end
                    handle = SpawnSpriteFx()
                end
                Wait(500)
            end
            if handle and DoesParticleFxLoopedExist(handle) then
                StopParticleFxLooped(handle, false)
            end
        end)
    end
end

-- ─────────────────────────────────────────────
--  para as descrições reflectirem o estado actual)
-- ─────────────────────────────────────────────

local function AbrirMenu()
    local function estadoProp(handle)
        return (handle and DoesEntityExist(handle)) and '✅ Criado — clica para remover' or '❌ Não criado — clica para criar'
    end
    local function estadoFx(active)
        return active and '✅ Ativo — clica para parar' or '❌ Inativo — clica para ativar'
    end

    lib.registerContext({
        id    = 'mist_propsmenu',
        title = '🗂️  Props Menu',
        options = {
            {
                title       = '🪑 Mesa',
                description = estadoProp(props.mesa),
                icon        = 'chair',
                onSelect    = function()
                    ToggleMesa()
                    AbrirMenu()
                end,
            },
            {
                title       = '🧃 Máquina',
                description = estadoProp(props.maquina),
                icon        = 'blender',
                onSelect    = function()
                    ToggleMaquina()
                    AbrirMenu()
                end,
            },
            {
                title       = '🥤 Copo',
                description = estadoProp(props.copo),
                icon        = 'glass-water',
                onSelect    = function()
                    ToggleCopo()
                    AbrirMenu()
                end,
            },
            {
                title       = '☕ Chávena',
                description = estadoProp(props.chavena),
                icon        = 'mug-hot',
                onSelect    = function()
                    ToggleChavena()
                    AbrirMenu()
                end,
            },
            {
                title       = '🍹 Sumo',
                description = estadoFx(fx.sumo_active),
                icon        = 'bottle-droplet',
                onSelect    = function()
                    ToggleSumo()
                    AbrirMenu()
                end,
            },
            {
                title       = '☕ Café',
                description = estadoFx(fx.cafe_active),
                icon        = 'coffee',
                onSelect    = function()
                    ToggleCafe()
                    AbrirMenu()
                end,
            },
            {
                title       = '🟠 Fanta',
                description = estadoFx(fx.fanta_active),
                icon        = 'droplet',
                onSelect    = function()
                    ToggleFanta()
                    AbrirMenu()
                end,
            },
            {
                title       = '🟢 Sprite',
                description = estadoFx(fx.sprite_active),
                icon        = 'droplet',
                onSelect    = function()
                    ToggleSprite()
                    AbrirMenu()
                end,
            },
        },
    })

    lib.showContext('mist_propsmenu')
end

-- ─────────────────────────────────────────────
--  Comando
-- ─────────────────────────────────────────────

RegisterCommand('propsmenu', function()
    AbrirMenu()
end, false)

-- Alias curto opcional
RegisterCommand('pm', function()
    AbrirMenu()
end, false)