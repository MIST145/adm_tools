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

-- ─────────────────────────────────────────────
--  Menu principal (re-registado a cada abertura
--  para as descrições reflectirem o estado actual)
-- ─────────────────────────────────────────────

local function AbrirMenu()
    local function estado(handle)
        return (handle and DoesEntityExist(handle)) and '✅ Criado — clica para remover' or '❌ Não criado — clica para criar'
    end

    lib.registerContext({
        id    = 'mist_propsmenu',
        title = '🗂️  Props Menu',
        options = {
            {
                title       = '🪑 Mesa',
                description = estado(props.mesa),
                icon        = 'chair',
                onSelect    = function()
                    ToggleMesa()
                    AbrirMenu()   -- reabre com estado actualizado
                end,
            },
            {
                title       = '🧃 Máquina',
                description = estado(props.maquina),
                icon        = 'blender',
                onSelect    = function()
                    ToggleMaquina()
                    AbrirMenu()
                end,
            },
            {
                title       = '🥤 Copo',
                description = estado(props.copo),
                icon        = 'glass-water',
                onSelect    = function()
                    ToggleCopo()
                    AbrirMenu()
                end,
            },
            {
                title       = '☕ Chávena',
                description = estado(props.chavena),
                icon        = 'mug-hot',
                onSelect    = function()
                    ToggleChavena()
                    AbrirMenu()
                end,
            },
            {
                title       = '🍹 Sumo',
                description = 'Em breve...',
                icon        = 'bottle-droplet',
                disabled    = true,
            },
            {
                title       = '☕ Café',
                description = 'Em breve...',
                icon        = 'coffee',
                disabled    = true,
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