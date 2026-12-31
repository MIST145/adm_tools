-- test_spawn.lua
-- Teste: base prop + props anexados via honey_textui (event-driven)

local POINT_COORDS = vector3(-1202.077271, -3341.317627, 13.940793)
local BASE_COORDS  = vector4(-1202.077271, -3341.317627, 12.940793, 231.10000610352)
local BASE_MODEL   = "bkr_prop_cashtrolley_01a"

local state      = "idle" -- "idle" | "base_spawned" | "all_spawned"
local baseProp   = nil
local childProps = {}

-- ============================================================================
--  Helpers
-- ============================================================================
local function entity_exists(e)
    return e ~= nil and e ~= 0 and DoesEntityExist(e)
end

local function request_model(hash)
    RequestModel(hash)
    local t = 0
    while not HasModelLoaded(hash) and t < 50 do
        Wait(100)
        t = t + 1
    end
    return HasModelLoaded(hash)
end

-- ============================================================================
--  UI builder — reconstrói o ponto com as teclas certas para o estado atual
-- ============================================================================
local function rebuild_ui()
    exports.honey_textui:remove3DTextUI("test_spawn_point")

    local keys = {}

    if state == "idle" then
        keys = {
            { key = "E", keyNum = 38, text = "Criar Base Prop",
              bgColor = "#000000", textColor = "#ffffff",
              event = "test_spawn:spawnBase" },
        }
    elseif state == "base_spawned" then
        keys = {
            { key = "G", keyNum = 47, text = "Anexar Props",
              bgColor = "#f0a500", textColor = "#ffffff",
              event = "test_spawn:attachProps" },
        }
    elseif state == "all_spawned" then
        keys = {
            { key = "H", keyNum = 74, text = "Eliminar Tudo",
              bgColor = "#e03030", textColor = "#ffffff",
              event = "test_spawn:deleteAll" },
        }
    end

    exports.honey_textui:create3DTextUI("test_spawn_point", {
        coords       = POINT_COORDS,
        style        = "solid",
    markerType   = 'dot',
    -- markerSize  = vector3(1.0, 1.0, 1.0),
    url = 'mist.gif',
    align = 'top-center',
    -- url = { 'https://r2.fivemanage.com/8tVreTFs36Elpyar8ztbo/image/Legion.png',  size = vector3(2.50, 2.50, 2.50), offset = vector3(0.0, 0.0, -0.85), rotations = vector3(270.0, 0.0, 0.0 ) },
    -- url          = 'https://r2.fivemanage.com/8tVreTFs36Elpyar8ztbo/image/Legion.png',
        -- markerType   = "point",
        markerDist   = 15.0,
        displayDist  = 8.0,
        interactDist = 3.0,
        keys         = keys,
    })
end

-- ============================================================================
--  Eventos
-- ============================================================================
RegisterNetEvent("test_spawn:spawnBase", function()
    if state ~= "idle" or entity_exists(baseProp) then return end

    local hash = GetHashKey(BASE_MODEL)
    if not request_model(hash) then
        print("^1[test_spawn] Modelo nao carregou: " .. BASE_MODEL .. "^7")
        return
    end

    baseProp = CreateObject(hash, BASE_COORDS.x, BASE_COORDS.y, BASE_COORDS.z, true, true, false)
    SetModelAsNoLongerNeeded(hash)

    if not entity_exists(baseProp) then
        print("^1[test_spawn] Falha ao criar base prop^7")
        return
    end

    SetEntityAsMissionEntity(baseProp, true, true)
    SetEntityHeading(baseProp, BASE_COORDS.w)
    FreezeEntityPosition(baseProp, true)

    state = "base_spawned"
    rebuild_ui()
end)

RegisterNetEvent("test_spawn:attachProps", function()
    if state ~= "base_spawned" or not entity_exists(baseProp) then return end

    local defs = {
        { model = "bkr_prop_moneypack_03a", ox = 0.190, oy = 0.400, oz = 0.190, rx = 0.0, ry = 0.0, rz = 0.0 },
        { model = "bkr_prop_moneypack_01a", ox = 0.000, oy = 0.000, oz = 0.190, rx = 0.0, ry = 0.0, rz = 0.0 },
    }

    for _, def in ipairs(defs) do
        local hash = GetHashKey(def.model)
        if request_model(hash) then
            local c = GetEntityCoords(baseProp)
            local ent = CreateObject(hash, c.x, c.y, c.z, true, true, true)
            SetModelAsNoLongerNeeded(hash)
            if entity_exists(ent) then
                SetEntityAsMissionEntity(ent, true, true)
                AttachEntityToEntity(ent, baseProp, 0,
                    def.ox, def.oy, def.oz,
                    def.rx, def.ry, def.rz,
                    false, false, true, false, 2, true)
                FreezeEntityPosition(ent, true)
                childProps[#childProps + 1] = ent
            end
        end
    end

    state = "all_spawned"
    rebuild_ui()
end)

RegisterNetEvent("test_spawn:deleteAll", function()
    for _, e in ipairs(childProps) do
        if entity_exists(e) then DeleteObject(e) end
    end
    childProps = {}
    if entity_exists(baseProp) then DeleteObject(baseProp) end
    baseProp = nil
    state = "idle"
    rebuild_ui()
end)

-- ============================================================================
--  Init + cleanup
-- ============================================================================
CreateThread(function()
    Wait(1000)
    rebuild_ui()
end)

AddEventHandler("onResourceStop", function(res)
    if GetCurrentResourceName() ~= res then return end
    exports.honey_textui:remove3DTextUI("test_spawn_point")
    TriggerEvent("test_spawn:deleteAll")
end)
