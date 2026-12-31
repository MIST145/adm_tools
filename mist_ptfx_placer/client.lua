-- ─────────────────────────────────────────────────────────────────────────────
--  mist_ptfx_placer  |  client.lua
--  Interactive PTFX placement & tuning tool.
--  Command: /ptfx
-- ─────────────────────────────────────────────────────────────────────────────

local currentFx     = nil              -- active looped-effect handle
local fxAsset       = nil              -- named ptfx asset (e.g. "core")
local fxEffect      = nil              -- effect name (e.g. "ent_amb_steam")
local fxCoords      = vector3(0,0,0)   -- world position
local fxRot         = vector3(0,0,0)   -- euler rotation
local fxScale       = 1.0             -- scale multiplier
local fxColor       = { r=1.0, g=1.0, b=1.0 }
local fxAlpha       = 1.0

local isAdjusting   = false
local rotateMode    = false            -- arrow keys rotate instead of translate
local scaleMode     = false            -- arrow keys scale up/down
local fxLooping     = false            -- [Space] preview loop during adjust

local moveSpeed     = Config.Defaults.moveSpeed
local rotateSpeed   = Config.Defaults.rotateSpeed
local scaleStep     = Config.Defaults.scaleStep

-- Outline marker state
local markerEntity  = nil             -- prop used as visible anchor for the FX
local showMarker    = false           -- toggled with [G] during adjust mode

-- ─── Helpers ─────────────────────────────────────────────────────────────────

local function CopyToClipboard(str)
    SendNUIMessage({ string = str })
end

-- ─── Outline marker ──────────────────────────────────────────────────────────
-- Spawns a small prop at fxCoords so the developer can see the exact
-- anchor point of the effect. Uses SetEntityDrawOutline to highlight it.
-- The prop itself is semi-transparent via alpha — only the outline matters.

local MARKER_MODEL = `prop_mp_cone_01`   -- small, always loaded, clear silhouette

local function spawnMarker()
    if markerEntity and DoesEntityExist(markerEntity) then
        DeleteEntity(markerEntity)
        markerEntity = nil
    end

    if not HasModelLoaded(MARKER_MODEL) then
        RequestModel(MARKER_MODEL)
        local t = 0
        while not HasModelLoaded(MARKER_MODEL) and t < 60 do
            Citizen.Wait(50); t = t + 1
        end
    end

    if not HasModelLoaded(MARKER_MODEL) then return end

    markerEntity = CreateObject(MARKER_MODEL, fxCoords.x, fxCoords.y, fxCoords.z, false, false, false)
    SetEntityAsMissionEntity(markerEntity, true, true)
    FreezeEntityPosition(markerEntity, true)
    SetEntityCollision(markerEntity, false, false)
    SetEntityAlpha(markerEntity, 80, false)            -- mostly transparent body
    SetEntityDrawOutlineColor(0, 255, 255, 255)         -- bright cyan outline
    SetEntityDrawOutline(markerEntity, true)
    SetModelAsNoLongerNeeded(MARKER_MODEL)
end

local function deleteMarker()
    if markerEntity and DoesEntityExist(markerEntity) then
        SetEntityDrawOutline(markerEntity, false)
        DeleteEntity(markerEntity)
        markerEntity = nil
    end
    showMarker = false
end

-- Call this whenever fxCoords changes while the marker is visible
local function updateMarker()
    if not showMarker or not markerEntity or not DoesEntityExist(markerEntity) then return end
    SetEntityCoords(markerEntity, fxCoords.x, fxCoords.y, fxCoords.z, false, false, false, false)
end

local function currentModeName()
    if scaleMode   then return 'Scale' end
    if rotateMode  then return 'Rotate' end
    return 'Move'
end

local function showControls()
    local mode = currentModeName()
    local speedStr
    if scaleMode then
        speedStr = 'Scale Step: ' .. string.format('%.2f', scaleStep) ..
                   '  |  Current Scale: ' .. string.format('%.2f', fxScale)
    elseif rotateMode then
        speedStr = '☄️Rotate Speed: ' .. string.format('%.1f', rotateSpeed) .. ' deg/frame'
    else
        speedStr = '☄️Move Speed: ' .. string.format('%.3f', moveSpeed) .. ' m/frame'
    end

    local markerStr = showMarker and '🟢 ON' or '⚫ OFF'
    local loopStr   = fxLooping  and '🟢 ON' or '⚫ OFF'
    lib.showTextUI(
        '[↑ ↓ ← →] - Move / Rotate / Scale (by mode)  \n' ..
        '[LMB / RMB] - Move Left / Right  (Move mode)  \n' ..
        '[H] - Cycle Mode: Move → Rotate → Scale  \n' ..
        '[G] - Toggle outline marker  ' .. markerStr .. '  \n' ..
        '[Space] - Toggle preview loop  ' .. loopStr .. '  \n' ..
        '[Scroll ↑↓] - Adjust speed / step  \n' ..
        '[E] - ✅Finish & return to menu  \n' ..
        '─────────────────────────  \n' ..
        '🔄Mode: ' .. mode .. '  \n' ..
        speedStr .. '  \n' ..
        '🔖Pos: ' .. string.format('%.2f, %.2f, %.2f', fxCoords.x, fxCoords.y, fxCoords.z),
        {
            position = 'right-center',
            style = {
                borderRadius = 1,
                backgroundColor = '#0d0d0d',
                color = '#007bff'
            }
        }
    )
end

-- ─── Effect lifecycle ─────────────────────────────────────────────────────────

local function loadAsset(asset)
    if not HasNamedPtfxAssetLoaded(asset) then
        RequestNamedPtfxAsset(asset)
        local timeout = 0
        while not HasNamedPtfxAssetLoaded(asset) and timeout < 100 do
            Citizen.Wait(50)
            timeout = timeout + 1
        end
    end
    return HasNamedPtfxAssetLoaded(asset)
end

-- Stops any running effect and spawns a fresh one with current state.
-- Only called when something actually changed (pos, rot, scale, color).
local function spawnFx()
    if not fxAsset or not fxEffect then return end

    -- Stop existing handle
    if currentFx then
        StopParticleFxLooped(currentFx, false)
        RemoveParticleFx(currentFx, false)
        currentFx = nil
    end

    if not loadAsset(fxAsset) then
        lib.notify({ title = 'PTFX Error', description = 'Asset "' .. fxAsset .. '" failed to load', type = 'error' })
        return
    end

    UseParticleFxAssetNextCall(fxAsset)
    currentFx = StartParticleFxLoopedAtCoord(
        fxEffect,
        fxCoords.x, fxCoords.y, fxCoords.z,
        fxRot.x,    fxRot.y,    fxRot.z,
        fxScale,
        false, false, false, false
    )

    if currentFx and currentFx ~= 0 then
        SetParticleFxLoopedColour(currentFx, fxColor.r, fxColor.g, fxColor.b, false)
        SetParticleFxLoopedAlpha(currentFx, fxAlpha)
    end
end

local function deleteFx()
    if currentFx then
        StopParticleFxLooped(currentFx, false)
        RemoveParticleFx(currentFx, false)
        currentFx = nil
    end
end

-- ─── Main Menu ───────────────────────────────────────────────────────────────

-- Rebuilt on every open so the "active effect" description stays current.
local function openMainMenu()
    local activeDesc
    if fxAsset and fxEffect then
        activeDesc = fxAsset .. '  /  ' .. fxEffect ..
                     '  |  scale: ' .. string.format('%.2f', fxScale)
    else
        activeDesc = 'None spawned yet'
    end

    lib.registerContext({
        id    = 'ptfx_main',
        title = '🎆 PTFX Placer',
        options = {
            {
                title       = 'Spawn from Presets',
                description = 'Choose from built-in effect list',
                icon        = 'list',
                event       = 'ptfx:openPresets',
            },
            {
                title       = 'Enter Custom Effect',
                description = 'Type asset name + effect name manually',
                icon        = 'keyboard',
                event       = 'ptfx:enterCustom',
            },
            {
                title       = 'Move / Rotate / Scale',
                description = currentFx and 'Reposition the active effect' or '⚠ Spawn an effect first',
                icon        = 'up-down-left-right',
                event       = 'ptfx:startAdjust',
            },
            {
                title       = 'Set Coords Manually',
                description = fxAsset and string.format('Current: %.2f, %.2f, %.2f', fxCoords.x, fxCoords.y, fxCoords.z) or '⚠ Spawn an effect first',
                icon        = 'location-crosshairs',
                event       = 'ptfx:enterCoords',
            },
            {
                title       = 'Edit Color & Scale',
                description = currentFx and ('R:'..fxColor.r..' G:'..fxColor.g..' B:'..fxColor.b..' A:'..fxAlpha) or '⚠ Spawn an effect first',
                icon        = 'palette',
                event       = 'ptfx:editColorScale',
            },
            {
                title       = 'Restart Effect',
                description = 'Re-apply all settings (useful after editing color/scale)',
                icon        = 'rotate-right',
                event       = 'ptfx:restart',
            },
            {
                title       = 'Delete Effect',
                description = currentFx and 'Remove the active particle effect' or 'No active effect',
                icon        = 'trash',
                event       = 'ptfx:delete',
            },
            {
                title       = 'Copy Output Code',
                description = 'Active: ' .. activeDesc,
                icon        = 'copy',
                event       = 'ptfx:copyOutput',
            },
            {
                title       = 'Close',
                description = 'Active effect stays in the world',
                icon        = 'xmark',
                event       = 'ptfx:close',
            },
        }
    })
    lib.showContext('ptfx_main')
end

-- ─── Command ─────────────────────────────────────────────────────────────────

RegisterCommand('ptfx', function()
    lib.hideTextUI()
    openMainMenu()
end, false)

-- ─── Preset selection ────────────────────────────────────────────────────────

AddEventHandler('ptfx:openPresets', function()
    local opts = {}
    for _, p in ipairs(Config.Presets) do
        opts[#opts + 1] = {
            title       = p.label,
            description = p.asset .. '  /  ' .. p.effect,
            event       = 'ptfx:selectPreset',
            args        = { asset = p.asset, effect = p.effect }
        }
    end
    lib.registerContext({
        id      = 'ptfx_presets',
        title   = 'Select Preset Effect',
        options = opts,
        menu    = 'ptfx_main'
    })
    lib.showContext('ptfx_presets')
end)

AddEventHandler('ptfx:selectPreset', function(data)
    fxAsset  = data.asset
    fxEffect = data.effect

    -- Spawn 3m in front of the player
    local ped    = PlayerPedId()
    local coords = GetEntityCoords(ped)
    local fwd    = GetEntityForwardVector(ped)
    local d      = Config.Defaults.spawnDist
    fxCoords = vector3(coords.x + fwd.x * d, coords.y + fwd.y * d, coords.z)
    fxRot    = vector3(0.0, 0.0, 0.0)
    fxScale  = 1.0
    fxColor  = { r = 1.0, g = 1.0, b = 1.0 }
    fxAlpha  = 1.0

    spawnFx()

    if currentFx and currentFx ~= 0 then
        lib.notify({ title = '✅ Spawned', description = data.label, type = 'success' })
    else
        lib.notify({ title = '⚠ Spawned (invisible?)', description = 'Handle returned 0 — effect name may be wrong', type = 'warning' })
    end

    openMainMenu()
end)

-- ─── Custom entry ────────────────────────────────────────────────────────────

AddEventHandler('ptfx:enterCustom', function()
    local input = lib.inputDialog('Enter Custom PTFX', {
        { type = 'input', label = 'Asset name  (e.g.  core)',              required = true, placeholder = 'core' },
        { type = 'input', label = 'Effect name  (e.g.  ent_amb_steam)',    required = true, placeholder = 'ent_amb_steam' },
    })
    if not input or not input[1] or not input[2] then
        openMainMenu()
        return
    end

    fxAsset  = input[1]
    fxEffect = input[2]

    local ped    = PlayerPedId()
    local coords = GetEntityCoords(ped)
    local fwd    = GetEntityForwardVector(ped)
    local d      = Config.Defaults.spawnDist
    fxCoords = vector3(coords.x + fwd.x * d, coords.y + fwd.y * d, coords.z)
    fxRot    = vector3(0.0, 0.0, 0.0)
    fxScale  = 1.0
    fxColor  = { r = 1.0, g = 1.0, b = 1.0 }
    fxAlpha  = 1.0

    spawnFx()

    if currentFx and currentFx ~= 0 then
        lib.notify({ title = '✅ Spawned', description = fxAsset .. ' / ' .. fxEffect, type = 'success' })
    else
        lib.notify({ title = '⚠ Spawned (invisible?)', description = 'Handle = 0 — check asset/effect names', type = 'warning' })
    end

    openMainMenu()
end)

-- ─── Manual coords entry ─────────────────────────────────────────────────────

AddEventHandler('ptfx:enterCoords', function()
    if not fxAsset or not fxEffect then
        lib.notify({ title = 'Error', description = 'Spawn an effect first!', type = 'error' })
        openMainMenu()
        return
    end

    local input = lib.inputDialog('Set Position & Rotation', {
        { type = 'input', label = 'X',         default = string.format('%.4f', fxCoords.x), placeholder = '0.0' },
        { type = 'input', label = 'Y',         default = string.format('%.4f', fxCoords.y), placeholder = '0.0' },
        { type = 'input', label = 'Z',         default = string.format('%.4f', fxCoords.z), placeholder = '0.0' },
        { type = 'input', label = 'Rot X',     default = string.format('%.4f', fxRot.x),    placeholder = '0.0' },
        { type = 'input', label = 'Rot Y',     default = string.format('%.4f', fxRot.y),    placeholder = '0.0' },
        { type = 'input', label = 'Rot Z',     default = string.format('%.4f', fxRot.z),    placeholder = '0.0' },
    })

    if input then
        local nx = tonumber(input[1])
        local ny = tonumber(input[2])
        local nz = tonumber(input[3])
        local rx = tonumber(input[4])
        local ry = tonumber(input[5])
        local rz = tonumber(input[6])

        if not (nx and ny and nz) then
            lib.notify({ title = 'Error', description = 'X / Y / Z must be valid numbers', type = 'error' })
            openMainMenu()
            return
        end

        fxCoords = vector3(nx, ny, nz)
        fxRot    = vector3(rx or fxRot.x, ry or fxRot.y, rz or fxRot.z)

        spawnFx()

        -- Update marker position if it was already visible
        if showMarker and markerEntity and DoesEntityExist(markerEntity) then
            SetEntityCoords(markerEntity, fxCoords.x, fxCoords.y, fxCoords.z, false, false, false, false)
        end

        lib.notify({
            title       = '✅ Coords set',
            description = string.format('%.2f, %.2f, %.2f', fxCoords.x, fxCoords.y, fxCoords.z),
            type        = 'success'
        })
    end

    openMainMenu()
end)

AddEventHandler('ptfx:startAdjust', function()
    if not fxAsset or not fxEffect then
        lib.notify({ title = 'Error', description = 'Spawn an effect first!', type = 'error' })
        openMainMenu()
        return
    end

    -- Re-sync mode defaults from config each session
    moveSpeed   = Config.Defaults.moveSpeed
    rotateSpeed = Config.Defaults.rotateSpeed
    scaleStep   = Config.Defaults.scaleStep
    rotateMode  = false
    scaleMode   = false
    fxLooping   = false
    isAdjusting = true

    showControls()

    -- Wait(0) loop is justified here: this is an interactive real-time
    -- adjustment mode, exactly like the prop mover in the parent resource.
    -- The loop only runs while isAdjusting = true and exits cleanly on [E].
    Citizen.CreateThread(function()
        while isAdjusting do
            Citizen.Wait(0)

            DisablePlayerFiring(PlayerId())
            DisableControlAction(0, 24, true) -- suppress LMB game action
            DisableControlAction(0, 25, true) -- suppress RMB game action

            local moved = false

            -- ── SCALE MODE: up/down arrows change scale ───────────────────
            if scaleMode then
                if IsControlJustPressed(0, 172) then  -- Up Arrow
                    fxScale = fxScale + scaleStep
                    moved   = true
                end
                if IsControlJustPressed(0, 173) then  -- Down Arrow
                    fxScale = math.max(0.01, fxScale - scaleStep)
                    moved   = true
                end

            -- ── ROTATE MODE: arrows change euler rotation ─────────────────
            elseif rotateMode then
                if IsControlPressed(0, 175) then   -- Right Arrow  → Z+
                    fxRot = vector3(fxRot.x, fxRot.y, fxRot.z + rotateSpeed); moved = true
                end
                if IsControlPressed(0, 174) then   -- Left Arrow   → Z-
                    fxRot = vector3(fxRot.x, fxRot.y, fxRot.z - rotateSpeed); moved = true
                end
                if IsControlPressed(0, 172) then   -- Up Arrow     → X+
                    fxRot = vector3(fxRot.x + rotateSpeed, fxRot.y, fxRot.z); moved = true
                end
                if IsControlPressed(0, 173) then   -- Down Arrow   → X-
                    fxRot = vector3(fxRot.x - rotateSpeed, fxRot.y, fxRot.z); moved = true
                end
                if IsDisabledControlPressed(0, 24) then  -- LMB → Y+
                    fxRot = vector3(fxRot.x, fxRot.y + rotateSpeed, fxRot.z); moved = true
                end
                if IsDisabledControlPressed(0, 25) then  -- RMB → Y-
                    fxRot = vector3(fxRot.x, fxRot.y - rotateSpeed, fxRot.z); moved = true
                end

            -- ── MOVE MODE: arrows translate in world XYZ ──────────────────
            else
                if IsControlPressed(0, 175) then   -- Right Arrow  → X+
                    fxCoords = vector3(fxCoords.x + moveSpeed, fxCoords.y, fxCoords.z); moved = true
                end
                if IsControlPressed(0, 174) then   -- Left Arrow   → X-
                    fxCoords = vector3(fxCoords.x - moveSpeed, fxCoords.y, fxCoords.z); moved = true
                end
                if IsControlPressed(0, 172) then   -- Up Arrow     → Y+
                    fxCoords = vector3(fxCoords.x, fxCoords.y + moveSpeed, fxCoords.z); moved = true
                end
                if IsControlPressed(0, 173) then   -- Down Arrow   → Y-
                    fxCoords = vector3(fxCoords.x, fxCoords.y - moveSpeed, fxCoords.z); moved = true
                end
                if IsDisabledControlPressed(0, 24) then  -- LMB → Z+
                    fxCoords = vector3(fxCoords.x, fxCoords.y, fxCoords.z + moveSpeed); moved = true
                end
                if IsDisabledControlPressed(0, 25) then  -- RMB → Z-
                    fxCoords = vector3(fxCoords.x, fxCoords.y, fxCoords.z - moveSpeed); moved = true
                end
            end

            -- Re-spawn effect only when something actually changed
            if moved then
                spawnFx()
                updateMarker()   -- slide marker to new coords if visible
                showControls()
            end

            -- ── [H] cycles through modes: Move → Rotate → Scale ──────────
            if IsControlJustPressed(0, 74) then
                if not rotateMode and not scaleMode then
                    rotateMode = true
                    scaleMode  = false
                elseif rotateMode then
                    rotateMode = false
                    scaleMode  = true
                else
                    rotateMode = false
                    scaleMode  = false
                end
                lib.notify({
                    title       = 'Mode switched',
                    description = currentModeName() .. ' Mode',
                    type        = 'inform',
                    duration    = 1500
                })
                showControls()
            end

            -- ── [G] toggles the outline marker ────────────────────────────
            -- Control 47 = G key (INPUT_MELEE_ATTACK_LIGHT)
            if IsControlJustPressed(0, 47) then
                showMarker = not showMarker
                if showMarker then
                    spawnMarker()
                    lib.notify({ title = 'Marker ON',  description = 'Cyan outline shows effect origin', type = 'inform', duration = 1500 })
                else
                    deleteMarker()
                    lib.notify({ title = 'Marker OFF', description = 'Outline removed',                  type = 'inform', duration = 1500 })
                end
                showControls()
            end

            -- ── Scroll wheel adjusts speed / step ────────────────────────
            if IsControlJustPressed(0, 15) then  -- Scroll Up
                if scaleMode then
                    scaleStep   = math.min(1.0, scaleStep + 0.01)
                elseif rotateMode then
                    rotateSpeed = math.min(45.0, rotateSpeed + 0.5)
                else
                    moveSpeed   = math.min(2.0, moveSpeed + 0.01)
                end
                showControls()
            end

            if IsControlJustPressed(0, 14) then  -- Scroll Down
                if scaleMode then
                    scaleStep   = math.max(0.01, scaleStep - 0.01)
                elseif rotateMode then
                    rotateSpeed = math.max(0.1, rotateSpeed - 0.5)
                else
                    moveSpeed   = math.max(0.005, moveSpeed - 0.01)
                end
                showControls()
            end

            -- ── [Space] toggles preview loop ─────────────────────────────
            if IsControlJustPressed(0, 22) then
                DisableControlAction(0, 22, true)
                fxLooping = not fxLooping
                if fxLooping then
                    lib.notify({ title = '🔁 Loop ON',  description = 'Efeito em loop', type = 'inform', duration = 1500 })
                    Citizen.CreateThread(function()
                        while fxLooping do
                            if not currentFx or not DoesParticleFxLoopedExist(currentFx) then
                                spawnFx()
                            end
                            Citizen.Wait(500)
                        end
                        deleteFx()
                    end)
                else
                    deleteFx()
                    lib.notify({ title = '⏹ Loop OFF', description = 'Loop parado',    type = 'inform', duration = 1500 })
                end
                showControls()
            end

            -- ── [E] exits adjust mode ─────────────────────────────────────
            if IsControlJustPressed(0, 38) then
                isAdjusting = false
                fxLooping   = false
                deleteMarker()           -- always clean up marker on exit
                lib.hideTextUI()
                openMainMenu()
            end
        end
    end)
end)

-- ─── Color & Scale dialog ─────────────────────────────────────────────────────

AddEventHandler('ptfx:editColorScale', function()
    if not fxAsset or not fxEffect then
        lib.notify({ title = 'Error', description = 'Spawn an effect first!', type = 'error' })
        openMainMenu()
        return
    end

    local input = lib.inputDialog('Edit Color & Scale', {
        { type = 'input', label = 'Scale  (default 1.0)',       default = tostring(fxScale),    placeholder = '1.0' },
        { type = 'input', label = 'Red    (0.0 – 10.0)',        default = tostring(fxColor.r),  placeholder = '1.0' },
        { type = 'input', label = 'Green  (0.0 – 10.0)',        default = tostring(fxColor.g),  placeholder = '1.0' },
        { type = 'input', label = 'Blue   (0.0 – 10.0)',        default = tostring(fxColor.b),  placeholder = '1.0' },
        { type = 'input', label = 'Alpha  (0.0 – 1.0)',         default = tostring(fxAlpha),    placeholder = '1.0' },
    })

    if input then
        fxScale   = math.max(0.01, tonumber(input[1]) or fxScale)
        fxColor.r = math.max(0.0, tonumber(input[2]) or fxColor.r)
        fxColor.g = math.max(0.0, tonumber(input[3]) or fxColor.g)
        fxColor.b = math.max(0.0, tonumber(input[4]) or fxColor.b)
        fxAlpha   = math.max(0.0, math.min(1.0, tonumber(input[5]) or fxAlpha))

        -- Live-update on handle first (instant, no respawn flicker for color/alpha)
        if currentFx and currentFx ~= 0 then
            SetParticleFxLoopedColour(currentFx, fxColor.r, fxColor.g, fxColor.b, false)
            SetParticleFxLoopedAlpha(currentFx, fxAlpha)
            SetParticleFxLoopedScale(currentFx, fxScale)
        end

        -- Full respawn to guarantee scale change applied correctly
        spawnFx()

        lib.notify({ title = '✅ Updated', description = 'Color & scale applied', type = 'success' })
    end

    openMainMenu()
end)

-- ─── Restart ─────────────────────────────────────────────────────────────────

AddEventHandler('ptfx:restart', function()
    if not fxAsset or not fxEffect then
        lib.notify({ title = 'Error', description = 'Nothing to restart', type = 'error' })
    else
        spawnFx()
        lib.notify({ title = '🔄 Restarted', description = fxAsset .. ' / ' .. fxEffect, type = 'inform' })
    end
    openMainMenu()
end)

-- ─── Delete ──────────────────────────────────────────────────────────────────

AddEventHandler('ptfx:delete', function()
    if currentFx then
        deleteFx()
        lib.notify({ title = 'Deleted', description = 'Effect removed', type = 'inform' })
    else
        lib.notify({ title = 'No effect', description = 'Nothing to delete', type = 'error' })
    end
    openMainMenu()
end)

-- ─── Copy output code ─────────────────────────────────────────────────────────

AddEventHandler('ptfx:copyOutput', function()
    if not fxAsset or not fxEffect then
        lib.notify({ title = 'Error', description = 'No effect spawned yet!', type = 'error' })
        openMainMenu()
        return
    end

    -- Build the Lua snippet that the user can drop into any resource
    local code = string.format(
        '-- PTFX: %s / %s\n' ..
        'if not HasNamedPtfxAssetLoaded("%s") then\n' ..
        '    RequestNamedPtfxAsset("%s")\n' ..
        '    while not HasNamedPtfxAssetLoaded("%s") do Citizen.Wait(0) end\n' ..
        'end\n' ..
        'UseParticleFxAssetNextCall("%s")\n' ..
        'local fx = StartParticleFxLoopedAtCoord(\n' ..
        '    "%s",\n' ..
        '    %.4f, %.4f, %.4f,  -- coords (x, y, z)\n' ..
        '    %.4f, %.4f, %.4f,  -- rotation (x, y, z)\n' ..
        '    %.2f,              -- scale\n' ..
        '    false, false, false, false\n' ..
        ')\n' ..
        'SetParticleFxLoopedColour(fx, %.4f, %.4f, %.4f, false)  -- R, G, B\n' ..
        'SetParticleFxLoopedAlpha(fx, %.4f)\n' ..
        '-- StopParticleFxLooped(fx, false)  -- call this to stop it',
        fxAsset, fxEffect,
        fxAsset, fxAsset, fxAsset,
        fxAsset,
        fxEffect,
        fxCoords.x, fxCoords.y, fxCoords.z,
        fxRot.x, fxRot.y, fxRot.z,
        fxScale,
        fxColor.r, fxColor.g, fxColor.b,
        fxAlpha
    )

    CopyToClipboard(code)
    lib.notify({
        title       = '📋 Copied!',
        description = 'Lua code copied to clipboard — paste into your resource',
        type        = 'success',
        duration    = 5000
    })
    openMainMenu()
end)

-- ─── Close ───────────────────────────────────────────────────────────────────

AddEventHandler('ptfx:close', function()
    lib.notify({
        title       = 'PTFX Placer closed',
        description = 'Effect remains active. Use /ptfx to reopen.',
        type        = 'inform',
        duration    = 3000
    })
end)

-- ─── Cleanup on resource stop ─────────────────────────────────────────────────

AddEventHandler('onResourceStop', function(resourceName)
    if GetCurrentResourceName() ~= resourceName then return end
    isAdjusting = false
    lib.hideTextUI()
    deleteMarker()
    deleteFx()
end)

-- -- ─────────────────────────────────────────────────────────────────────────────
-- --  mist_ptfx_placer  |  client.lua
-- --  Interactive PTFX placement & tuning tool.
-- --  Command: /ptfx
-- -- ─────────────────────────────────────────────────────────────────────────────

-- local currentFx     = nil              -- active looped-effect handle
-- local fxAsset       = nil              -- named ptfx asset (e.g. "core")
-- local fxEffect      = nil              -- effect name (e.g. "ent_amb_steam")
-- local fxCoords      = vector3(0,0,0)   -- world position
-- local fxRot         = vector3(0,0,0)   -- euler rotation
-- local fxScale       = 1.0             -- scale multiplier
-- local fxColor       = { r=1.0, g=1.0, b=1.0 }
-- local fxAlpha       = 1.0

-- local isAdjusting   = false
-- local rotateMode    = false            -- arrow keys rotate instead of translate
-- local scaleMode     = false            -- arrow keys scale up/down

-- local moveSpeed     = Config.Defaults.moveSpeed
-- local rotateSpeed   = Config.Defaults.rotateSpeed
-- local scaleStep     = Config.Defaults.scaleStep

-- -- ─── Helpers ─────────────────────────────────────────────────────────────────

-- local function CopyToClipboard(str)
--     SendNUIMessage({ string = str })
-- end

-- local function currentModeName()
--     if scaleMode   then return 'Scale' end
--     if rotateMode  then return 'Rotate' end
--     return 'Move'
-- end

-- local function showControls()
--     local mode = currentModeName()
--     local speedStr
--     if scaleMode then
--         speedStr = 'Scale Step: ' .. string.format('%.2f', scaleStep) ..
--                    '  |  Current Scale: ' .. string.format('%.2f', fxScale)
--     elseif rotateMode then
--         speedStr = 'Rotate Speed: ' .. string.format('%.1f', rotateSpeed) .. ' deg/frame'
--     else
--         speedStr = 'Move Speed: ' .. string.format('%.3f', moveSpeed) .. ' m/frame'
--     end

--     lib.showTextUI(
--         '[↑ ↓ ← →] - Move / Rotate / Scale (by mode)\n' ..
--         '[LMB / RMB] - Move Left / Right  (Move mode)\n' ..
--         '[H] - Cycle Mode: Move → Rotate → Scale\n' ..
--         '[Scroll ↑↓] - Adjust speed / step\n' ..
--         '[E] - Finish & return to menu\n' ..
--         '─────────────────────────\n' ..
--         'Mode: ' .. mode .. '\n' ..
--         speedStr .. '\n' ..
--         'Pos: ' .. string.format('%.2f, %.2f, %.2f', fxCoords.x, fxCoords.y, fxCoords.z),
--         {
--             position = 'bottom-center',
--             style = {
--                 borderRadius = 1,
--                 backgroundColor = '#0d0d0d',
--                 color = 'orange'
--             }
--         }
--     )
-- end

-- -- ─── Effect lifecycle ─────────────────────────────────────────────────────────

-- local function loadAsset(asset)
--     if not HasNamedPtfxAssetLoaded(asset) then
--         RequestNamedPtfxAsset(asset)
--         local timeout = 0
--         while not HasNamedPtfxAssetLoaded(asset) and timeout < 100 do
--             Citizen.Wait(50)
--             timeout = timeout + 1
--         end
--     end
--     return HasNamedPtfxAssetLoaded(asset)
-- end

-- -- Stops any running effect and spawns a fresh one with current state.
-- -- Only called when something actually changed (pos, rot, scale, color).
-- local function spawnFx()
--     if not fxAsset or not fxEffect then return end

--     -- Stop existing handle
--     if currentFx then
--         StopParticleFxLooped(currentFx, false)
--         RemoveParticleFx(currentFx, false)
--         currentFx = nil
--     end

--     if not loadAsset(fxAsset) then
--         lib.notify({ title = 'PTFX Error', description = 'Asset "' .. fxAsset .. '" failed to load', type = 'error' })
--         return
--     end

--     UseParticleFxAssetNextCall(fxAsset)
--     currentFx = StartParticleFxLoopedAtCoord(
--         fxEffect,
--         fxCoords.x, fxCoords.y, fxCoords.z,
--         fxRot.x,    fxRot.y,    fxRot.z,
--         fxScale,
--         false, false, false, false
--     )

--     if currentFx and currentFx ~= 0 then
--         SetParticleFxLoopedColour(currentFx, fxColor.r, fxColor.g, fxColor.b, false)
--         SetParticleFxLoopedAlpha(currentFx, fxAlpha)
--     end
-- end

-- local function deleteFx()
--     if currentFx then
--         StopParticleFxLooped(currentFx, false)
--         RemoveParticleFx(currentFx, false)
--         currentFx = nil
--     end
-- end

-- -- ─── Main Menu ───────────────────────────────────────────────────────────────

-- -- Rebuilt on every open so the "active effect" description stays current.
-- local function openMainMenu()
--     local activeDesc
--     if fxAsset and fxEffect then
--         activeDesc = fxAsset .. '  /  ' .. fxEffect ..
--                      '  |  scale: ' .. string.format('%.2f', fxScale)
--     else
--         activeDesc = 'None spawned yet'
--     end

--     lib.registerContext({
--         id    = 'ptfx_main',
--         title = '🎆 PTFX Placer',
--         options = {
--             {
--                 title       = 'Spawn from Presets',
--                 description = 'Choose from built-in effect list',
--                 icon        = 'list',
--                 event       = 'ptfx:openPresets',
--             },
--             {
--                 title       = 'Enter Custom Effect',
--                 description = 'Type asset name + effect name manually',
--                 icon        = 'keyboard',
--                 event       = 'ptfx:enterCustom',
--             },
--             {
--                 title       = 'Move / Rotate / Scale',
--                 description = currentFx and 'Reposition the active effect' or '⚠ Spawn an effect first',
--                 icon        = 'up-down-left-right',
--                 event       = 'ptfx:startAdjust',
--             },
--             {
--                 title       = 'Edit Color & Scale',
--                 description = currentFx and ('R:'..fxColor.r..' G:'..fxColor.g..' B:'..fxColor.b..' A:'..fxAlpha) or '⚠ Spawn an effect first',
--                 icon        = 'palette',
--                 event       = 'ptfx:editColorScale',
--             },
--             {
--                 title       = 'Restart Effect',
--                 description = 'Re-apply all settings (useful after editing color/scale)',
--                 icon        = 'rotate-right',
--                 event       = 'ptfx:restart',
--             },
--             {
--                 title       = 'Delete Effect',
--                 description = currentFx and 'Remove the active particle effect' or 'No active effect',
--                 icon        = 'trash',
--                 event       = 'ptfx:delete',
--             },
--             {
--                 title       = 'Copy Output Code',
--                 description = 'Active: ' .. activeDesc,
--                 icon        = 'copy',
--                 event       = 'ptfx:copyOutput',
--             },
--             {
--                 title       = 'Close',
--                 description = 'Active effect stays in the world',
--                 icon        = 'xmark',
--                 event       = 'ptfx:close',
--             },
--         }
--     })
--     lib.showContext('ptfx_main')
-- end

-- -- ─── Command ─────────────────────────────────────────────────────────────────

-- RegisterCommand('ptfx', function()
--     lib.hideTextUI()
--     openMainMenu()
-- end, false)

-- -- ─── Preset selection ────────────────────────────────────────────────────────

-- AddEventHandler('ptfx:openPresets', function()
--     local opts = {}
--     for _, p in ipairs(Config.Presets) do
--         opts[#opts + 1] = {
--             title       = p.label,
--             description = p.asset .. '  /  ' .. p.effect,
--             event       = 'ptfx:selectPreset',
--             args        = { asset = p.asset, effect = p.effect }
--         }
--     end
--     lib.registerContext({
--         id      = 'ptfx_presets',
--         title   = 'Select Preset Effect',
--         options = opts,
--         menu    = 'ptfx_main'
--     })
--     lib.showContext('ptfx_presets')
-- end)

-- AddEventHandler('ptfx:selectPreset', function(data)
--     fxAsset  = data.asset
--     fxEffect = data.effect

--     -- Spawn 3m in front of the player
--     local ped    = PlayerPedId()
--     local coords = GetEntityCoords(ped)
--     local fwd    = GetEntityForwardVector(ped)
--     local d      = Config.Defaults.spawnDist
--     fxCoords = vector3(coords.x + fwd.x * d, coords.y + fwd.y * d, coords.z)
--     fxRot    = vector3(0.0, 0.0, 0.0)
--     fxScale  = 1.0
--     fxColor  = { r = 1.0, g = 1.0, b = 1.0 }
--     fxAlpha  = 1.0

--     spawnFx()

--     if currentFx and currentFx ~= 0 then
--         lib.notify({ title = '✅ Spawned', description = data.label, type = 'success' })
--     else
--         lib.notify({ title = '⚠ Spawned (invisible?)', description = 'Handle returned 0 — effect name may be wrong', type = 'warning' })
--     end

--     openMainMenu()
-- end)

-- -- ─── Custom entry ────────────────────────────────────────────────────────────

-- AddEventHandler('ptfx:enterCustom', function()
--     local input = lib.inputDialog('Enter Custom PTFX', {
--         { type = 'input', label = 'Asset name  (e.g.  core)',              required = true, placeholder = 'core' },
--         { type = 'input', label = 'Effect name  (e.g.  ent_amb_steam)',    required = true, placeholder = 'ent_amb_steam' },
--     })
--     if not input or not input[1] or not input[2] then
--         openMainMenu()
--         return
--     end

--     fxAsset  = input[1]
--     fxEffect = input[2]

--     local ped    = PlayerPedId()
--     local coords = GetEntityCoords(ped)
--     local fwd    = GetEntityForwardVector(ped)
--     local d      = Config.Defaults.spawnDist
--     fxCoords = vector3(coords.x + fwd.x * d, coords.y + fwd.y * d, coords.z)
--     fxRot    = vector3(0.0, 0.0, 0.0)
--     fxScale  = 1.0
--     fxColor  = { r = 1.0, g = 1.0, b = 1.0 }
--     fxAlpha  = 1.0

--     spawnFx()

--     if currentFx and currentFx ~= 0 then
--         lib.notify({ title = '✅ Spawned', description = fxAsset .. ' / ' .. fxEffect, type = 'success' })
--     else
--         lib.notify({ title = '⚠ Spawned (invisible?)', description = 'Handle = 0 — check asset/effect names', type = 'warning' })
--     end

--     openMainMenu()
-- end)

-- -- ─── Move / Rotate / Scale loop ──────────────────────────────────────────────

-- AddEventHandler('ptfx:startAdjust', function()
--     if not fxAsset or not fxEffect then
--         lib.notify({ title = 'Error', description = 'Spawn an effect first!', type = 'error' })
--         openMainMenu()
--         return
--     end

--     -- Re-sync mode defaults from config each session
--     moveSpeed   = Config.Defaults.moveSpeed
--     rotateSpeed = Config.Defaults.rotateSpeed
--     scaleStep   = Config.Defaults.scaleStep
--     rotateMode  = false
--     scaleMode   = false
--     isAdjusting = true

--     showControls()

--     -- Wait(0) loop is justified here: this is an interactive real-time
--     -- adjustment mode, exactly like the prop mover in the parent resource.
--     -- The loop only runs while isAdjusting = true and exits cleanly on [E].
--     Citizen.CreateThread(function()
--         while isAdjusting do
--             Citizen.Wait(0)

--             DisablePlayerFiring(PlayerId())
--             DisableControlAction(0, 24, true) -- suppress LMB game action
--             DisableControlAction(0, 25, true) -- suppress RMB game action

--             local moved = false

--             -- ── SCALE MODE: up/down arrows change scale ───────────────────
--             if scaleMode then
--                 if IsControlJustPressed(0, 172) then  -- Up Arrow
--                     fxScale = fxScale + scaleStep
--                     moved   = true
--                 end
--                 if IsControlJustPressed(0, 173) then  -- Down Arrow
--                     fxScale = math.max(0.01, fxScale - scaleStep)
--                     moved   = true
--                 end

--             -- ── ROTATE MODE: arrows change euler rotation ─────────────────
--             elseif rotateMode then
--                 if IsControlPressed(0, 175) then   -- Right Arrow  → Z+
--                     fxRot = vector3(fxRot.x, fxRot.y, fxRot.z + rotateSpeed); moved = true
--                 end
--                 if IsControlPressed(0, 174) then   -- Left Arrow   → Z-
--                     fxRot = vector3(fxRot.x, fxRot.y, fxRot.z - rotateSpeed); moved = true
--                 end
--                 if IsControlPressed(0, 172) then   -- Up Arrow     → X+
--                     fxRot = vector3(fxRot.x + rotateSpeed, fxRot.y, fxRot.z); moved = true
--                 end
--                 if IsControlPressed(0, 173) then   -- Down Arrow   → X-
--                     fxRot = vector3(fxRot.x - rotateSpeed, fxRot.y, fxRot.z); moved = true
--                 end
--                 if IsDisabledControlPressed(0, 24) then  -- LMB → Y+
--                     fxRot = vector3(fxRot.x, fxRot.y + rotateSpeed, fxRot.z); moved = true
--                 end
--                 if IsDisabledControlPressed(0, 25) then  -- RMB → Y-
--                     fxRot = vector3(fxRot.x, fxRot.y - rotateSpeed, fxRot.z); moved = true
--                 end

--             -- ── MOVE MODE: arrows translate in world XYZ ──────────────────
--             else
--                 if IsControlPressed(0, 175) then   -- Right Arrow  → X+
--                     fxCoords = vector3(fxCoords.x + moveSpeed, fxCoords.y, fxCoords.z); moved = true
--                 end
--                 if IsControlPressed(0, 174) then   -- Left Arrow   → X-
--                     fxCoords = vector3(fxCoords.x - moveSpeed, fxCoords.y, fxCoords.z); moved = true
--                 end
--                 if IsControlPressed(0, 172) then   -- Up Arrow     → Y+
--                     fxCoords = vector3(fxCoords.x, fxCoords.y + moveSpeed, fxCoords.z); moved = true
--                 end
--                 if IsControlPressed(0, 173) then   -- Down Arrow   → Y-
--                     fxCoords = vector3(fxCoords.x, fxCoords.y - moveSpeed, fxCoords.z); moved = true
--                 end
--                 if IsDisabledControlPressed(0, 24) then  -- LMB → Z+
--                     fxCoords = vector3(fxCoords.x, fxCoords.y, fxCoords.z + moveSpeed); moved = true
--                 end
--                 if IsDisabledControlPressed(0, 25) then  -- RMB → Z-
--                     fxCoords = vector3(fxCoords.x, fxCoords.y, fxCoords.z - moveSpeed); moved = true
--                 end
--             end

--             -- Re-spawn effect only when something actually changed
--             if moved then
--                 spawnFx()
--                 showControls()
--             end

--             -- ── [H] cycles through modes: Move → Rotate → Scale ──────────
--             if IsControlJustPressed(0, 74) then
--                 if not rotateMode and not scaleMode then
--                     rotateMode = true
--                     scaleMode  = false
--                 elseif rotateMode then
--                     rotateMode = false
--                     scaleMode  = true
--                 else
--                     rotateMode = false
--                     scaleMode  = false
--                 end
--                 lib.notify({
--                     title       = 'Mode switched',
--                     description = currentModeName() .. ' Mode',
--                     type        = 'inform',
--                     duration    = 1500
--                 })
--                 showControls()
--             end

--             -- ── Scroll wheel adjusts speed / step ────────────────────────
--             if IsControlJustPressed(0, 15) then  -- Scroll Up
--                 if scaleMode then
--                     scaleStep   = math.min(1.0, scaleStep + 0.01)
--                 elseif rotateMode then
--                     rotateSpeed = math.min(45.0, rotateSpeed + 0.5)
--                 else
--                     moveSpeed   = math.min(2.0, moveSpeed + 0.01)
--                 end
--                 showControls()
--             end

--             if IsControlJustPressed(0, 14) then  -- Scroll Down
--                 if scaleMode then
--                     scaleStep   = math.max(0.01, scaleStep - 0.01)
--                 elseif rotateMode then
--                     rotateSpeed = math.max(0.1, rotateSpeed - 0.5)
--                 else
--                     moveSpeed   = math.max(0.005, moveSpeed - 0.01)
--                 end
--                 showControls()
--             end

--             -- ── [E] exits adjust mode ─────────────────────────────────────
--             if IsControlJustPressed(0, 38) then
--                 isAdjusting = false
--                 lib.hideTextUI()
--                 openMainMenu()
--             end
--         end
--     end)
-- end)

-- -- ─── Color & Scale dialog ─────────────────────────────────────────────────────

-- AddEventHandler('ptfx:editColorScale', function()
--     if not fxAsset or not fxEffect then
--         lib.notify({ title = 'Error', description = 'Spawn an effect first!', type = 'error' })
--         openMainMenu()
--         return
--     end

--     local input = lib.inputDialog('Edit Color & Scale', {
--         { type = 'input', label = 'Scale  (default 1.0)',       default = tostring(fxScale),    placeholder = '1.0' },
--         { type = 'input', label = 'Red    (0.0 – 10.0)',        default = tostring(fxColor.r),  placeholder = '1.0' },
--         { type = 'input', label = 'Green  (0.0 – 10.0)',        default = tostring(fxColor.g),  placeholder = '1.0' },
--         { type = 'input', label = 'Blue   (0.0 – 10.0)',        default = tostring(fxColor.b),  placeholder = '1.0' },
--         { type = 'input', label = 'Alpha  (0.0 – 1.0)',         default = tostring(fxAlpha),    placeholder = '1.0' },
--     })

--     if input then
--         fxScale   = math.max(0.01, tonumber(input[1]) or fxScale)
--         fxColor.r = math.max(0.0, tonumber(input[2]) or fxColor.r)
--         fxColor.g = math.max(0.0, tonumber(input[3]) or fxColor.g)
--         fxColor.b = math.max(0.0, tonumber(input[4]) or fxColor.b)
--         fxAlpha   = math.max(0.0, math.min(1.0, tonumber(input[5]) or fxAlpha))

--         -- Live-update on handle first (instant, no respawn flicker for color/alpha)
--         if currentFx and currentFx ~= 0 then
--             SetParticleFxLoopedColour(currentFx, fxColor.r, fxColor.g, fxColor.b, false)
--             SetParticleFxLoopedAlpha(currentFx, fxAlpha)
--             SetParticleFxLoopedScale(currentFx, fxScale)
--         end

--         -- Full respawn to guarantee scale change applied correctly
--         spawnFx()

--         lib.notify({ title = '✅ Updated', description = 'Color & scale applied', type = 'success' })
--     end

--     openMainMenu()
-- end)

-- -- ─── Restart ─────────────────────────────────────────────────────────────────

-- AddEventHandler('ptfx:restart', function()
--     if not fxAsset or not fxEffect then
--         lib.notify({ title = 'Error', description = 'Nothing to restart', type = 'error' })
--     else
--         spawnFx()
--         lib.notify({ title = '🔄 Restarted', description = fxAsset .. ' / ' .. fxEffect, type = 'inform' })
--     end
--     openMainMenu()
-- end)

-- -- ─── Delete ──────────────────────────────────────────────────────────────────

-- AddEventHandler('ptfx:delete', function()
--     if currentFx then
--         deleteFx()
--         lib.notify({ title = 'Deleted', description = 'Effect removed', type = 'inform' })
--     else
--         lib.notify({ title = 'No effect', description = 'Nothing to delete', type = 'error' })
--     end
--     openMainMenu()
-- end)

-- -- ─── Copy output code ─────────────────────────────────────────────────────────

-- AddEventHandler('ptfx:copyOutput', function()
--     if not fxAsset or not fxEffect then
--         lib.notify({ title = 'Error', description = 'No effect spawned yet!', type = 'error' })
--         openMainMenu()
--         return
--     end

--     -- Build the Lua snippet that the user can drop into any resource
--     local code = string.format(
--         '-- PTFX: %s / %s\n' ..
--         'if not HasNamedPtfxAssetLoaded("%s") then\n' ..
--         '    RequestNamedPtfxAsset("%s")\n' ..
--         '    while not HasNamedPtfxAssetLoaded("%s") do Citizen.Wait(0) end\n' ..
--         'end\n' ..
--         'UseParticleFxAssetNextCall("%s")\n' ..
--         'local fx = StartParticleFxLoopedAtCoord(\n' ..
--         '    "%s",\n' ..
--         '    %.4f, %.4f, %.4f,  -- coords (x, y, z)\n' ..
--         '    %.4f, %.4f, %.4f,  -- rotation (x, y, z)\n' ..
--         '    %.2f,              -- scale\n' ..
--         '    false, false, false, false\n' ..
--         ')\n' ..
--         'SetParticleFxLoopedColour(fx, %.4f, %.4f, %.4f, false)  -- R, G, B\n' ..
--         'SetParticleFxLoopedAlpha(fx, %.4f)\n' ..
--         '-- StopParticleFxLooped(fx, false)  -- call this to stop it',
--         fxAsset, fxEffect,
--         fxAsset, fxAsset, fxAsset,
--         fxAsset,
--         fxEffect,
--         fxCoords.x, fxCoords.y, fxCoords.z,
--         fxRot.x, fxRot.y, fxRot.z,
--         fxScale,
--         fxColor.r, fxColor.g, fxColor.b,
--         fxAlpha
--     )

--     CopyToClipboard(code)
--     lib.notify({
--         title       = '📋 Copied!',
--         description = 'Lua code copied to clipboard — paste into your resource',
--         type        = 'success',
--         duration    = 5000
--     })
--     openMainMenu()
-- end)

-- -- ─── Close ───────────────────────────────────────────────────────────────────

-- AddEventHandler('ptfx:close', function()
--     lib.notify({
--         title       = 'PTFX Placer closed',
--         description = 'Effect remains active. Use /ptfx to reopen.',
--         type        = 'inform',
--         duration    = 3000
--     })
-- end)

-- -- ─── Cleanup on resource stop ─────────────────────────────────────────────────

-- AddEventHandler('onResourceStop', function(resourceName)
--     if GetCurrentResourceName() ~= resourceName then return end
--     isAdjusting = false
--     lib.hideTextUI()
--     deleteFx()
-- end)
