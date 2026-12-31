-- State variables for the Layout Tool
local baseEntity, childEntity = nil, nil
local baseModel, childModel = nil, nil
local isMoving, rotateMode = false, false
local moveSpeed, rotateSpeed = ConfigRel.DefaultMoveSpeed, ConfigRel.DefaultRotateSpeed
local relOffset, relRot = vector3(0.0, 0.0, 0.0), vector3(0.0, 0.0, 0.0)

-- State for UI and Camera
local lastUiUpdate = 0
local isCamActive, camObj = false, nil
local undoStack, redoStack = {}, {}

-- Native Caching for Performance
local cachedPed = nil

-- Permission check
local function HasPermission()
    if not ConfigRel.UsePermissions then return true end
    return IsPlayerAceAllowed(PlayerId(), ConfigRel.RequiredAce)
end

-- Calculation: Get the relative data for export
local function GetRelativeData()
    if not baseEntity or not childEntity then return nil end
    return {
        pos = relOffset,
        rot = relRot
    }
end

-- Apply transformations (Child relative to Base)
function ApplyRelativeTransform()
    if not baseEntity or not childEntity then return end
    
    -- Attach child to base center (0) with current relative offsets
    DetachEntity(childEntity, true, true)
    AttachEntityToEntity(childEntity, baseEntity, 0, 
        relOffset.x, relOffset.y, relOffset.z, 
        relRot.x, relRot.y, relRot.z, 
        false, false, false, false, 2, true)
end

-- NEW: Orbit Camera logic for World Objects
local function ToggleOrbitCam(state)
    if state and not camObj then
        local coords = GetEntityCoords(childEntity or baseEntity)
        camObj = CreateCam("DEFAULT_SCRIPTED_CAMERA", true)
        SetCamCoord(camObj, coords.x, coords.y + 2.0, coords.z + 1.0)
        PointCamAtEntity(camObj, childEntity or baseEntity, 0,0,0, true)
        SetCamActive(camObj, true)
        RenderScriptCams(true, false, 0, true, true)
        isCamActive = true
    elseif not state and camObj then
        RenderScriptCams(false, false, 0, true, true)
        DestroyCam(camObj)
        camObj = nil
        isCamActive = false
    end
end

-- Optimized UI for Layout Tool
local function ShowLayoutControls()
    local curTime = GetGameTimer()
    if curTime - lastUiUpdate < 100 then return end
    lastUiUpdate = curTime

    lib.showTextUI(
        '--- 📐 MIST LAYOUT TOOL ---\n' ..
        '[Arrows] Move/Rotate | [Scroll] Z-Axis\n' ..
        '[H] Mode: ' .. (rotateMode and 'ROTATE' or 'MOVE') .. ' | [Q] Orbit Cam\n' ..
        'Offset: ' .. string.format('%.3f, %.3f, %.3f', relOffset.x, relOffset.y, relOffset.z) .. '\n' ..
        '[E] Export & Finish | [ESC] Cancel',
        {position = 'right-center', style = {backgroundColor = '#1a1a1a', color = '#00ffcc'}}
    )
end

-- Export logic for Object-to-Object
local function ExportLayout()
    local data = GetRelativeData()
    if not data then return end

    local input = lib.inputDialog('📤 Export Layout Data', {
        {type = 'input', label = 'Layout Description', default = 'Mesa'}
    })
    if not input then return end

    local layoutName = input[1]
    local code = string.format(
        "-- %s Attachment\n" ..
        "AttachEntityToEntity(%s, %s, 0, %.4f, %.4f, %.4f, %.2f, %.2f, %.2f, false, false, false, false, 2, true)",
        layoutName, childModel, baseModel, relOffset.x, relOffset.y, relOffset.z, relRot.x, relRot.y, relRot.z
    )

    SendNUIMessage({string = code})
    if ConfigRel.LogToConsole then print("\n^5--- LAYOUT DATA ---\n^7-- " .. layoutName .. " Attachment\nAttachEntityToEntity(" .. childModel .. ", " .. baseModel .. ", 0, " .. string.format("%.4f, %.4f, %.4f, %.2f, %.2f, %.2f", relOffset.x, relOffset.y, relOffset.z, relRot.x, relRot.y, relRot.z) .. ", false, false, false, false, 2, true)\n^5--- END ---^7") end
    lib.notify({title = 'Exported', description = 'Layout data sent to clipboard', type = 'success'})
end

-- Main Menu Flow
lib.registerContext({
    id = 'layout_main',
    title = '📐 Mist Layout Tool',
    options = {
        {title = '1. Select Base Object', description = 'Pick the parent (e.g. Table)', icon = 'anchor', event = 'mist:selectBase'},
        {title = '2. Select Child Object', description = 'Pick the item (e.g. Microwave)', icon = 'cube', event = 'mist:selectChild'},
        {title = '3. Adjust Position', description = 'Fine-tune placement', icon = 'arrows-up-down-left-right', event = 'mist:adjustLayout'},
        {title = '🗑️ Clear Workspace', icon = 'trash', event = 'mist:cleanup'},
    }
})

-- Event: Selecting Base
AddEventHandler('mist:selectBase', function()
    local options = {}
    for cat, props in pairs(ConfigRel.BaseCategories) do
        table.insert(options, {title = cat, event = 'mist:listProps', args = {category = cat, type = 'base'}})
    end
    lib.registerContext({id = 'base_cats', title = 'Select Base Category', menu = 'layout_main', options = options})
    lib.showContext('base_cats')
end)

-- Event: Selecting Child
AddEventHandler('mist:selectChild', function()
    local options = {}
    for cat, props in pairs(ConfigRel.ChildCategories) do
        table.insert(options, {title = cat, event = 'mist:listProps', args = {category = cat, type = 'child'}})
    end
    lib.registerContext({id = 'child_cats', title = 'Select Child Category', menu = 'layout_main', options = options})
    lib.showContext('child_cats')
end)

AddEventHandler('mist:listProps', function(data)
    local source = (data.type == 'base') and ConfigRel.BaseCategories or ConfigRel.ChildCategories
    local options = {}
    for _, model in ipairs(source[data.category]) do
        table.insert(options, {title = model, event = 'mist:spawn', args = {model = model, type = data.type}})
    end
    lib.registerContext({id = 'prop_list', title = 'Pick Model', menu = 'layout_main', options = options})
    lib.showContext('prop_list')
end)

AddEventHandler('mist:spawn', function(data)
    local model = GetHashKey(data.model)
    RequestModel(model)
    while not HasModelLoaded(model) do Wait(0) end

    local coords = GetEntityCoords(PlayerPedId())
    local obj = CreateObject(model, coords.x + 3.0, coords.y + 3.0, coords.z, true, true, true)
    PlaceObjectOnGroundProperly(obj)

    if data.type == 'base' then
        if baseEntity then DeleteEntity(baseEntity) end
        baseEntity = obj
        baseModel = data.model
    else
        if childEntity then DeleteEntity(childEntity) end
        childEntity = obj
        childModel = data.model
    end
    lib.showContext('layout_main')
end)

-- Adjustment Loop
AddEventHandler('mist:adjustLayout', function()
    if not baseEntity or not childEntity then 
        return lib.notify({title = 'Error', description = 'You need both a Base and a Child object', type = 'error'}) 
    end
    
    isMoving = true
    CreateThread(function()
        while isMoving do
            Wait(0)
            ShowLayoutControls()

            local s = IsControlPressed(0, ConfigRel.Hotkeys.shiftModifier) and (moveSpeed * ConfigRel.FineAdjustMultiplier) or moveSpeed
            local rs = IsControlPressed(0, ConfigRel.Hotkeys.shiftModifier) and (rotateSpeed * ConfigRel.FineAdjustMultiplier) or rotateSpeed

            -- Cam Control
            if IsControlJustPressed(0, ConfigRel.Hotkeys.toggleCam) then ToggleOrbitCam(not isCamActive) end
            if isCamActive then
                local rx, ry = GetControlNormal(0, 1) * ConfigRel.CamSensitivity, GetControlNormal(0, 2) * ConfigRel.CamSensitivity
                local camRot = GetCamRot(camObj, 2)
                SetCamRot(camObj, camRot.x - ry, 0.0, camRot.z - rx, 2)
            end

            -- Input Mode
            if IsControlJustPressed(0, ConfigRel.Hotkeys.toggleMode) then rotateMode = not rotateMode end

            if not rotateMode then
                if IsControlPressed(0, 172) then relOffset += vector3(0, s, 0) end -- Forward
                if IsControlPressed(0, 173) then relOffset -= vector3(0, s, 0) end -- Back
                if IsControlPressed(0, 174) then relOffset -= vector3(s, 0, 0) end -- Left
                if IsControlPressed(0, 175) then relOffset += vector3(s, 0, 0) end -- Right
                if IsControlJustPressed(0, 15) then relOffset += vector3(0, 0, s*10) end -- Up
                if IsControlJustPressed(0, 14) then relOffset -= vector3(0, 0, s*10) end -- Down
            else
                if IsControlPressed(0, 172) then relRot += vector3(rs*10, 0, 0) end
                if IsControlPressed(0, 173) then relRot -= vector3(rs*10, 0, 0) end
                if IsControlPressed(0, 174) then relRot -= vector3(0, 0, rs*10) end
                if IsControlPressed(0, 175) then relRot += vector3(0, 0, rs*10) end
            end

            ApplyRelativeTransform()

            if IsControlJustPressed(0, ConfigRel.Hotkeys.finishAdjust) then
                isMoving = false
                lib.hideTextUI()
                ToggleOrbitCam(false)
                ExportLayout()
                lib.showContext('layout_main')
            end
        end
    end)
end)

-- Cleanup
AddEventHandler('mist:cleanup', function()
    if baseEntity then DeleteEntity(baseEntity) end
    if childEntity then DeleteEntity(childEntity) end
    baseEntity, childEntity = nil, nil
    lib.notify({title = 'Workspace Cleared', type = 'inform'})
end)

-- Command
RegisterCommand(ConfigRel.Hotkeys.openMenu, function()
    if HasPermission() then lib.showContext('layout_main') end
end)