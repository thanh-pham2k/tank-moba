#!/usr/bin/env python3
"""Adapt raw asset packs and reference sheets from inbox/ for Tank Chaos.

- Reference sheets -> docs/references/
- Environment textures (2x2) -> assets/textures/ (256x256 RGB)
- Combat VFX (2x2) -> assets/vfx/ (256x256 RGBA, edge flood-fill bg removal)
- Raw inbox files -> archive/
- Used prompts in docs/asset_prompts/ -> archive/asset_prompts/
"""

from collections import deque
import glob
import os
import shutil
from PIL import Image, ImageOps

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
INBOX_DIR = os.path.join(ROOT, "inbox")
ARCHIVE_DIR = os.path.join(ROOT, "archive")
ARCHIVE_PROMPTS_DIR = os.path.join(ARCHIVE_DIR, "asset_prompts")
PROMPTS_DIR = os.path.join(ROOT, "docs", "asset_prompts")
REFS_DIR = os.path.join(ROOT, "docs", "references")
TEX_DIR = os.path.join(ROOT, "assets", "textures")
VFX_DIR = os.path.join(ROOT, "assets", "vfx")

REF_MAP = {
    "001-output-file-docs-references-base-assetsheet-lowpoly-png-asse.png": "base_assetsheet_lowpoly.png",
}

TEX_PACK_PREFIX = "002-output-file-inbox-tex-environment-pack"
TEX_NAMES = [
    "tex_grass_ground.png",
    "tex_dirt_ground.png",
    "tex_brick_wall.png",
    "tex_wooden_crate.png",
]

VFX_PACK_PREFIX = "003-output-file-inbox-vfx-combat-pack"
VFX_NAMES = [
    "vfx_muzzle_flash.png",
    "vfx_explosion.png",
    "vfx_hit_spark.png",
    "vfx_smoke_puff.png",
]


P6_TEXTURE_PACKS = (
    (("p6_01_terrain_3x3", "001-create-one-square-png-atlas-of-9-seamless-ground"),
     ("meadow_grass", "forest_floor", "packed_dirt", "rocky_ground", "supply_dirt",
      "fortress_paving", "fine_gravel", "mossy_ground", "bare_earth")),
    (("p6_03_tank_materials_3x3", "003-create-one-square-png-atlas-with-9-flat-material"),
     ("armor_player", "armor_enemy", "armor_fortress", "tread_rubber", "barrel_gunmetal",
      "track_links", "trim_steel", "accent_player", "accent_enemy")),
)
P6_DETAIL_TEXTURE_PACKS = (
    (("p6_05_prop_surfaces_3x3", "002-create-one-square-png-atlas-of-nine-flat-color"),
     ("prop_brick_face", "prop_boundary_steel", "prop_crate_timber", "prop_rock_round",
      "prop_rock_angular", "prop_rock_slab", "prop_tree_bark", "prop_bush_low", "prop_bush_dense")),
    (("p6_06_ground_variants_3x3", "003-create-one-square-png-texture-atlas-of-nine-seamless-ground"),
     ("forest_floor_a", "forest_floor_b", "forest_floor_c", "packed_dirt_a", "packed_dirt_b",
      "packed_dirt_c", "rocky_ground_a", "rocky_ground_b", "rocky_ground_c")),
)
P6_VFX_PACKS = (
    (("p6_04a_muzzle_flash_3x3", "005-create-one-3x3-png-sprite-flipbook-showing-a-compact"),
     "muzzle_flash", True),
    (("p6_04b_shell_impact_stone_3x3", "006-create-one-3x3-png-sprite-flipbook-showing-a-shell"),
     "shell_impact_stone", False),
    (("p6_04c_brick_break_3x3", "007-create-one-3x3-png-sprite-flipbook-showing-a-brick"),
     "brick_break", False),
)


P6_COMBAT_VFX_PACKS = (
    (("p6_13a_armor_hit_3x3", "001-generate-one-square-3-3-transparent-png-sprite-sheet-of-a-ta"),
     "armor_hit", False),
    (("p6_13b_shield_impact_3x3", "002-generate-one-square-3-3-transparent-png-sprite-sheet-of-a-pr"),
     "shield_impact", False),
    (("p6_13c_tank_destroyed_3x3", "003-generate-one-square-3-3-transparent-png-sprite-sheet-of-a-sm"),
     "tank_destroyed", False),
)


P6_EXTRA_VFX_PACKS = (
    (("p6_15a_energy_collect_3x3", "005-create-one-square-transparent-rgba-png-sprite-sheet-of-a-fas"),
     "energy_collect", False),
    (("p6_15b_crate_break_3x3", "006-create-one-square-transparent-rgba-png-sprite-sheet-for-a-wo"),
     "crate_break", False),
)
BRANDING_PACKS = (
    (("p7_16a_tank_chaos_logo", "007-create-one-original-game-wordmark-logo-for-the-exact-title"),
     "tank_chaos_logo"),
    (("p7_16b_tank_chaos_app_icon", "008-create-one-original-square-app-icon-for-tank-chaos"),
     "tank_chaos_app_icon"),
    (("p7_16c_tank_chaos_key_art", "009-create-one-original-wide-16-9-cover-illustration-for-tank"),
     "tank_chaos_key_art"),
)

P6_UI_PACKS = (
    (("p6_07_energy_icons_3x3", "004-create-one-square-png-atlas-containing-nine-separate-game-ui"),
     ("icon_energy_rapid_fire", "icon_energy_move_speed", "icon_energy_multi_shot", "icon_energy_damage",
      "icon_energy_bullet_speed", "icon_energy_shield", "icon_energy_repair", "icon_energy_piercing",
      "icon_energy_generic")),
    (("p6_08_hud_chrome_3x3", "005-create-one-square-3-3-png-atlas-with-nine-individual-blank"),
     ("ui_panel_status", "ui_panel_pickup_toast", "ui_panel_modal", "ui_button_normal",
      "ui_button_hover", "ui_button_pressed", "ui_bar_track", "ui_bar_health_fill", "ui_bar_shield_fill")),
    (("p6_14_tactical_markers_3x3", "004-create-one-square-transparent-png-atlas-of-nine-tactical"),
     ("icon_tactical_auto_lock", "icon_tactical_aim_warning", "icon_map_final_enemy",
      "icon_map_player_heading", "icon_map_enemy_contact", "icon_map_energy_contact",
      "icon_tactical_concealed", "icon_tactical_intro_direction", "icon_tactical_auto_lock_compact")),
)


def adapt_ui_atlas(src_path: str, names: tuple[str, ...]) -> None:
    outputs = []
    is_icon_pack = names[0].startswith("icon_")
    with Image.open(src_path) as source:
        for i, cell in enumerate(split_3x3(source.convert("RGBA"))):
            alpha = cell.getchannel("A")
            if alpha.getextrema()[0] == 255:
                # Transparent export preferred. Fallback removes only saturated magenta.
                for y in range(cell.height):
                    for x in range(cell.width):
                        red, green, blue, _ = cell.getpixel((x, y))
                        if red >= 215 and blue >= 215 and green <= 60:
                            cell.putpixel((x, y), (0, 0, 0, 0))
                alpha = cell.getchannel("A")
            bounds = alpha.point(lambda value: 255 if value >= 24 else 0).getbbox()
            if not bounds or bounds == (0, 0, cell.width, cell.height):
                raise ValueError(f"UI cell {names[i]} must be isolated with transparent padding")
            item = cell.crop(bounds)
            if is_icon_pack:
                item.thumbnail((56, 56), Image.Resampling.LANCZOS)
                canvas = Image.new("RGBA", (64, 64))
                canvas.paste(item, ((64 - item.width) // 2, (64 - item.height) // 2))
                item = canvas
            else:
                size = (96, 64) if i < 3 else (128, 48) if i < 6 else (96, 12)
                item = item.resize(size, Image.Resampling.LANCZOS)
            outputs.append(item)
    destination = os.path.join(ROOT, "assets", "ui")
    os.makedirs(destination, exist_ok=True)
    for name, image in zip(names, outputs):
        image.save(os.path.join(destination, f"{name}.png"))


P6_PROP_PREFIXES = (
    "p6_02_props_3x3",
    "001-create-one-square-3x3-png-reference-atlas-for-toy-like-low-p",
)
P6_PROP_NAMES = (
    "bush_low", "bush_dense", "tree_short", "rock_round", "rock_angular",
    "rock_slab", "wall_brick", "wall_boundary", "crate_supply",
)


TANK_TOP_PREFIXES = (
    "p6_17_tank_top_surfaces_3x3",
    "001-create-one-square-png-atlas-of-nine-flat-top-surface-albedo",
)
TANK_TOP_NAMES = tuple(
    f"tex_tank_{role}_{part}_top"
    for role in ("player", "patrol", "fortress")
    for part in ("hull", "turret", "track_guard")
)


def adapt_tank_top_atlas(src_path: str, names: tuple[str, ...] = TANK_TOP_NAMES) -> None:
    outputs = []
    with Image.open(src_path) as source:
        for name, cell in zip(names, split_3x3(source)):
            surface = crop_non_white(cell, margin=3)
            if min(surface.size) < 0.45 * cell.width or abs(surface.width - surface.height) > 0.13 * cell.width:
                raise ValueError(f"{name}: expected a square swatch with white padding")
            outputs.append(surface.resize((256, 256), Image.Resampling.LANCZOS))
    # These are directional, single-face textures. Keep the front and rear
    # colors intact instead of blending opposite edges like ground tiles.
    for name, image in zip(names, outputs):
        image.save(os.path.join(TEX_DIR, f"{name}.png"))


TANK_REFINED_PREFIXES = (
    "p6_19_tank_refined_surfaces_3x3",
    "003-create-one-square-3-3-png-atlas-of-nine-opaque-albedo-swatch",
)
TANK_REFINED_NAMES = tuple(name.replace("_top", "_refined_top") for name in TANK_TOP_NAMES)
TANK_STUDY_PACKS = (
    (("p6_18_tank_shape_studies_3x3", "002-create-one-3-3-square-visual-reference-sheet-for-tank"),
     ("blue_overhead", "blue_rotated_turret", "blue_three_quarter", "upper_hull", "turret",
      "tread_unit", "player", "patrol", "fortress"), "tank_shape"),
    (("p6_20_tank_shield_pickup_studies_3x3", "004-create-one-square-3-3-png-visual-reference-sheet-for-the-shi"),
     ("shield_rim", "shield_arcs", "shield_accents", "pedestal_octagon", "pedestal_circle",
      "pedestal_square", "core_amber", "core_emerald", "core_violet"), "shield_pickup"),
)
TANK_MECHANICAL_PREFIXES = (
    "p6_21_tank_mechanical_details_3x3",
    "005-create-one-original-transparent-png-atlas-of-nine-flat-mecha",
)
TANK_MECHANICAL_NAMES = tuple(f"decal_tank_{name}" for name in (
    "tow_eye_pair", "access_plate", "service_handles", "mantlet_trim", "barrel_band",
    "turret_rail", "road_wheel_hub", "track_end_cap", "track_pad_inset",
))


def adapt_study_atlas(src_path: str, names: tuple[str, ...], folder: str) -> None:
    destination = os.path.join(REFS_DIR, folder)
    os.makedirs(destination, exist_ok=True)
    with Image.open(src_path) as image:
        for cell, name in zip(split_3x3(image), names):
            cell.convert("RGB").save(os.path.join(destination, f"ref_{name}.png"))


P6_POLISH_PACKS = (
    (("p6_10_tank_decals_3x3", "001-create-one-square-3-3-png-atlas-of-nine-individual-gameplay"),
     ("decal_armor_seam", "decal_front_glacis", "decal_engine_vent", "decal_turret_hatch",
      "decal_track_guard", "decal_track_link_band", "decal_role_player", "decal_role_patrol", "decal_role_fortress")),
    (("p6_11_grass_dirt_masks_3x3", "002-create-one-square-3-3-atlas-of-nine-grayscale-terrain-blend"),
     ("mask_edge_straight", "mask_edge_wavy", "mask_edge_broken", "mask_corner_inside",
      "mask_corner_outside", "mask_curve_wide", "mask_grass_intrusion_small",
      "mask_grass_intrusion_cluster", "mask_dirt_intrusion")),
    (("p6_12_prop_detail_overlays_3x3", "003-create-one-square-3-3-png-atlas-containing-nine-isolated-tra"),
     ("decal_prop_brick_chips", "decal_prop_steel_joint", "decal_prop_crate_joinery",
      "decal_prop_round_rock_grain", "decal_prop_angular_rock_fracture", "decal_prop_slab_layers",
      "decal_prop_bark_grooves", "decal_prop_low_bush_leaves", "decal_prop_dense_bush_lobes")),
)
PROP_SURFACE_TEXTURES = (
    "brick_face", "boundary_steel", "crate_timber", "rock_round", "rock_angular",
    "rock_slab", "tree_bark", "bush_low", "bush_dense",
)


def adapt_polish_atlas(src_path: str, names: tuple[str, ...], pack: int) -> None:
    outputs = []
    with Image.open(src_path) as source:
        for cell, name in zip(split_3x3(source.convert("RGBA")), names):
            if pack == 1:
                if cell.getchannel("A").getextrema()[0] != 255:
                    raise ValueError(f"{name}: mask must be opaque")
                mask = cell.convert("L").resize((64, 64), Image.Resampling.LANCZOS)
                if mask.getextrema() != (0, 255):
                    raise ValueError(f"{name}: mask must contain grass and dirt regions")
                outputs.append((name, mask))
                continue
            alpha = cell.getchannel("A")
            bounds = alpha.point(lambda value: 255 if value >= 24 else 0).getbbox()
            if not bounds or alpha.getextrema()[0] != 0 or bounds == (0, 0, cell.width, cell.height):
                raise ValueError(f"{name}: expected one detail with transparent padding")
            decal = cell.crop(bounds)
            decal.thumbnail((116, 116), Image.Resampling.LANCZOS)
            canvas = Image.new("RGBA", (128, 128))
            canvas.paste(decal, ((128 - decal.width) // 2, (128 - decal.height) // 2))
            outputs.append((name, canvas))
    if pack == 2:
        for (_, overlay), surface in zip(outputs.copy(), PROP_SURFACE_TEXTURES):
            with Image.open(os.path.join(TEX_DIR, f"tex_prop_{surface}.png")) as source:
                base = source.convert("RGBA")
            overlay = overlay.resize((128, 128), Image.Resampling.LANCZOS)
            overlay.putalpha(overlay.getchannel("A").point(lambda value: round(value * 0.60)))
            base.alpha_composite(overlay, ((base.width - 128) // 2, (base.height - 128) // 2))
            outputs.append((f"tex_prop_{surface}_detail", base.convert("RGB")))
    for name, image in outputs:
        image.save(os.path.join(TEX_DIR, f"{name}.png"))


# Each tuple of aliases identifies one required source. A multi-atlas
# prompt stays active until every source has made it through adaptation.
MAP_OVERVIEW_PACKS = (
    (("p8_01_green_frontier_overview", "001-create-one-original-full-map-concept-image-for-green-frontie"), "green_frontier"),
    (("p8_02_desert_outpost_overview", "002-create-one-original-full-map-concept-image-for-desert-outpos"), "desert_outpost"),
    (("p8_03_frozen_valley_overview", "003-create-one-original-full-map-concept-image-for-frozen-valley"), "frozen_valley"),
    (("p8_04_industrial_zone_overview", "004-create-one-original-full-map-concept-image-for-industrial-zo"), "industrial_zone"),
    (("p8_05_volcanic_wasteland_overview", "005-create-one-original-full-map-concept-image-for-volcanic-wast"), "volcanic_wasteland"),
    (("p8_06_abandoned_city_overview", "006-create-one-original-full-map-concept-image-for-abandoned-cit"), "abandoned_city"),
    (("p8_07_toxic_swamp_overview", "007-create-one-original-full-map-concept-image-for-toxic-swamp"), "toxic_swamp"),
    (("p8_08_iron_fortress_overview", "008-create-one-original-full-map-concept-image-for-iron-fortress"), "iron_fortress"),
)

P8_SURFACE_PACKS = (
    (("p8_green_frontier_surfaces_3x3",), (
        "tex_p8_green_frontier_meadow", "tex_p8_green_frontier_woodland_floor",
        "tex_p8_green_frontier_path_dirt", "tex_p8_green_frontier_mossy_slate_top",
        "tex_p8_green_frontier_slate_layer_side", "tex_p8_green_frontier_mossy_boundary_stone",
        "tex_p8_green_frontier_pine_bark", "tex_p8_green_frontier_needle_clusters",
        "tex_p8_green_frontier_outpost_roof",
    )),
    (("p8_desert_outpost_surfaces_3x3",), (
        "tex_p8_desert_outpost_compact_sand", "tex_p8_desert_outpost_dune_ripples",
        "tex_p8_desert_outpost_sandstone_top", "tex_p8_desert_outpost_sandstone_strata",
        "tex_p8_desert_outpost_outpost_wall", "tex_p8_desert_outpost_outpost_roof",
        "tex_p8_desert_outpost_mine_face", "tex_p8_desert_outpost_canyon_rubble",
        "tex_p8_desert_outpost_outpost_paving",
    )),
    (("p8_frozen_valley_surfaces_3x3",), (
        "tex_p8_frozen_valley_powder_snow", "tex_p8_frozen_valley_snow_track",
        "tex_p8_frozen_valley_ice_lake", "tex_p8_frozen_valley_ice_shelf_top",
        "tex_p8_frozen_valley_ice_shelf_side", "tex_p8_frozen_valley_switchback_rock",
        "tex_p8_frozen_valley_frozen_roof", "tex_p8_frozen_valley_frosted_border",
        "tex_p8_frozen_valley_snow_gravel",
    )),
    (("p8_industrial_zone_surfaces_3x3",), (
        "tex_p8_industrial_zone_service_floor", "tex_p8_industrial_zone_conveyor_tread",
        "tex_p8_industrial_zone_machine_shell", "tex_p8_industrial_zone_machine_vent",
        "tex_p8_industrial_zone_pipe_shell", "tex_p8_industrial_zone_safety_plate",
        "tex_p8_industrial_zone_drum_body", "tex_p8_industrial_zone_loading_paving",
        "tex_p8_industrial_zone_drain_grate",
    )),
    (("p8_volcanic_wasteland_surfaces_3x3",), (
        "tex_p8_volcanic_wasteland_basalt_ground", "tex_p8_volcanic_wasteland_basalt_top",
        "tex_p8_volcanic_wasteland_basalt_side", "tex_p8_volcanic_wasteland_scorched_bank",
        "tex_p8_volcanic_wasteland_lava_albedo", "tex_p8_volcanic_wasteland_bridge_plate",
        "tex_p8_volcanic_wasteland_bridge_trim", "tex_p8_volcanic_wasteland_black_gravel",
        "tex_p8_volcanic_wasteland_arena_paving",
    )),
    (("p8_abandoned_city_surfaces_3x3",), (
        "tex_p8_abandoned_city_road_asphalt", "tex_p8_abandoned_city_sidewalk_concrete",
        "tex_p8_abandoned_city_facade_plaster", "tex_p8_abandoned_city_facade_masonry",
        "tex_p8_abandoned_city_facade_cut_concrete", "tex_p8_abandoned_city_roof_gravel",
        "tex_p8_abandoned_city_breach_panel", "tex_p8_abandoned_city_street_marking_white",
        "tex_p8_abandoned_city_roundabout_stone",
    )),
    (("p8_toxic_swamp_surfaces_3x3",), (
        "tex_p8_toxic_swamp_dry_bank", "tex_p8_toxic_swamp_slow_mud",
        "tex_p8_toxic_swamp_wet_shore", "tex_p8_toxic_swamp_toxic_pool",
        "tex_p8_toxic_swamp_boardwalk_top", "tex_p8_toxic_swamp_boardwalk_edge",
        "tex_p8_toxic_swamp_roots_and_bark", "tex_p8_toxic_swamp_reeds_surface",
        "tex_p8_toxic_swamp_swamp_stone",
    )),
    (("p8_iron_fortress_surfaces_3x3",), (
        "tex_p8_iron_fortress_approach_paving", "tex_p8_iron_fortress_rampart_shell",
        "tex_p8_iron_fortress_rampart_cap", "tex_p8_iron_fortress_gate_plate",
        "tex_p8_iron_fortress_gate_safety", "tex_p8_iron_fortress_turret_mount",
        "tex_p8_iron_fortress_service_bulkhead", "tex_p8_iron_fortress_yard_paving",
        "tex_p8_iron_fortress_lamp_trim",
    )),
)

P8_NON_TILED_SURFACES = {
    "tex_p8_desert_outpost_mine_face",
    "tex_p8_abandoned_city_street_marking_white",
    "tex_p8_iron_fortress_turret_mount",
    "tex_p8_frozen_industrial_trim_frozen_rock_edge_trim",
    "tex_p8_frozen_industrial_trim_industrial_machine_trim",
    "tex_p8_frozen_industrial_trim_industrial_roller_metal",
}

P8_MODULE_REF_PACKS = (
    (("p8_frozen_valley_module_refs_3x3", "001-create-exactly-one-original-png-named-p8-frozen-valley-modul"), "p8_modules/01_frozen_valley", (
        "ref_p8_frozen_valley_ice_bank_straight", "ref_p8_frozen_valley_ice_bank_corner", "ref_p8_frozen_valley_ice_bank_end",
        "ref_p8_frozen_valley_lake_ice_outcrop", "ref_p8_frozen_valley_snowy_pine_low", "ref_p8_frozen_valley_snowy_pine_tall",
        "ref_p8_frozen_valley_snow_station", "ref_p8_frozen_valley_snow_steps_and_landing", "ref_p8_frozen_valley_lake_rail_end",
    )),
    (("p8_industrial_zone_module_refs_3x3", "002-create-exactly-one-original-png-named-p8-industrial-zone-mod"), "p8_modules/02_industrial_zone", (
        "ref_p8_industrial_zone_machine_low", "ref_p8_industrial_zone_machine_tall", "ref_p8_industrial_zone_joined_pipe_elbow",
        "ref_p8_industrial_zone_tank_and_support", "ref_p8_industrial_zone_steel_frame_corner", "ref_p8_industrial_zone_conveyor_straight",
        "ref_p8_industrial_zone_conveyor_terminal", "ref_p8_industrial_zone_conveyor_support", "ref_p8_industrial_zone_machine_damaged",
    )),
    (("p8_green_frontier_module_refs_3x3", "003-create-exactly-one-original-png-named-p8-green-frontier-modu"), "p8_modules/03_green_frontier", (
        "ref_p8_green_frontier_pine_low", "ref_p8_green_frontier_pine_tall", "ref_p8_green_frontier_round_bush_cover",
        "ref_p8_green_frontier_low_rubble_grass", "ref_p8_green_frontier_moss_rock_low", "ref_p8_green_frontier_moss_rock_tall",
        "ref_p8_green_frontier_lookout_hut", "ref_p8_green_frontier_rock_platform_steps", "ref_p8_green_frontier_moss_wall_corner",
    )),
    (("p8_desert_outpost_module_refs_3x3", "004-create-exactly-one-original-png-named-p8-desert-outpost-modu"), "p8_modules/04_desert_outpost", (
        "ref_p8_desert_outpost_sandstone_terrace", "ref_p8_desert_outpost_cracked_sandstone_end", "ref_p8_desert_outpost_sand_drift_rubble",
        "ref_p8_desert_outpost_watchtower", "ref_p8_desert_outpost_supply_canopy", "ref_p8_desert_outpost_outpost_steps",
        "ref_p8_desert_outpost_low_barrier_corner", "ref_p8_desert_outpost_game_mine_lid", "ref_p8_desert_outpost_supply_crates_and_scrub",
    )),
    (("p8_volcanic_wasteland_module_refs_3x3", "005-create-exactly-one-original-png-named-p8-volcanic-wasteland-"), "p8_modules/05_volcanic_wasteland", (
        "ref_p8_volcanic_wasteland_basalt_bank_straight", "ref_p8_volcanic_wasteland_basalt_bank_corner", "ref_p8_volcanic_wasteland_basalt_bank_broken_end",
        "ref_p8_volcanic_wasteland_slag_cover_cluster", "ref_p8_volcanic_wasteland_hot_mineral_cluster", "ref_p8_volcanic_wasteland_bridge_steel_span",
        "ref_p8_volcanic_wasteland_bridge_steel_abutment", "ref_p8_volcanic_wasteland_bridge_guard_end", "ref_p8_volcanic_wasteland_basalt_arena_dais",
    )),
    (("p8_abandoned_city_module_refs_3x3", "006-create-exactly-one-original-png-named-p8-abandoned-city-modu"), "p8_modules/06_abandoned_city", (
        "ref_p8_abandoned_city_facade_low_ruin", "ref_p8_abandoned_city_facade_tall_window", "ref_p8_abandoned_city_facade_corner_l",
        "ref_p8_abandoned_city_breach_wall_intact", "ref_p8_abandoned_city_breach_wall_broken", "ref_p8_abandoned_city_curb_straight_corner",
        "ref_p8_abandoned_city_roundabout_planter", "ref_p8_abandoned_city_abandoned_vehicle", "ref_p8_abandoned_city_roadwork_barrier",
    )),
    (("p8_toxic_swamp_module_refs_3x3", "007-create-exactly-one-original-png-named-p8-toxic-swamp-module-"), "p8_modules/07_toxic_swamp", (
        "ref_p8_toxic_swamp_mud_bank_straight", "ref_p8_toxic_swamp_mud_bank_corner", "ref_p8_toxic_swamp_roots_and_stump",
        "ref_p8_toxic_swamp_reeds_and_moss_stone", "ref_p8_toxic_swamp_boardwalk_straight", "ref_p8_toxic_swamp_boardwalk_curve",
        "ref_p8_toxic_swamp_boardwalk_approach", "ref_p8_toxic_swamp_raised_swamp_hut", "ref_p8_toxic_swamp_retaining_wall_supply",
    )),
    (("p8_iron_fortress_module_refs_3x3", "008-create-exactly-one-original-png-named-p8-iron-fortress-modul"), "p8_modules/08_iron_fortress", (
        "ref_p8_iron_fortress_rampart_straight", "ref_p8_iron_fortress_rampart_corner_tower", "ref_p8_iron_fortress_gate_pier",
        "ref_p8_iron_fortress_gate_panel_closed", "ref_p8_iron_fortress_gate_panel_breached", "ref_p8_iron_fortress_turret_base_and_ring",
        "ref_p8_iron_fortress_yard_dais", "ref_p8_iron_fortress_fortress_supply_box", "ref_p8_iron_fortress_fortress_channel_end",
    )),
    (("p8_combat_readability_reference_3x3", "012-create-exactly-one-original-png-named-p8-combat-readability-"), "p8_combat_readability", (
        "ref_p8_combat_readability_reference_player_hull_tracks", "ref_p8_combat_readability_reference_player_turret_barrel", "ref_p8_combat_readability_reference_enemy_hull_turret",
        "ref_p8_combat_readability_reference_energy_dark_base", "ref_p8_combat_readability_reference_energy_ice_contrast", "ref_p8_combat_readability_reference_energy_factory_contrast",
        "ref_p8_combat_readability_reference_cover_solid", "ref_p8_combat_readability_reference_cover_breakable", "ref_p8_combat_readability_reference_concealment_bush_low",
    )),
)

P8_TRANSITION_MASK_PREFIXES = ("p8_terrain_transition_masks_3x3", "009-create-exactly-one-original-png-named-p8-terrain-transition-")
P8_TRANSITION_MASK_NAMES = (
    "mask_p8_terrain_transition_masks_grass_dirt",
    "mask_p8_terrain_transition_masks_snow_ice",
    "mask_p8_terrain_transition_masks_sand_rock",
    "mask_p8_terrain_transition_masks_mud_water",
    "mask_p8_terrain_transition_masks_basalt_lava",
    "mask_p8_terrain_transition_masks_asphalt_sidewalk",
    "mask_p8_terrain_transition_masks_edge_outer_corner",
    "mask_p8_terrain_transition_masks_edge_inner_corner",
    "mask_p8_terrain_transition_masks_shore_small_island",
)

P8_DECAL_PREFIXES = ("p8_gameplay_decals_3x3", "010-create-exactly-one-original-png-named-p8-gameplay-decals-3x3")
P8_DECAL_NAMES = (
    "decal_p8_gameplay_decals_drain_grate",
    "decal_p8_gameplay_decals_concrete_cracks",
    "decal_p8_gameplay_decals_road_wear",
    "decal_p8_gameplay_decals_moss_at_wall_foot",
    "decal_p8_gameplay_decals_fasteners_strip",
    "decal_p8_gameplay_decals_warning_stripes",
    "decal_p8_gameplay_decals_breach_corners",
    "decal_p8_gameplay_decals_hazard_border",
    "decal_p8_gameplay_decals_safe_crossing",
)

P8_TRIM_PREFIXES = ("p8_frozen_industrial_trim_3x3", "011-create-exactly-one-original-png-named-p8-frozen-industrial-t")
P8_TRIM_NAMES = (
    "tex_p8_frozen_industrial_trim_frozen_powder_snow",
    "tex_p8_frozen_industrial_trim_frozen_compacted_lane",
    "tex_p8_frozen_industrial_trim_frozen_ice_surface",
    "tex_p8_frozen_industrial_trim_frozen_rock_edge_trim",
    "tex_p8_frozen_industrial_trim_industrial_concrete",
    "tex_p8_frozen_industrial_trim_industrial_service_lane",
    "tex_p8_frozen_industrial_trim_industrial_machine_trim",
    "tex_p8_frozen_industrial_trim_industrial_roller_metal",
    "tex_p8_frozen_industrial_trim_industrial_beam_joints",
)

PROMPT_SOURCES = {
    "p8_environment_detail_3x3.md": tuple(aliases for aliases, _, _ in P8_MODULE_REF_PACKS)
    + (P8_TRANSITION_MASK_PREFIXES, P8_DECAL_PREFIXES, P8_TRIM_PREFIXES),
    "p8_terrain_surfaces_3x3.md": tuple(aliases for aliases, _ in P8_SURFACE_PACKS),
    "p8_roguelite_map_overviews.md": tuple(aliases for aliases, _ in MAP_OVERVIEW_PACKS),
    "p6_18_20_tank_visual_refinement_3x3.md": tuple(aliases for aliases, _, _ in TANK_STUDY_PACKS)
    + (TANK_REFINED_PREFIXES,),
    "p6_21_tank_mechanical_details_3x3.md": (TANK_MECHANICAL_PREFIXES,),
    "p6_17_tank_top_surfaces_3x3.md": (TANK_TOP_PREFIXES,),
    "00_base_asset_sheet_lowpoly.md": tuple((name,) for name in REF_MAP),
    "01_p6_atlas_3x3.md": tuple(aliases for aliases, _ in P6_TEXTURE_PACKS) + (P6_PROP_PREFIXES,),
    "p6_04_vfx_3x3.md": tuple(aliases for aliases, _, _ in P6_VFX_PACKS),
    "p6_13_combat_feedback_vfx_3x3.md": tuple(aliases for aliases, _, _ in P6_COMBAT_VFX_PACKS),
    "p6_05_06_texture_detail_3x3.md": tuple(aliases for aliases, _ in P6_DETAIL_TEXTURE_PACKS),
    "p6_07_08_energy_hud_3x3.md": tuple(aliases for aliases, _ in P6_UI_PACKS[:2]),
    "p6_14_tactical_markers_3x3.md": (P6_UI_PACKS[2][0],),
    "p6_15_16_finish_pve_visuals.md": tuple(aliases for aliases, _, _ in P6_EXTRA_VFX_PACKS)
    + tuple(aliases for aliases, _ in BRANDING_PACKS),
    "p6_10_12_gameplay_texture_polish_3x3.md": tuple(aliases for aliases, _ in P6_POLISH_PACKS),
    "p10_hub_garage_combat_3x3.md": (
        ("p10_hub_navigation_3x3", "001-create-an-original-tank-chaos-low-poly-arcade-asset-sheet-na"),
        ("p10_garage_ui_components_3x3", "002-create-an-original-tank-chaos-low-poly-arcade-asset-sheet-na"),
        ("p10_chassis_model_refs_3x3", "003-create-an-original-tank-chaos-low-poly-arcade-asset-sheet-na"),
        ("p10_weapon_model_refs_3x3", "004-create-an-original-tank-chaos-low-poly-arcade-asset-sheet-na"),
        ("p10_shop_equipment_icons_3x3", "005-create-an-original-tank-chaos-low-poly-arcade-asset-sheet-na"),
        ("p10_ability_hud_icons_3x3", "006-create-an-original-tank-chaos-low-poly-arcade-asset-sheet-na"),
        ("p10_shield_pulse_flipbook_3x3", "007-create-exactly-one-original-3-3-shield-pulse-vfx-png-flipboo"),
        ("p10_turbo_boost_flipbook_3x3", "008-create-exactly-one-original-3-3-turbo-boost-vfx-png-flipbook"),
        ("p10_field_repair_flipbook_3x3", "009-create-exactly-one-original-3-3-field-repair-vfx-png-flipboo"),
        ("p10_hub_hangar_background", "010-create-exactly-one-original-1920-1080-png-named-p10-hub-hang"),
    ),
}


def archive_file(source: str, directory: str) -> None:
    filename = os.path.basename(source)
    stem, extension = os.path.splitext(filename)
    destination = os.path.join(directory, filename)
    revision = 2
    while os.path.exists(destination):
        destination = os.path.join(directory, f"{stem}__{revision}{extension}")
        revision += 1
    shutil.move(source, destination)


def archive_completed_prompts() -> None:
    archived_sources = [
        os.path.basename(path)
        for directory in (
            ARCHIVE_DIR,
            os.path.join(ARCHIVE_DIR, "p6_atlases"),
            os.path.join(ARCHIVE_DIR, "p8_atlases"),
            os.path.join(ARCHIVE_DIR, "p10_atlases"),
            os.path.join(REFS_DIR, "map_concepts"),
        )
        for path in glob.glob(os.path.join(directory, "*.png"))
    ]
    for prompt, required_sources in PROMPT_SOURCES.items():
        path = os.path.join(PROMPTS_DIR, prompt)
        if not os.path.isfile(path):
            continue
        if all(any(name.startswith(aliases) for name in archived_sources) for aliases in required_sources):
            archive_file(path, ARCHIVE_PROMPTS_DIR)
            print(f"[PROMPT] Archived {prompt}")


def adapt_prop_references(src_path: str) -> None:
    frames = []
    with Image.open(src_path) as image:
        for cell, name in zip(split_3x3(image), P6_PROP_NAMES):
            rgba = remove_white_bg_floodfill(cell, threshold=235)
            alpha = rgba.getchannel("A")
            bbox = alpha.getbbox()
            if bbox is None or bbox == (0, 0, cell.width, cell.height):
                raise ValueError(f"Prop {name} must be isolated with padding")
            prop = rgba.crop(bbox)
            prop.thumbnail((448, 448), Image.Resampling.LANCZOS)
            canvas = Image.new("RGBA", (512, 512))
            canvas.paste(prop, ((512 - prop.width) // 2, 480 - prop.height))
            frames.append(canvas)
    destination = os.path.join(REFS_DIR, "props")
    os.makedirs(destination, exist_ok=True)
    for name, frame in zip(P6_PROP_NAMES, frames):
        frame.save(os.path.join(destination, f"ref_{name}.png"))


def split_3x3(image: Image.Image) -> list[Image.Image]:
    width, height = image.size
    if width != height or width % 3:
        raise ValueError(f"Expected square atlas divisible by 3, got {image.size}")
    side = width // 3
    return [
        image.crop((column * side, row * side, (column + 1) * side, (row + 1) * side))
        for row in range(3) for column in range(3)
    ]


def blend_tile_edges(tile: Image.Image, band: int = 10) -> Image.Image:
    """Match opposite edges while limiting the adjustment to a narrow band."""
    for _axis in range(2):
        width, height = tile.size
        for offset in range(band):
            left = tile.crop((offset, 0, offset + 1, height))
            right = tile.crop((width - offset - 1, 0, width - offset, height))
            weight = 0.5 * (1.0 - offset / band)
            tile.paste(Image.blend(left, right, weight), (offset, 0))
            tile.paste(Image.blend(right, left, weight), (width - offset - 1, 0))
        tile = tile.transpose(Image.Transpose.TRANSPOSE)
    return tile


def match_variant_border(tile: Image.Image, reference: Image.Image, band: int = 8) -> Image.Image:
    width, height = tile.size
    mask = Image.new("L", tile.size, 0)
    for y in range(height):
        for x in range(width):
            distance = min(x, y, width - 1 - x, height - 1 - y)
            if distance < band:
                mask.putpixel((x, y), round(255 * (1 - distance / band)))
    return Image.composite(reference, tile, mask)


def adapt_p6_atlas(src_path: str, fname: str) -> bool:
    for aliases, names, folder in TANK_STUDY_PACKS:
        if fname.startswith(aliases):
            adapt_study_atlas(src_path, names, folder)
            return True
    if fname.startswith(TANK_REFINED_PREFIXES):
        adapt_tank_top_atlas(src_path, TANK_REFINED_NAMES)
        return True
    if fname.startswith(TANK_MECHANICAL_PREFIXES):
        adapt_polish_atlas(src_path, TANK_MECHANICAL_NAMES, 0)
        return True

    if fname.startswith(TANK_TOP_PREFIXES):
        adapt_tank_top_atlas(src_path)
        return True

    for aliases, name in BRANDING_PACKS:
        if not fname.startswith(aliases):
            continue
        with Image.open(src_path) as source:
            if name.endswith("_logo"):
                logo = source.convert("RGBA")
                alpha = logo.getchannel("A")
                bounds = alpha.getbbox()
                if not bounds or alpha.getextrema()[0] != 0:
                    raise ValueError("Logo needs an alpha channel and visible lettering")
                image = ImageOps.expand(logo.crop(bounds), border=12, fill=(0, 0, 0, 0))
            elif name.endswith("_app_icon"):
                if source.width != source.height:
                    raise ValueError("App icon must be square")
                image = source.convert("RGB").resize((1024, 1024), Image.Resampling.LANCZOS)
            else:
                if abs(source.width / source.height - 16 / 9) > 0.04:
                    raise ValueError("Key art must be approximately 16:9")
                image = source.convert("RGB")
        destination = os.path.join(ROOT, "assets", "branding")
        os.makedirs(destination, exist_ok=True)
        image.save(os.path.join(destination, f"{name}.png"))
        return True

    for pack, (aliases, names) in enumerate(P6_POLISH_PACKS):
        if fname.startswith(aliases):
            adapt_polish_atlas(src_path, names, pack)
            return True

    for aliases, names in P6_UI_PACKS:
        if fname.startswith(aliases):
            adapt_ui_atlas(src_path, names)
            return True

    if fname.startswith(P6_PROP_PREFIXES):
        adapt_prop_references(src_path)
        return True

    for aliases, names in P6_TEXTURE_PACKS + P6_DETAIL_TEXTURE_PACKS:
        if not fname.startswith(aliases):
            continue
        tiles = []
        with Image.open(src_path) as image:
            for cell, name in zip(split_3x3(image), names):
                crop = crop_non_white(cell, margin=3)
                if min(crop.size) < 0.45 * cell.width or abs(crop.width - crop.height) > 0.13 * cell.width:
                    raise ValueError(f"{fname}: cell {name} must contain a centered square swatch")
                tile = crop.resize((256, 256), Image.Resampling.LANCZOS)
                tiles.append(blend_tile_edges(tile))
        if names[0] == "forest_floor_a":
            for first in (0, 3, 6):
                for i in (first + 1, first + 2):
                    tiles[i] = match_variant_border(tiles[i], tiles[first])
        for name, tile in zip(names, tiles):
            tile.save(os.path.join(TEX_DIR, f"tex_{name}.png"))
        return True

    for aliases, name, mirror_delivery in P6_VFX_PACKS + P6_COMBAT_VFX_PACKS + P6_EXTRA_VFX_PACKS:
        if not fname.startswith(aliases):
            continue
        atlas = Image.new("RGBA", (384, 384))
        with Image.open(src_path) as image:
            for i, cell in enumerate(split_3x3(image.convert("RGBA"))):
                if cell.getchannel("A").getextrema()[0] == 255:
                    cell = remove_white_bg_floodfill(cell)
                # The supplied muzzle sheet points left. Canonical re-renders follow the prompt.
                if mirror_delivery and fname.startswith(aliases[1]):
                    cell = ImageOps.mirror(cell)
                # Scale cells uniformly to preserve the artist's pivot and frame motion.
                frame = cell.resize((128, 128), Image.Resampling.LANCZOS)
                atlas.paste(frame, (i % 3 * 128, i // 3 * 128))
        atlas.save(os.path.join(VFX_DIR, f"vfx_{name}_3x3.png"))
        return True
    return False


def is_near_white(r: int, g: int, b: int, threshold: int = 242) -> bool:
    return r >= threshold and g >= threshold and b >= threshold


def crop_non_white(img: Image.Image, threshold: int = 242, margin: int = 2) -> Image.Image:
    rgb = img.convert("RGB")
    w, h = rgb.size
    px = rgb.load()
    min_x, min_y, max_x, max_y = w, h, -1, -1
    for y in range(h):
        for x in range(w):
            r, g, b = px[x, y]
            if not is_near_white(r, g, b, threshold):
                if x < min_x:
                    min_x = x
                if y < min_y:
                    min_y = y
                if x > max_x:
                    max_x = x
                if y > max_y:
                    max_y = y
    if max_x < min_x or max_y < min_y:
        return rgb
    return rgb.crop((
        min(max_x, min_x + margin),
        min(max_y, min_y + margin),
        max(min_x + 1, max_x + 1 - margin),
        max(min_y + 1, max_y + 1 - margin),
    ))


def remove_white_bg_floodfill(img: Image.Image, threshold: int = 240) -> Image.Image:
    rgba = img.convert("RGBA")
    w, h = rgba.size
    px = rgba.load()
    visited = [[False] * w for _ in range(h)]
    q = deque()

    for x in range(w):
        q.append((x, 0))
        q.append((x, h - 1))
    for y in range(h):
        q.append((0, y))
        q.append((w - 1, y))

    while q:
        x, y = q.popleft()
        if x < 0 or x >= w or y < 0 or y >= h or visited[y][x]:
            continue
        visited[y][x] = True
        r, g, b, a = px[x, y]
        if is_near_white(r, g, b, threshold):
            px[x, y] = (r, g, b, 0)
            q.append((x + 1, y))
            q.append((x - 1, y))
            q.append((x, y + 1))
            q.append((x, y - 1))

    return rgba


def center_in_square(rgba: Image.Image, size: int = 256, pad_ratio: float = 0.1) -> Image.Image:
    bbox = rgba.getbbox()
    if bbox:
        rgba = rgba.crop(bbox)
    target = int(size * (1.0 - 2.0 * pad_ratio))
    cw, ch = rgba.size
    scale = min(target / max(1, cw), target / max(1, ch))
    nw, nh = max(1, int(round(cw * scale))), max(1, int(round(ch * scale)))
    resized = rgba.resize((nw, nh), Image.Resampling.LANCZOS)
    canvas = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    canvas.paste(resized, ((size - nw) // 2, (size - nh) // 2), resized)
    return canvas


def split_2x2(img: Image.Image) -> list[Image.Image]:
    w, h = img.size
    mx, my = w // 2, h // 2
    return [
        img.crop((0, 0, mx, my)),
        img.crop((mx, 0, w, my)),
        img.crop((0, my, mx, h)),
        img.crop((mx, my, w, h)),
    ]


def adapt_map_overview(src_path: str, fname: str) -> bool:
    for aliases, name in MAP_OVERVIEW_PACKS:
        if not fname.startswith(aliases):
            continue
        with Image.open(src_path) as source:
            if source.width < 1280 or source.height < 720 or abs(source.width / source.height - 16 / 9) > 0.04:
                raise ValueError(f"{fname}: expected a landscape map overview near 16:9")
            preview = ImageOps.contain(source.convert("RGB"), (1280, 720), Image.Resampling.LANCZOS)
        canvas = Image.new("RGB", (1280, 720), "white")
        canvas.paste(preview, ((1280 - preview.width) // 2, (720 - preview.height) // 2))
        destination = os.path.join(ROOT, "assets", "maps", "previews")
        os.makedirs(destination, exist_ok=True)
        canvas.save(os.path.join(destination, f"{name}_overview.png"))
        return True
    return False


def _square_split_3x3(source: Image.Image, mode: str) -> list[Image.Image]:
    width, height = source.size
    side = min(width, height)
    if width != height:
        left = (width - side) // 2
        top = (height - side) // 2
        source = source.crop((left, top, left + side, top + side))
    if side % 3 != 0:
        target_side = ((side + 2) // 3) * 3
        source = source.resize((target_side, target_side), Image.Resampling.LANCZOS)
    return split_3x3(source.convert(mode))


def is_p8_detail_atlas(fname: str) -> bool:
    for aliases, _, _ in P8_MODULE_REF_PACKS:
        if fname.startswith(aliases):
            return True
    return fname.startswith(P8_TRANSITION_MASK_PREFIXES + P8_DECAL_PREFIXES + P8_TRIM_PREFIXES)


def adapt_p8_detail_atlas(src_path: str, fname: str) -> bool:
    for aliases, rel_dir, names in P8_MODULE_REF_PACKS:
        if not fname.startswith(aliases):
            continue
        out_dir = os.path.join(REFS_DIR, rel_dir)
        os.makedirs(out_dir, exist_ok=True)
        with Image.open(src_path) as source:
            for cell, out_name in zip(_square_split_3x3(source, "RGB"), names):
                cell.resize((512, 512), Image.Resampling.LANCZOS).save(os.path.join(out_dir, f"{out_name}.png"), "PNG")
        return True

    if fname.startswith(P8_TRANSITION_MASK_PREFIXES):
        with Image.open(src_path) as source:
            for cell, out_name in zip(_square_split_3x3(source, "L"), P8_TRANSITION_MASK_NAMES):
                cropped = cell.crop((2, 2, cell.width - 2, cell.height - 2))
                cropped.resize((256, 256), Image.Resampling.LANCZOS).save(os.path.join(TEX_DIR, f"{out_name}.png"), "PNG")
        return True

    if fname.startswith(P8_DECAL_PREFIXES):
        with Image.open(src_path) as source:
            for cell, out_name in zip(_square_split_3x3(source, "RGBA"), P8_DECAL_NAMES):
                if cell.getchannel("A").getextrema()[0] == 255:
                    cell = remove_white_bg_floodfill(cell, threshold=236)
                final = center_in_square(cell, size=256, pad_ratio=0.08)
                final.save(os.path.join(TEX_DIR, f"{out_name}.png"), "PNG")
        return True

    if fname.startswith(P8_TRIM_PREFIXES):
        with Image.open(src_path) as source:
            for cell, out_name in zip(_square_split_3x3(source, "RGB"), P8_TRIM_NAMES):
                trim = max(2, round(cell.width * 0.03))
                cropped = cell.crop((trim, trim, cell.width - trim, cell.height - trim))
                tile = cropped.resize((256, 256), Image.Resampling.LANCZOS)
                if out_name not in P8_NON_TILED_SURFACES:
                    tile = blend_tile_edges(tile, band=10)
                tile.save(os.path.join(TEX_DIR, f"{out_name}.png"), "PNG")
        return True

    return False


def adapt_p8_surface_atlas(src_path: str, fname: str) -> bool:
    for aliases, names in P8_SURFACE_PACKS:
        if not fname.startswith(aliases):
            continue
        with Image.open(src_path) as source:
            width, height = source.size
            side = min(width, height)
            if width != height:
                left = (width - side) // 2
                top = (height - side) // 2
                source = source.crop((left, top, left + side, top + side))
            if side % 3 != 0:
                target_side = ((side + 2) // 3) * 3
                source = source.resize((target_side, target_side), Image.Resampling.LANCZOS)
            cells = split_3x3(source.convert("RGB"))
            for cell, name in zip(cells, names):
                trim = max(2, round(cell.width * 0.03))
                cropped = cell.crop((trim, trim, cell.width - trim, cell.height - trim))
                tile = cropped.resize((256, 256), Image.Resampling.LANCZOS)
                if name not in P8_NON_TILED_SURFACES:
                    tile = blend_tile_edges(tile, band=10)
                tile.save(os.path.join(TEX_DIR, f"{name}.png"), "PNG")
        return True
    return False


P10_ICON_PACKS = (
    (("p10_hub_navigation_3x3", "001-create-an-original-tank-chaos-low-poly-arcade-asset-sheet-na"), (
        "ui_p10_hub_navigation_play", "ui_p10_hub_navigation_garage", "ui_p10_hub_navigation_arsenal",
        "ui_p10_hub_navigation_shop", "ui_p10_hub_navigation_chassis", "ui_p10_hub_navigation_abilities",
        "ui_p10_hub_navigation_equipment", "ui_p10_hub_navigation_back", "ui_p10_hub_navigation_settings",
    )),
    (("p10_shop_equipment_icons_3x3", "005-create-an-original-tank-chaos-low-poly-arcade-asset-sheet-na"), (
        "ui_p10_shop_equipment_icons_credit", "ui_p10_shop_equipment_icons_armor_plate",
        "ui_p10_shop_equipment_icons_grippy_tracks", "ui_p10_shop_equipment_icons_loader_kit",
        "ui_p10_shop_equipment_icons_owned", "ui_p10_shop_equipment_icons_locked",
        "ui_p10_shop_equipment_icons_equipped", "ui_p10_shop_equipment_icons_reward",
        "ui_p10_shop_equipment_icons_insufficient_credits",
    )),
    (("p10_ability_hud_icons_3x3", "006-create-an-original-tank-chaos-low-poly-arcade-asset-sheet-na"), (
        "ui_p10_ability_hud_icons_shield_pulse", "ui_p10_ability_hud_icons_turbo_boost",
        "ui_p10_ability_hud_icons_field_repair", "ui_p10_ability_hud_icons_slot_empty",
        "ui_p10_ability_hud_icons_keycap_blank", "ui_p10_ability_hud_icons_cooldown_ring",
        "ui_p10_ability_hud_icons_ready_rim", "ui_p10_ability_hud_icons_active_rim",
        "ui_p10_ability_hud_icons_blocked_badge",
    )),
)

P10_UI_CHROME_PREFIXES = ("p10_garage_ui_components_3x3", "002-create-an-original-tank-chaos-low-poly-arcade-asset-sheet-na")
P10_UI_CHROME_SPECS = (
    ("ui_p10_garage_ui_components_panel_frame", (128, 128)),
    ("ui_p10_garage_ui_components_item_card", (128, 128)),
    ("ui_p10_garage_ui_components_item_card_selected", (128, 128)),
    ("ui_p10_garage_ui_components_item_card_locked", (128, 128)),
    ("ui_p10_garage_ui_components_action_default", (160, 64)),
    ("ui_p10_garage_ui_components_action_focused", (160, 64)),
    ("ui_p10_garage_ui_components_action_pressed", (160, 64)),
    ("ui_p10_garage_ui_components_slot_frame", (96, 96)),
    ("ui_p10_garage_ui_components_stat_bar_track", (160, 32)),
)

P10_CHASSIS_PREFIXES = ("p10_chassis_model_refs_3x3", "003-create-an-original-tank-chaos-low-poly-arcade-asset-sheet-na")
P10_CHASSIS_REFS = (
    "ref_p10_chassis_model_refs_vanguard_top", "ref_p10_chassis_model_refs_vanguard_side", "ref_p10_chassis_model_refs_vanguard_three_quarter",
    "ref_p10_chassis_model_refs_scout_top", "ref_p10_chassis_model_refs_scout_side", "ref_p10_chassis_model_refs_scout_three_quarter",
    "ref_p10_chassis_model_refs_bulwark_top", "ref_p10_chassis_model_refs_bulwark_side", "ref_p10_chassis_model_refs_bulwark_three_quarter",
)

P10_WEAPON_PREFIXES = ("p10_weapon_model_refs_3x3", "004-create-an-original-tank-chaos-low-poly-arcade-asset-sheet-na")
P10_WEAPON_REFS = (
    "ref_p10_weapon_model_refs_standard_cannon", "ref_p10_weapon_model_refs_gatling_gun", "ref_p10_weapon_model_refs_rocket_launcher",
    "ref_p10_weapon_model_refs_railgun", "ref_p10_weapon_model_refs_tesla_cannon", "ref_p10_weapon_model_refs_cryo_cannon",
    "ref_p10_weapon_model_refs_flamethrower", "ref_p10_weapon_model_refs_plasma_cannon", "ref_p10_weapon_model_refs_mounting_ring",
)
P10_VFX_PACKS = (
    (("p10_shield_pulse_flipbook_3x3", "007-create-exactly-one-original-3-3-shield-pulse-vfx-png-flipboo"), "shield_pulse"),
    (("p10_turbo_boost_flipbook_3x3", "008-create-exactly-one-original-3-3-turbo-boost-vfx-png-flipbook"), "turbo_boost"),
    (("p10_field_repair_flipbook_3x3", "009-create-exactly-one-original-3-3-field-repair-vfx-png-flipboo"), "field_repair"),
)

P10_BG_PREFIXES = ("p10_hub_hangar_background", "010-create-exactly-one-original-1920-1080-png-named-p10-hub-hang")


def _extract_centered_icon(cell: Image.Image, target_size: int = 64, pad: int = 4) -> Image.Image:
    rgba = cell.convert("RGBA")
    alpha = rgba.getchannel("A")
    if alpha.getextrema()[0] == 255:
        rgba = remove_white_bg_floodfill(rgba, threshold=236)
        alpha = rgba.getchannel("A")
    bounds = alpha.point(lambda v: 255 if v >= 16 else 0).getbbox()
    if not bounds:
        raise ValueError("Empty P10 icon cell")
    cropped = rgba.crop(bounds)
    inner = target_size - 2 * pad
    cropped.thumbnail((inner, inner), Image.Resampling.LANCZOS)
    canvas = Image.new("RGBA", (target_size, target_size), (0, 0, 0, 0))
    canvas.paste(cropped, ((target_size - cropped.width) // 2, (target_size - cropped.height) // 2), cropped)
    return canvas


def adapt_p10_atlas(src_path: str, fname: str) -> bool:
    ui_dir = os.path.join(ROOT, "assets", "ui")
    os.makedirs(ui_dir, exist_ok=True)

    for aliases, names in P10_ICON_PACKS:
        if not fname.startswith(aliases):
            continue
        with Image.open(src_path) as source:
            for cell, out_name in zip(split_3x3(source.convert("RGBA")), names):
                _extract_centered_icon(cell, 64, 4).save(os.path.join(ui_dir, f"{out_name}.png"), "PNG")
        return True

    if fname.startswith(P10_UI_CHROME_PREFIXES):
        with Image.open(src_path) as source:
            for cell, (out_name, size) in zip(split_3x3(source.convert("RGBA")), P10_UI_CHROME_SPECS):
                alpha = cell.getchannel("A")
                if alpha.getextrema()[0] == 255:
                    cell = remove_white_bg_floodfill(cell, threshold=236)
                    alpha = cell.getchannel("A")
                bounds = alpha.point(lambda v: 255 if v >= 16 else 0).getbbox()
                if not bounds:
                    raise ValueError(f"Empty UI chrome cell {out_name}")
                item = cell.crop(bounds).resize(size, Image.Resampling.LANCZOS)
                item.save(os.path.join(ui_dir, f"{out_name}.png"), "PNG")
        return True

    # Catalog cards are rendered from the runtime geometry by render_tank_catalog.gd.
    if fname.startswith(P10_CHASSIS_PREFIXES):
        ref_dir = os.path.join(REFS_DIR, "p10_chassis")
        os.makedirs(ref_dir, exist_ok=True)
        with Image.open(src_path) as source:
            for cell, ref_name in zip(split_3x3(source.convert("RGB")), P10_CHASSIS_REFS):
                cell.resize((512, 512), Image.Resampling.LANCZOS).save(os.path.join(ref_dir, f"{ref_name}.png"), "PNG")
        return True

    if fname.startswith(P10_WEAPON_PREFIXES):
        ref_dir = os.path.join(REFS_DIR, "p10_weapons")
        os.makedirs(ref_dir, exist_ok=True)
        with Image.open(src_path) as source:
            for cell, ref_name in zip(split_3x3(source.convert("RGB")), P10_WEAPON_REFS):
                cell.resize((512, 512), Image.Resampling.LANCZOS).save(os.path.join(ref_dir, f"{ref_name}.png"), "PNG")
        return True

    for aliases, vfx_name in P10_VFX_PACKS:
        if not fname.startswith(aliases):
            continue
        atlas = Image.new("RGBA", (384, 384), (0, 0, 0, 0))
        with Image.open(src_path) as source:
            for idx, cell in enumerate(split_3x3(source.convert("RGBA"))):
                if cell.getchannel("A").getextrema()[0] == 255:
                    cell = remove_white_bg_floodfill(cell, threshold=236)
                frame = cell.resize((128, 128), Image.Resampling.LANCZOS)
                atlas.paste(frame, ((idx % 3) * 128, (idx // 3) * 128))
        atlas.save(os.path.join(VFX_DIR, f"vfx_{vfx_name}_3x3.png"), "PNG")
        return True

    if fname.startswith(P10_BG_PREFIXES):
        with Image.open(src_path) as source:
            bg = source.convert("RGB").resize((1920, 1080), Image.Resampling.LANCZOS)
            bg.save(os.path.join(ui_dir, "ui_p10_hub_hangar_background.png"), "PNG")
        return True

    return False


def main() -> None:
    os.makedirs(ARCHIVE_DIR, exist_ok=True)
    os.makedirs(ARCHIVE_PROMPTS_DIR, exist_ok=True)
    os.makedirs(REFS_DIR, exist_ok=True)
    os.makedirs(TEX_DIR, exist_ok=True)
    os.makedirs(VFX_DIR, exist_ok=True)

    inbox_paths = sorted(
        glob.glob(os.path.join(INBOX_DIR, "*.png")),
        key=lambda p: (os.path.basename(p).endswith(" (1).png"), os.path.basename(p)),
    )
    for src_path in inbox_paths:
        fname = os.path.basename(src_path)

        if fname.endswith(" (1).png") and is_p8_detail_atlas(fname):
            destination = os.path.join(ARCHIVE_DIR, "p8_atlases")
            os.makedirs(destination, exist_ok=True)
            archive_file(src_path, destination)
            print(f"[P8] Archived duplicate variant {fname}")

        elif adapt_map_overview(src_path, fname):
            destination = os.path.join(REFS_DIR, "map_concepts")
            os.makedirs(destination, exist_ok=True)
            archive_file(src_path, destination)
            print(f"[P8] Adapted {fname}; original retained in docs/references/map_concepts/")

        elif adapt_p8_detail_atlas(src_path, fname):
            destination = os.path.join(ARCHIVE_DIR, "p8_atlases")
            os.makedirs(destination, exist_ok=True)
            archive_file(src_path, destination)
            print(f"[P8] Adapted detail pack and archived {fname}")

        elif adapt_p8_surface_atlas(src_path, fname):
            destination = os.path.join(ARCHIVE_DIR, "p8_atlases")
            os.makedirs(destination, exist_ok=True)
            archive_file(src_path, destination)
            print(f"[P8] Adapted 9 surface textures and archived {fname}")

        elif adapt_p10_atlas(src_path, fname):
            destination = os.path.join(ARCHIVE_DIR, "p10_atlases")
            os.makedirs(destination, exist_ok=True)
            archive_file(src_path, destination)
            print(f"[P10] Adapted and archived {fname}")

        elif adapt_p6_atlas(src_path, fname):
            destination = os.path.join(ARCHIVE_DIR, "p6_atlases")
            os.makedirs(destination, exist_ok=True)
            archive_file(src_path, destination)
            print(f"[P6] Adapted and archived {fname}")

        elif fname in REF_MAP:
            dst = os.path.join(REFS_DIR, REF_MAP[fname])
            shutil.copy2(src_path, dst)
            archive_file(src_path, ARCHIVE_DIR)
            print(f"[REF] {fname} -> docs/references/{REF_MAP[fname]} (archived raw)")

        elif fname.startswith(TEX_PACK_PREFIX):
            img = Image.open(src_path)
            for cell, out_name in zip(split_2x2(img), TEX_NAMES):
                cropped = crop_non_white(cell, threshold=242, margin=4)
                tile = cropped.resize((256, 256), Image.Resampling.LANCZOS)
                tile.save(os.path.join(TEX_DIR, out_name), "PNG")
                print(f"[TEX] {out_name} -> assets/textures/{out_name}")
            archive_file(src_path, ARCHIVE_DIR)

        elif fname.startswith(VFX_PACK_PREFIX):
            img = Image.open(src_path)
            for cell, out_name in zip(split_2x2(img), VFX_NAMES):
                rgba = remove_white_bg_floodfill(cell, threshold=238)
                final = center_in_square(rgba, size=256, pad_ratio=0.08)
                final.save(os.path.join(VFX_DIR, out_name), "PNG")
                print(f"[VFX] {out_name} -> assets/vfx/{out_name}")
            archive_file(src_path, ARCHIVE_DIR)

    archive_completed_prompts()


if __name__ == "__main__":
    main()
