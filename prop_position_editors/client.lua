-- client.lua
-- Prop Position Editor (multi-prop)
-- Refactored for safer entity handling, shared attachment logic, and lower idle polling.

local PropEditor = {
    isOpen = false,
    isMinimized = false,
    currentVehicle = nil,
    currentVehicleModelName = nil,
    currentBaseProp = nil,
    currentBasePropModelName = nil,
    basePropSelected = false,
    basePropOrigin = nil,
    props = {},
    selectedPropIndex = nil,
    doorsOpen = false,

    propModel = Config.DefaultPropModel,
    vehicleModel = Config.DefaultVehicleModel,
    limits = Config.Limits,
    vehicleModels = Config.VehicleModels,
    propModels = Config.PropModels
}

local function entity_exists(entity)
    return entity ~= nil and entity ~= 0 and DoesEntityExist(entity)
end

local function vec3_to_table(v)
    return {
        x = tonumber(v.x) or 0.0,
        y = tonumber(v.y) or 0.0,
        z = tonumber(v.z) or 0.0
    }
end

local function props_for_ui(props)
    local out = {}
    for i, p in ipairs(props or {}) do
        out[#out + 1] = {
            index = i,
            model = p.model,
            position = p.position,
            rotation = p.rotation
        }
    end
    return out
end

local function lua_literal(value)
    local valueType = type(value)

    if valueType == 'boolean' then
        return tostring(value)
    elseif valueType == 'number' then
        return tostring(value)
    elseif valueType == 'string' then
        return string.format('%q', value)
    end

    return 'nil'
end

function PropEditor:GetBaseEntity()
    if entity_exists(self.currentVehicle) then
        return self.currentVehicle
    elseif entity_exists(self.currentBaseProp) then
        return self.currentBaseProp
    end
    return nil
end

function PropEditor:AttachProp(p)
    local base = self:GetBaseEntity()
    if not p or not entity_exists(p.entity) or not base then
        return false
    end

    local attachment = Config.AttachmentSettings

    DetachEntity(p.entity, true, true)

    AttachEntityToEntity(
        p.entity,
        base,
        attachment.boneIndex,
        tonumber(p.position.x) or 0.0,
        tonumber(p.position.y) or 0.0,
        tonumber(p.position.z) or 0.0,
        tonumber(p.rotation.x) or 0.0,
        tonumber(p.rotation.y) or 0.0,
        tonumber(p.rotation.z) or 0.0,
        attachment.useSoftPinning,
        attachment.collision,
        attachment.isPed,
        attachment.vertexIndex,
        attachment.fixedRot,
        attachment.p9
    )

    return true
end

function PropEditor:ClearWorkspace()
    for i = #self.props, 1, -1 do
        local p = self.props[i]
        if p and entity_exists(p.entity) then
            DeleteObject(p.entity)
        end
        self.props[i] = nil
    end

    if entity_exists(self.currentVehicle) then
        DeleteVehicle(self.currentVehicle)
    end

    if entity_exists(self.currentBaseProp) then
        DeleteObject(self.currentBaseProp)
    end

    self.currentVehicle = nil
    self.currentVehicleModelName = nil
    self.currentBaseProp = nil
    self.currentBasePropModelName = nil
    self.basePropSelected = false
    self.basePropOrigin = nil
    self.selectedPropIndex = nil
    self.doorsOpen = false
    self:UpdateOutlines()
end

function PropEditor:UpdatePropsNUI()
    SendNUIMessage({
        type = 'propsUpdated',
        data = {
            props = props_for_ui(self.props),
            selected = self.selectedPropIndex
        }
    })
end

-- Thread to detect Left Shift when minimized.
-- No per-frame polling while the editor is closed or fully expanded.
Citizen.CreateThread(function()
    while true do
        if not PropEditor.isOpen then
            Citizen.Wait(500)
        -- elseif not PropEditor.isMinimized then
        --     Citizen.Wait(250)
        else
            Citizen.Wait(0)

            if IsControlJustPressed(0, 21) then -- Left Shift
                SendNUIMessage({ type = 'toggleMovement' })
            end
        end
    end
end)

-- NUI callbacks
RegisterNUICallback('closeEditor', function(_, cb)
    PropEditor:Close()
    cb('ok')
end)

RegisterNUICallback('minimizeEditor', function(_, cb)
    PropEditor.isMinimized = not PropEditor.isMinimized

    SendNUIMessage({
        type = 'setMinimized',
        data = { minimized = PropEditor.isMinimized }
    })

    cb('ok')
end)

RegisterNUICallback('setFocus', function(data, cb)
    SetNuiFocus(data and data.hasFocus == true, data and data.hasFocus == true)
    cb('ok')
end)

RegisterNUICallback('spawnVehicle', function(data, cb)
    PropEditor:SpawnVehicle(data and data.model)
    cb('ok')
end)

RegisterNUICallback('deleteVehicle', function(_, cb)
    PropEditor:DeleteVehicle()
    cb('ok')
end)

RegisterNUICallback('spawnBaseProp', function(data, cb)
    PropEditor:SpawnBaseProp(data and data.model)
    cb('ok')
end)

RegisterNUICallback('deleteBaseProp', function(_, cb)
    PropEditor:DeleteBaseProp()
    cb('ok')
end)

RegisterNUICallback('selectBaseProp', function(_, cb)
    PropEditor.basePropSelected = true
    local pos = { x = 0.0, y = 0.0, z = 0.0 }
    local rot = { x = 0.0, y = 0.0, z = 0.0 }
    if entity_exists(PropEditor.currentBaseProp) then
        local p = GetEntityCoords(PropEditor.currentBaseProp)
        local r = GetEntityRotation(PropEditor.currentBaseProp, 2)
        pos = { x = p.x, y = p.y, z = p.z }
        rot = { x = r.x, y = r.y, z = r.z }
        PropEditor.basePropOrigin = pos
    end
    cb({ position = { x = 0.0, y = 0.0, z = 0.0 }, rotation = rot })
end)

RegisterNUICallback('deselectBaseProp', function(_, cb)
    PropEditor.basePropSelected = false
    PropEditor.basePropOrigin = nil
    cb('ok')
end)

RegisterNUICallback('updateBasePropPosition', function(data, cb)
    if entity_exists(PropEditor.currentBaseProp) and PropEditor.basePropOrigin then
        local origin = PropEditor.basePropOrigin
        local rot = GetEntityRotation(PropEditor.currentBaseProp, 2)
        SetEntityCoordsNoOffset(
            PropEditor.currentBaseProp,
            origin.x + (tonumber(data.x) or 0.0),
            origin.y + (tonumber(data.y) or 0.0),
            origin.z + (tonumber(data.z) or 0.0),
            false, false, false
        )
        -- Re-attach all child props after moving base
        for _, p in ipairs(PropEditor.props) do
            PropEditor:AttachProp(p)
        end
    end
    cb({ ok = true })
end)

RegisterNUICallback('updateBasePropRotation', function(data, cb)
    if entity_exists(PropEditor.currentBaseProp) then
        SetEntityRotation(
            PropEditor.currentBaseProp,
            tonumber(data.x) or 0.0,
            tonumber(data.y) or 0.0,
            tonumber(data.z) or 0.0,
            2, true
        )
    end
    cb({ ok = true })
end)

RegisterNUICallback('toggleDoors', function(_, cb)
    PropEditor:ToggleVehicleDoors()
    cb('ok')
end)

RegisterNUICallback('spawnProp', function(data, cb)
    local idx = PropEditor:SpawnProp(data and data.model)

    cb({
        createdIndex = idx,
        props = props_for_ui(PropEditor.props)
    })
end)

RegisterNUICallback('selectProp', function(data, cb)
    local index = tonumber(data and data.index)

    if index and PropEditor.props[index] then
        PropEditor.selectedPropIndex = index
        PropEditor:UpdateOutlines()

        local p = PropEditor.props[index]

        cb({
            ok = true,
            index = index,
            position = p.position,
            rotation = p.rotation,
            model = p.model
        })
    else
        cb({
            ok = false,
            error = Config.GetText('errors', 'invalidIndex')
        })
    end
end)

RegisterNUICallback('updatePosition', function(data, cb)
    PropEditor:UpdateSelectedPropPosition({
        x = tonumber(data and data.x) or 0.0,
        y = tonumber(data and data.y) or 0.0,
        z = tonumber(data and data.z) or 0.0
    })

    cb({ ok = true })
end)

RegisterNUICallback('updateRotation', function(data, cb)
    PropEditor:UpdateSelectedPropRotation({
        x = tonumber(data and data.x) or 0.0,
        y = tonumber(data and data.y) or 0.0,
        z = tonumber(data and data.z) or 0.0
    })

    cb({ ok = true })
end)

RegisterNUICallback('resetPosition', function(_, cb)
    PropEditor:ResetPosition()
    cb('ok')
end)

RegisterNUICallback('copyCode', function(data, cb)
    local code = data and data.code
    if code and code ~= '' then
        -- if lib and lib.setClipboard then
        -- else
            print('^5[PropEditor — Clipboard]^7')
            lib.setClipboard(code)
            print(code)
        -- end
    end
    cb('ok')
end)

RegisterNUICallback('generateCode', function(_, cb)
    local code = PropEditor:GenerateCode()
    cb({ code = code })
    if code and code ~= Config.GetText('generation', 'noData') then
        -- if lib and lib.setClipboard then
        --     lib.setClipboard(code)
        -- else
            print('^5[PropEditor — Clipboard]^7')
            print(code)
                lib.setClipboard(code)
        -- end
    end
end)

-- RegisterNUICallback('copyCode', function(data, cb)
--     local code = data and data.code
--     if code and code ~= '' then
--         if lib and lib.setClipboard then
--             lib.setClipboard(code)
--         else
--             print('^5[PropEditor — Clipboard]^7')
--             print(code)
--         end
--     end
--     cb('ok')
-- end)

-- RegisterNUICallback('generateCode', function(_, cb)
--     local code = PropEditor:GenerateCode()
--     cb({ code = code })
--     if code and code ~= Config.GetText('generation', 'noData') then
--         if lib and lib.setClipboard then
--             lib.setClipboard(code)
--         else
--             print('^5[PropEditor — Clipboard]^7')
--             print(code)
--         end
--     end
-- end)

RegisterNUICallback('deleteProp', function(_, cb)
    PropEditor:DeleteSelectedProp()

    cb({
        ok = true,
        props = props_for_ui(PropEditor.props),
        selected = PropEditor.selectedPropIndex
    })
end)

RegisterNUICallback('deleteAll', function(_, cb)
    PropEditor:DeleteAll()
    cb('ok')
end)

-- Core functions
function PropEditor:ToggleNUI()
    self.isOpen = not self.isOpen
    SetNuiFocus(self.isOpen, self.isOpen)

    if not self.isOpen then
        SendNUIMessage({ type = 'closeEditor' })
        return
    end

    -- Never keep a stale selected index.
    if self.selectedPropIndex and not self.props[self.selectedPropIndex] then
        self.selectedPropIndex = nil
    end

    SendNUIMessage({
        type = 'openEditor',
        data = {
            vehicles = self.vehicleModels,
            props = self.propModels,
            position = { x = 0.0, y = 0.0, z = 0.0 },
            rotation = { x = 0.0, y = 0.0, z = 0.0 },
            limits = self.limits,
            sliders = Config.Sliders,
            isMinimized = self.isMinimized,
            existingProps = props_for_ui(self.props),
            selectedIndex = self.selectedPropIndex,
            texts = Config.GetUITexts()
        }
    })
end

function PropEditor:Close()
    if not self.isOpen then
        return
    end

    self.isOpen = false
    self.isMinimized = false
    SetNuiFocus(false, false)
    SendNUIMessage({ type = 'closeEditor' })
end

function PropEditor:SpawnVehicle(model)
    if type(model) ~= 'string' or model == '' then
        self:ShowNotification(
            Config.GetText('errors', 'validVehicleModel'),
            Config.Notifications.types.error
        )
        return
    end

    self:ClearWorkspace()

    local hash = GetHashKey(model)
    RequestModel(hash)

    local timeout = 0
    while not HasModelLoaded(hash) and timeout < Config.Limits.modelRequestTimeout do
        Wait(Config.Limits.modelRequestDelay)
        timeout = timeout + 1
    end

    if not HasModelLoaded(hash) then
        SetModelAsNoLongerNeeded(hash)
        self:ShowNotification(
            Config.GetText('errors', 'vehicleModelNotFound', model),
            Config.Notifications.types.error
        )
        return
    end

    local playerPed = PlayerPedId()
    if not entity_exists(playerPed) then
        SetModelAsNoLongerNeeded(hash)
        self:ShowNotification(
            Config.GetText('errors', 'vehicleModelNotFound', model),
            Config.Notifications.types.error
        )
        return
    end

    local coords = GetEntityCoords(playerPed)
    local heading = GetEntityHeading(playerPed)
    local forwardX = math.sin(math.rad(heading)) * -5.0
    local forwardY = math.cos(math.rad(heading)) * -5.0

    local vehicle = CreateVehicle(
        hash,
        coords.x + forwardX,
        coords.y + forwardY,
        coords.z,
        heading,
        true,
        false
    )

    SetModelAsNoLongerNeeded(hash)

    if not entity_exists(vehicle) then
        self:ShowNotification(
            Config.GetText('errors', 'vehicleModelNotFound', model),
            Config.Notifications.types.error
        )
        return
    end

    self.currentVehicle = vehicle
    self.currentVehicleModelName = model

    SetEntityAsMissionEntity(vehicle, true, true)
    SetVehicleEngineOn(vehicle, false, false, false)
    SetVehicleUndriveable(vehicle, true)
    SetVehicleDirtLevel(vehicle, 0.0)
    self.doorsOpen = false

    -- Capture the spawned handle so a later vehicle cannot receive these extras.
    Citizen.CreateThread(function()
        for i = Config.Limits.extrasRange.min, Config.Limits.extrasRange.max do
            if not entity_exists(vehicle) then
                break
            end

            pcall(function()
                SetVehicleExtra(vehicle, i, 1)
            end)

            Citizen.Wait(0)
        end
    end)

    SendNUIMessage({
        type = 'vehicleSpawned',
        data = { model = model }
    })
end

function PropEditor:SpawnProp(model)
    if type(model) ~= 'string' or model == '' then
        self:ShowNotification(
            Config.GetText('errors', 'validPropModel'),
            Config.Notifications.types.error
        )
        return nil
    end

    if not self:GetBaseEntity() then
        self.currentVehicle = nil
        self.currentBaseProp = nil
        self:ShowNotification(
            Config.GetText('errors', 'noVehicleFirst'),
            Config.Notifications.types.error
        )
        return nil
    end

    local hash = GetHashKey(model)
    RequestModel(hash)

    local timeout = 0
    while not HasModelLoaded(hash) and timeout < Config.Limits.modelRequestTimeout do
        Wait(Config.Limits.modelRequestDelay)
        timeout = timeout + 1
    end

    if not HasModelLoaded(hash) then
        SetModelAsNoLongerNeeded(hash)
        self:ShowNotification(
            Config.GetText('errors', 'propModelNotFound', model),
            Config.Notifications.types.error
        )
        return nil
    end

    local base = self:GetBaseEntity()
    local vehCoords = GetEntityCoords(base)
    local propEnt = CreateObject(
        hash,
        vehCoords.x,
        vehCoords.y,
        vehCoords.z,
        true,
        true,
        true
    )

    SetModelAsNoLongerNeeded(hash)

    if not entity_exists(propEnt) then
        self:ShowNotification(
            Config.GetText('errors', 'propModelNotFound', model),
            Config.Notifications.types.error
        )
        return nil
    end

    local p = {
        entity = propEnt,
        model = model,
        position = { x = 0.0, y = 0.0, z = 0.0 },
        rotation = { x = 0.0, y = 0.0, z = 0.0 }
    }

    if not self:AttachProp(p) then
        DeleteObject(propEnt)
        self:ShowNotification(
            Config.GetText('errors', 'noVehicleAvailable'),
            Config.Notifications.types.error
        )
        return nil
    end

    SetEntityAsMissionEntity(propEnt, true, true)

    self.props[#self.props + 1] = p
    self.selectedPropIndex = #self.props
    self:UpdateOutlines()

    self:ShowNotification(
        Config.GetText('success', 'propCreated', model, tostring(self.selectedPropIndex)),
        Config.Notifications.types.success
    )

    return self.selectedPropIndex
end

function PropEditor:SelectProp(index)
    index = tonumber(index)

    if not index or not self.props[index] then
        return
    end

    self.selectedPropIndex = index
    self:UpdateOutlines()

    local p = self.props[index]

    SendNUIMessage({
        type = 'propSelected',
        data = {
            index = index,
            model = p.model,
            position = p.position,
            rotation = p.rotation
        }
    })
end

function PropEditor:UpdateSelectedPropPosition(pos)
    local idx = self.selectedPropIndex
    local p = idx and self.props[idx]

    if not p then
        return
    end

    p.position = vec3_to_table(pos or {})
    self:AttachProp(p)
end

function PropEditor:UpdateSelectedPropRotation(rot)
    local idx = self.selectedPropIndex
    local p = idx and self.props[idx]

    if not p then
        return
    end

    p.rotation = vec3_to_table(rot or {})
    self:AttachProp(p)
end

function PropEditor:ResetPosition()
    local idx = self.selectedPropIndex
    local p = idx and self.props[idx]

    if not p then
        SendNUIMessage({
            type = 'positionReset',
            data = {
                position = { x = 0, y = 0, z = 0 },
                rotation = { x = 0, y = 0, z = 0 }
            }
        })
        return
    end

    p.position = { x = 0.0, y = 0.0, z = 0.0 }
    p.rotation = { x = 0.0, y = 0.0, z = 0.0 }
    self:AttachProp(p)

    SendNUIMessage({
        type = 'positionReset',
        data = {
            position = p.position,
            rotation = p.rotation
        }
    })
end

function PropEditor:GenerateCode()
    if #self.props == 0 or not self:GetBaseEntity() then
        return Config.GetText('generation', 'noData')
    end

    local lines = {}
    local attachment = Config.AttachmentSettings
    local isBaseProp = entity_exists(self.currentBaseProp) and not entity_exists(self.currentVehicle)

    lines[#lines + 1] = '-- ' .. Config.GetText('generation', 'comment')

    if isBaseProp then
        lines[#lines + 1] = string.format('-- Base Prop Model: %s (Hash: %d)', self.currentBasePropModelName or 'unknown', GetEntityModel(self.currentBaseProp))
        lines[#lines + 1] = 'function AttachPropsToBaseProp(baseProp)'
        lines[#lines + 1] = '    if not baseProp or not DoesEntityExist(baseProp) then return end'
    else
        lines[#lines + 1] = string.format('-- ' .. Config.GetText('generation', 'vehicleComment'), self.currentVehicleModelName or 'unknown', GetEntityModel(self.currentVehicle))
        lines[#lines + 1] = 'function ' .. Config.GetText('generation', 'functionName') .. '(vehicle)'
        lines[#lines + 1] = '    if not vehicle or not DoesEntityExist(vehicle) then return end'
    end

    lines[#lines + 1] = ''

    local baseVar = isBaseProp and 'baseProp' or 'vehicle'

    for i, p in ipairs(self.props) do
        local pos = p.position or {}
        local rot = p.rotation or {}

        lines[#lines + 1] = string.format('    -- Prop %d: %s', i, tostring(p.model))
        lines[#lines + 1] = string.format('    local propHash_%d = GetHashKey(%q)', i, tostring(p.model))
        lines[#lines + 1] = string.format('    RequestModel(propHash_%d)', i)
        lines[#lines + 1] = string.format('    while not HasModelLoaded(propHash_%d) do Citizen.Wait(10) end', i)
        lines[#lines + 1] = string.format('    local coords_%d = GetEntityCoords(%s)', i, baseVar)
        lines[#lines + 1] = string.format('    local prop_%d = CreateObject(propHash_%d, coords_%d.x, coords_%d.y, coords_%d.z, true, true, true)', i, i, i, i, i)
        lines[#lines + 1] = string.format(
            '    AttachEntityToEntity(prop_%d, %s, %d, %.3f, %.3f, %.3f, %.3f, %.3f, %.3f, %s, %s, %s, %s, %s, %s)',
            i, baseVar,
            tonumber(attachment.boneIndex) or 0,
            tonumber(pos.x) or 0.0, tonumber(pos.y) or 0.0, tonumber(pos.z) or 0.0,
            tonumber(rot.x) or 0.0, tonumber(rot.y) or 0.0, tonumber(rot.z) or 0.0,
            lua_literal(attachment.useSoftPinning), lua_literal(attachment.collision),
            lua_literal(attachment.isPed), lua_literal(attachment.vertexIndex),
            lua_literal(attachment.fixedRot), lua_literal(attachment.p9)
        )
        lines[#lines + 1] = string.format('    SetModelAsNoLongerNeeded(propHash_%d)', i)
        lines[#lines + 1] = string.format('    FreezeEntityPosition(prop_%d, true)', i)
        lines[#lines + 1] = ''
    end

    lines[#lines + 1] = 'end'

    return table.concat(lines, '\n')
end

function PropEditor:DeleteSelectedProp()
    local idx = self.selectedPropIndex
    local p = idx and self.props[idx]

    if not p then
        return
    end

    if entity_exists(p.entity) then
        DeleteObject(p.entity)
    end

    table.remove(self.props, idx)

    if #self.props > 0 then
        self.selectedPropIndex = math.min(idx, #self.props)
    else
        self.selectedPropIndex = nil
    end

    self:UpdateOutlines()
    self:UpdatePropsNUI()
end

function PropEditor:SpawnBaseProp(model)
    if type(model) ~= 'string' or model == '' then
        self:ShowNotification(
            Config.GetText('errors', 'validPropModel'),
            Config.Notifications.types.error
        )
        return
    end

    -- Clear existing workspace before spawning new base
    self:ClearWorkspace()

    local hash = GetHashKey(model)
    RequestModel(hash)

    local timeout = 0
    while not HasModelLoaded(hash) and timeout < Config.Limits.modelRequestTimeout do
        Wait(Config.Limits.modelRequestDelay)
        timeout = timeout + 1
    end

    if not HasModelLoaded(hash) then
        SetModelAsNoLongerNeeded(hash)
        self:ShowNotification(
            Config.GetText('errors', 'propModelNotFound', model),
            Config.Notifications.types.error
        )
        return
    end

    local playerPed = PlayerPedId()
    if not entity_exists(playerPed) then
        SetModelAsNoLongerNeeded(hash)
        return
    end

    local coords = GetEntityCoords(playerPed)
    local heading = GetEntityHeading(playerPed)
    local forwardX = math.sin(math.rad(heading)) * -3.0
    local forwardY = math.cos(math.rad(heading)) * -3.0

    local propEnt = CreateObject(
        hash,
        coords.x + forwardX,
        coords.y + forwardY,
        coords.z,
        true,
        true,
        true
    )

    SetModelAsNoLongerNeeded(hash)

    if not entity_exists(propEnt) then
        self:ShowNotification(
            Config.GetText('errors', 'propModelNotFound', model),
            Config.Notifications.types.error
        )
        return
    end

    SetEntityAsMissionEntity(propEnt, true, true)
    FreezeEntityPosition(propEnt, true)

    self.currentBaseProp = propEnt
    self.currentBasePropModelName = model

    SendNUIMessage({
        type = 'basePropSpawned',
        data = { model = model }
    })
end

function PropEditor:DeleteBaseProp()
    if entity_exists(self.currentBaseProp) then
        -- Detach all child props before deleting base
        for _, p in ipairs(self.props) do
            if entity_exists(p.entity) then
                DetachEntity(p.entity, true, true)
                DeleteObject(p.entity)
            end
        end
        self.props = {}
        self.selectedPropIndex = nil
        DeleteObject(self.currentBaseProp)
    end
    self.currentBaseProp = nil
    self.currentBasePropModelName = nil
    self:UpdateOutlines()
    SendNUIMessage({ type = 'basePropDeleted' })
end

function PropEditor:DeleteVehicle()
    self:ClearWorkspace()
    SendNUIMessage({ type = 'vehicleDeleted' })
end

function PropEditor:DeleteAll()
    self:ClearWorkspace()
    SendNUIMessage({ type = 'allDeleted' })
end

function PropEditor:ToggleVehicleDoors()
    if not entity_exists(self.currentVehicle) then
        self.currentVehicle = nil
        self.doorsOpen = false

        self:ShowNotification(
            Config.GetText('errors', 'noVehicleAvailable'),
            Config.Notifications.types.error
        )
        return
    end

    self.doorsOpen = not self.doorsOpen

    for i = 0, 5 do
        if self.doorsOpen then
            SetVehicleDoorOpen(self.currentVehicle, i, false, false)
        else
            SetVehicleDoorShut(self.currentVehicle, i, false)
        end
    end

    local message = self.doorsOpen
        and Config.GetText('info', 'doorsOpen')
        or Config.GetText('info', 'doorsClosed')

    SendNUIMessage({
        type = 'doorsToggled',
        data = { message = message }
    })
end

function PropEditor:ShowNotification(message, notificationType)
    SendNUIMessage({
        type = 'notification',
        data = {
            message = message,
            type = notificationType or Config.Notifications.types.info
        }
    })
end

function PropEditor:UpdateOutlines()
    for i, p in ipairs(self.props) do
        if p and entity_exists(p.entity) then
            local enabled = (i == self.selectedPropIndex)

            pcall(function()
                SetEntityDrawOutline(p.entity, enabled)

                if enabled then
                    SetEntityDrawOutlineColor(197, 243, 107, 255)
                end
            end)
        end
    end
end

-- Commands / Keymapping
RegisterCommand(Config.Keybinding.command, function()
    PropEditor:ToggleNUI()
end, false)

RegisterKeyMapping(
    Config.Keybinding.command,
    Config.Keybinding.description,
    'keyboard',
    Config.Keybinding.key
)

-- Cleanup on resource stop
AddEventHandler('onResourceStop', function(resourceName)
    if GetCurrentResourceName() ~= resourceName then
        return
    end

    PropEditor:ClearWorkspace()
    PropEditor:Close()
end)

-- Exports
exports('openEditor', function()
    if not PropEditor.isOpen then
        PropEditor:ToggleNUI()
    end
end)

exports('closeEditor', function()
    if PropEditor.isOpen then
        PropEditor:Close()
    end
end)

exports('getCurrentPosition', function()
    local idx = PropEditor.selectedPropIndex
    local prop = idx and PropEditor.props[idx]

    if not prop then
        return {
            position = { x = 0.0, y = 0.0, z = 0.0 },
            rotation = { x = 0.0, y = 0.0, z = 0.0 }
        }
    end

    return {
        position = prop.position,
        rotation = prop.rotation
    }
end)

exports('getAllProps', function()
    return PropEditor.props
end)

exports('getSelectedProp', function()
    local idx = PropEditor.selectedPropIndex
    return idx and PropEditor.props[idx] or nil
end)
