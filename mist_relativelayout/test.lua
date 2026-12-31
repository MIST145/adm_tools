-- Test file for layout values
local testProps = {}

-- Test 1: prop_shelves_02 with prop_coffee_mac_01
RegisterCommand('test1', function()
    if testProps.base then
        DeleteEntity(testProps.base)
        if testProps.child then DeleteEntity(testProps.child) end
        testProps = {}
        print("^2Test props deleted")
        return
    end
    
    local model = GetHashKey("prop_shelves_02")
    RequestModel(model)
    while not HasModelLoaded(model) do Wait(0) end
    
    testProps.base = CreateObject(model, 2484.17, 1591.28, 31.72, true, true, true)
    SetEntityHeading(testProps.base, 89.15)
    print("^2prop_shelves_02 created at test location")
end)

RegisterCommand('attach1', function()
    if not testProps.base then
        print("^1Create base prop first with /test1")
        return
    end
    
    local model = GetHashKey("prop_coffee_mac_01")
    RequestModel(model)
    while not HasModelLoaded(model) do Wait(0) end
    
    testProps.child = CreateObject(model, 0, 0, 0, true, true, true)
    
    -- Using the values from console output
    AttachEntityToEntity(testProps.child, testProps.base, 0, -0.3020, -0.0280, 1.2050, -5.00, 0.00, -1.00, false, false, false, false, 2, true)
    print("^2prop_coffee_mac_01 attached to prop_shelves_02")
end)

-- Test 2: prop_ff_counter_01 with prop_laptop_01a  
RegisterCommand('test2', function()
    if testProps.base2 then
        DeleteEntity(testProps.base2)
        if testProps.child2 then DeleteEntity(testProps.child2) end
        testProps.base2, testProps.child2 = nil, nil
        print("^2Test2 props deleted")
        return
    end
    
    local model = GetHashKey("prop_ff_counter_01")
    RequestModel(model)
    while not HasModelLoaded(model) do Wait(0) end
    
    testProps.base2 = CreateObject(model, 2495.127, 1597.268, 31.720, true, true, true)
    SetEntityHeading(testProps.base2, 11.37)
    print("^2prop_ff_counter_01 created at test location")
end)

RegisterCommand('attach2', function()
    if not testProps.base2 then
        print("^1Create base prop first with /test2")
        return
    end
    
    local model = GetHashKey("prop_toaster_01")
    RequestModel(model)
    while not HasModelLoaded(model) do Wait(0) end
    
    testProps.child2 = CreateObject(model, 0, 0, 0, true, true, true)
    
    -- Using the corrected values from clipboard (prop_coffee_mac_01 on prop_ff_counter_01)
    AttachEntityToEntity(testProps.child2, testProps.base2, 0, -0.7540, -0.2110, 1.0540, 0.00, 0.00, 88.00, false, false, false, false, 2, true)
    print("^prop_toaster_01 attached to prop_ff_counter_01")
end)

-- Test 2: prop_table_03b with prop_laptop_01a  
RegisterCommand('test3', function()
    if testProps.base3 then
        DeleteEntity(testProps.base3)
        if testProps.child3 then DeleteEntity(testProps.child3) end
        testProps.base3, testProps.child3 = nil, nil
        print("^2Test2 props deleted")
        return
    end
    
    local model = GetHashKey("prop_table_03b")
    RequestModel(model)
    while not HasModelLoaded(model) do Wait(0) end
    
    testProps.base3 = CreateObject(model, 2489.013184, 1600.921753, 32.119789, true, true, true)
    SetEntityHeading(testProps.base3, 0.0)
    print("^prop_table_03b created at test location")
end)

RegisterCommand('attach3', function()
    if not testProps.base3 then
        print("^1Create base prop first with /test2")
        return
    end
    
    local model = GetHashKey("prop_monitor_01a")
    RequestModel(model)
    while not HasModelLoaded(model) do Wait(0) end
    
    testProps.child3 = CreateObject(model, 0, 0, 0, true, true, true)
    
    -- Using the corrected values from clipboard (prop_coffee_mac_01 on prop_ff_counter_01)
    AttachEntityToEntity(testProps.child3, testProps.base3, 0, 0.3910, 0.4230, 0.3900, -11.00, 0.00, -51.00, false, false, false, false, 2, true)
    print("^prop_monitor_01a attached to prop_ff_counter_01")
end)

-- Clean all test props
RegisterCommand('cleantest', function()
    for k, v in pairs(testProps) do
        if v then DeleteEntity(v) end
    end
    testProps = {}
    print("^2All test props cleaned")
end)