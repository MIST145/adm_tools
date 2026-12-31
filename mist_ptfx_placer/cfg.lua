Config = {}

--[[
    PTFX Presets
    Each entry: { label, asset, effect }

    - asset  = the named ptfx asset (RequestNamedPtfxAsset)
    - effect = the effect name inside that asset

    Source list: https://gist.github.com/alexguirre/af70f0122957f005a5c12bef2618a786
    Add as many custom entries as you want below.
]]
Config.Presets = {
    -- ─── ENVIRONMENT / AMBIENT ───────────────────────────────────────────
    { label = 'Steam Vent',             asset = 'core',                             effect = 'ent_amb_steam' },
    { label = 'Bubbles (Large)',        asset = 'core',                             effect = 'ent_amb_tnl_bubbles_lge' },
    { label = 'Bubbles (Small)',        asset = 'core',                             effect = 'ent_amb_tnl_bubbles_sml' },
    { label = 'Gas Jet',               asset = 'core',                             effect = 'ent_anim_gas_jet' },
    { label = 'Electrical Sparks',     asset = 'core',                             effect = 'ent_anim_electrical_sparks' },
    { label = 'Dripping Blood',        asset = 'core',                             effect = 'ent_amb_blood_drip' },
    { label = 'Sparks (Ambient)',      asset = 'core',                             effect = 'ent_amb_sparks' },
    { label = 'Rain Drip',             asset = 'core',                             effect = 'ent_amb_rain_drip' },
    { label = 'Water Fountain',        asset = 'core',                             effect = 'ent_amb_water_fountain' },
    { label = 'Smoke (Dark)',          asset = 'core',                             effect = 'exp_grd_grenade_smoke' },
    { label = 'Dust Cloud',            asset = 'core',                             effect = 'exp_grd_plane_tire_l' },
    { label = 'Explosion Dirt',        asset = 'core',                             effect = 'exp_grd_grenade_dirt' },
    { label = 'Flare',                 asset = 'core',                             effect = 'exp_grd_flare' },
    { label = 'Water Splash',          asset = 'core',                             effect = 'water_splash' },
    { label = 'Water Splash (Large)',  asset = 'core',                             effect = 'water_splash_lrg' },
    { label = 'Mud Splash',            asset = 'core',                             effect = 'veh_mud_splash' },

    -- ─── VEHICLE ─────────────────────────────────────────────────────────
    { label = 'Tyre Burnout',          asset = 'veh_tyre_compound_smoke',          effect = 'veh_tyre_burnout' },
    { label = 'Tyre Smoke (White)',    asset = 'veh_tyre_compound_smoke',          effect = 'veh_tyre_compound_smoke' },
    { label = 'Engine Steam',          asset = 'core',                             effect = 'veh_steam_engine' },
    { label = 'Exhaust Backfire',      asset = 'core',                             effect = 'veh_backfire' },
    { label = 'Turbo Exhaust',         asset = 'veh_impexp_rocket_boost',          effect = 'veh_impexp_rocket_boost' },

    -- ─── SCRIPTED / SPECIAL ──────────────────────────────────────────────
    { label = 'Weed Smoke',            asset = 'scr_bj_toke',                      effect = 'scr_bj_weed_smoke' },
    { label = 'Alien Distort',         asset = 'scr_rcbarry2',                     effect = 'scr_rcbarry2_alien_distort' },
    { label = 'Money Drop',            asset = 'scr_rcpaparazzo3',                 effect = 'scr_rcpap3_coindrop' },
    { label = 'Tear Gas',              asset = 'core',                             effect = 'weapon_teargas' },
    { label = 'Fire (Medium)',         asset = 'scr_michael_fire',                 effect = 'scr_mich4_fire' },
    { label = 'Magic Glitter',         asset = 'scr_agencyheist3b',                effect = 'scr_agency3b_vault_sparks' },

    -- ─── WEATHER ─────────────────────────────────────────────────────────
    { label = 'Snow Falling',          asset = 'core',                             effect = 'ent_amb_snow_spawn' },
    { label = 'Liquid Falling',          asset = 'core',                             effect = 'ent_sht_molten_liquid' },
    { label = 'Liquid fanta',          asset = 'scr_carwash',                             effect = 'ent_amb_car_wash_jet_soap' },
    { label = 'Liquid Machine',          asset = 'scr_carwash',                             effect = 'ent_amb_car_wash_jet' },

    -- ─── DRINKS ─────────────────────────────────────────────────────────
    { label = 'Juive',          asset = 'cut_family4',                             effect = 'cs_fam4_juice_pour' },
    { label = 'Meth',          asset = 'scr_bike_business',                             effect = 'scr_bike_meth_meth_scoop_pour' },
    { label = 'Chips',          asset = 'scr_fbi5a',                             effect = 'scr_bio_grille_singed' },
    { label = 'oil',          asset = 'core',                             effect = 'ent_sht_oil' },

    -- ─── WEAPONS ─────────────────────────────────────────────────────────
    { label = 'Muzzle Flash (Pistol)', asset = 'muzzle_flash',                     effect = 'muz_pistol_b' },
    { label = 'Muzzle Flash (Rifle)',  asset = 'muzzle_flash',                     effect = 'muz_assault_rifle' },
    { label = 'Bullet Impact',         asset = 'core',                             effect = 'bullet_dirt_large' },
}

--[[
    Movement controls defaults — adjust if you want different starting speeds.
]]
Config.Defaults = {
    moveSpeed   = 0.05,   -- metres per input-frame in Move mode
    rotateSpeed = 1.0,    -- degrees per input-frame in Rotate mode
    scaleStep   = 0.05,   -- scale delta per key-press in Scale mode
    spawnDist   = 3.0,    -- metres in front of player on first spawn
}
