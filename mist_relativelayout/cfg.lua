ConfigRel = {}

-- Permission System
ConfigRel.UsePermissions = false
ConfigRel.RequiredAce = "layout.use"

-- Adjustment Settings
ConfigRel.DefaultMoveSpeed = 0.05
ConfigRel.DefaultRotateSpeed = 0.1
ConfigRel.FineAdjustMultiplier = 0.1 -- Holding SHIFT
ConfigRel.CamSensitivity = 2.0

-- Export Settings
ConfigRel.DefaultVarName = "attachedItem"
ConfigRel.LogToConsole = true -- Print to F8 for easy history

-- Hotkeys (Native mapping)
ConfigRel.Hotkeys = {
    openMenu = 'layout',
    toggleMode = 74,    -- [H] Move vs Rotate
    toggleCam = 44,     -- [Q] Orbit Camera
    finishAdjust = 38,  -- [E] Save & Export
    undo = 166,         -- [F5]
    redo = 167,         -- [F6]
    shiftModifier = 21  -- [LSHIFT]
}

-- BASE OBJECTS (The "Parents" or Anchors)
ConfigRel.BaseCategories = {
    ["Tables & Desks"] = {
        'prop_table_04', 'prop_table_01', 'prop_table_03b',
        'prop_table_05', 'prop_office_desk_01'
    },
    ["Counters & Shelves"] = {
        'prop_ff_counter_01', 'prop_shelves_02', 'xm_prop_base_rail_cart_01a'
    },
    ["Storage"] = {
        'prop_cabinet_02b', 'prop_tool_box_04', 'prop_crate_01a'
    },
    ["Ped Model"] = {
        'prop_ped_gib_01',
        '17mov_radiocontrol',
    },
    ["Dynos"] = {
        'kq_dyno2_blue',
        'kq_dyno_roller',
        'mist_dyno',
        'okok_dynamometer',
        'grs_ilvehicle_dyno',
        'vg_dynoprop',
    },
    ["Drink Model"] = {
        'prop_juice_dispenser',
        'prop_food_juice02',
        'prop_food_bs_tray_01',
    },
}

-- CHILD OBJECTS (The "Items" to place on top)
ConfigRel.ChildCategories = {
    ["Office & Tech"] = {
        'prop_laptop_01a', 'prop_mouse_01', 'prop_monitor_01a',
        'prop_keyboard_01a', 'prop_phone_ing', 'prop_printer_01'
    },
    ["Kitchen & Appliances"] = {
        'prop_micro_01', 'prop_micro_02', 'prop_coffee_mac_01',
        'prop_toaster_01', 'prop_kettle'
    },
    ["Decor & Misc"] = {
        'prop_tool_hammer', 'prop_pencil_01',
        'prop_plate_01', 'g_m_m_chemwork_01'
    },
    ["Ped Model"] = {
        'prop_ped_gib_01',
        '17mov_radiocontrol',
    },
    ["Dynos"] = {
        'kq_dyno2_blue',
        'kq_dyno_roller',
        'mist_dyno',
        'okok_dynamometer',
        'grs_ilvehicle_dyno',
        'vg_dynoprop',
    },
    ["Drink Model"] = {
        'prop_juice_dispenser',
        'prop_food_juice02',
        'p_ing_coffeecup_01',
        'prop_cs_paper_cup',
        'p_amb_coffeecup_01',
        'apa_prop_cs_plastic_cup_01',
        'v_res_mcofcupdirt',
        'prop_food_bs_chips',
        'prop_food_bs_burg3',
        'prop_food_bs_juice03',
    },
}