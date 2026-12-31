local spawnedVehicle = nil
local spawnedProp    = nil
local spawnedProp1   = nil

local function loadModel(model)
    if not IsModelInCdimage(model) then return false end
    RequestModel(model)
    local t = 0
    while not HasModelLoaded(model) and t < 500 do Wait(10); t = t + 1 end
    return HasModelLoaded(model)
end

-- /flatbed — spawna um flatbed 5.0 à frente do player
RegisterCommand("flatbed4", function()
    local model = joaat("flatbed4")
    if not loadModel(model) then print("^1[flatbed] model failed to load^0"); return end

    local ped = PlayerPedId()
    local fwd = GetEntityForwardVector(ped)
    local pos = GetEntityCoords(ped) + (fwd * 8.0)

    spawnedVehicle = CreateVehicle(model, pos.x, pos.y, pos.z, GetEntityHeading(ped), true, false)
    SetEntityAsMissionEntity(spawnedVehicle, true, true)
    SetVehicleEngineOn(spawnedVehicle, false, true, false)
    FreezeEntityPosition(spawnedVehicle, true)
    SetModelAsNoLongerNeeded(model)
    print("^2[flatbed] spawned^0")
end, false)

-- /ramp — spawna prop_metal_car_ramp e prende no flatbed
RegisterCommand("rampa_low", function()
    if not spawnedVehicle or not DoesEntityExist(spawnedVehicle) then
        print("^1[ramp] spawna o flatbed primeiro com /flatbed^0"); return
    end

    local model = joaat("ramp_low")
    -- local model = joaat("prop_metal_car_ramp")
    if not loadModel(model) then print("^1[ramp] model failed to load^0"); return end

    local pos = GetEntityCoords(spawnedVehicle)
    spawnedProp = CreateObject(model, pos.x, pos.y, pos.z, true, true, false)
    SetEntityAsMissionEntity(spawnedProp, true, true)
    SetEntityCollision(spawnedProp, true, true)
    
    -- prop_metal_car_ramp FLATBED4
    -- local boneIdx = GetEntityBoneIndexByName(spawnedVehicle, "boot")
    AttachEntityToEntity(spawnedProp, spawnedVehicle, 0,
        -0.670, -9.330, -0.950,
        13.400, 0.000, 0.000,
        false, false, true, false, false, true)

    Wait(3000)

    spawnedProp1 = CreateObject(model, pos.x, pos.y, pos.z, true, true, false)
    SetEntityAsMissionEntity(spawnedProp1, true, true)
    SetEntityCollision(spawnedProp1, true, true)

    AttachEntityToEntity(spawnedProp1, spawnedVehicle, 0,
        0.720, -9.330, -0.950,
        13.400, 0.000, 0.000,
        false, false, true, false, false, true)

    SetModelAsNoLongerNeeded(model)
    print("^2[ramp] prop attached to flatbed^0")
end, false)

-- /cleaner — deleta veículo e prop
RegisterCommand("rampa_low0", function()
    if spawnedProp and DoesEntityExist(spawnedProp) then
        SetEntityAsMissionEntity(spawnedProp, true, true)
        DeleteObject(spawnedProp)
        spawnedProp = nil
    end
    if spawnedProp1 and DoesEntityExist(spawnedProp1) then
        SetEntityAsMissionEntity(spawnedProp1, true, true)
        DeleteObject(spawnedProp1)
        spawnedProp1 = nil
    end
    if spawnedVehicle and DoesEntityExist(spawnedVehicle) then
        SetEntityAsMissionEntity(spawnedVehicle, true, true)
        DeleteVehicle(spawnedVehicle)
        spawnedVehicle = nil
    end
    print("^2[cleaner] tudo deletado^0")
end, false)

AddEventHandler("onResourceStop", function(resource)
    if resource ~= GetCurrentResourceName() then return end
    TriggerEvent("cleaner")
end)
