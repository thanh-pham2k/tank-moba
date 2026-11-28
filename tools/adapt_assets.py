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


P6_PROP_PREFIXES = (
    "p6_02_props_3x3",
    "001-create-one-square-3x3-png-reference-atlas-for-toy-like-low-p",
)
P6_PROP_NAMES = (
    "bush_low", "bush_dense", "tree_short", "rock_round", "rock_angular",
    "rock_slab", "wall_brick", "wall_boundary", "crate_supply",
)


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

    for aliases, name, mirror_delivery in P6_VFX_PACKS:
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


def main() -> None:
    os.makedirs(ARCHIVE_DIR, exist_ok=True)
    os.makedirs(ARCHIVE_PROMPTS_DIR, exist_ok=True)
    os.makedirs(REFS_DIR, exist_ok=True)
    os.makedirs(TEX_DIR, exist_ok=True)
    os.makedirs(VFX_DIR, exist_ok=True)

    for src_path in sorted(glob.glob(os.path.join(INBOX_DIR, "*.png"))):
        fname = os.path.basename(src_path)

        if adapt_p6_atlas(src_path, fname):
            destination = os.path.join(ARCHIVE_DIR, "p6_atlases")
            os.makedirs(destination, exist_ok=True)
            shutil.move(src_path, os.path.join(destination, fname))
            print(f"[P6] Adapted and archived {fname}")

        elif fname in REF_MAP:
            dst = os.path.join(REFS_DIR, REF_MAP[fname])
            shutil.copy2(src_path, dst)
            shutil.move(src_path, os.path.join(ARCHIVE_DIR, fname))
            print(f"[REF] {fname} -> docs/references/{REF_MAP[fname]} (archived raw)")

        elif fname.startswith(TEX_PACK_PREFIX):
            img = Image.open(src_path)
            for cell, out_name in zip(split_2x2(img), TEX_NAMES):
                cropped = crop_non_white(cell, threshold=242, margin=4)
                tile = cropped.resize((256, 256), Image.Resampling.LANCZOS)
                tile.save(os.path.join(TEX_DIR, out_name), "PNG")
                print(f"[TEX] {out_name} -> assets/textures/{out_name}")
            shutil.move(src_path, os.path.join(ARCHIVE_DIR, fname))

        elif fname.startswith(VFX_PACK_PREFIX):
            img = Image.open(src_path)
            for cell, out_name in zip(split_2x2(img), VFX_NAMES):
                rgba = remove_white_bg_floodfill(cell, threshold=238)
                final = center_in_square(rgba, size=256, pad_ratio=0.08)
                final.save(os.path.join(VFX_DIR, out_name), "PNG")
                print(f"[VFX] {out_name} -> assets/vfx/{out_name}")
            shutil.move(src_path, os.path.join(ARCHIVE_DIR, fname))

    if os.path.isdir(PROMPTS_DIR):
        for prompt_path in sorted(glob.glob(os.path.join(PROMPTS_DIR, "*.md"))):
            pname = os.path.basename(prompt_path)
            # Keep the linked P6 briefs available for future atlas revisions.
            if pname in {"01_p6_atlas_3x3.md", "p6_04_vfx_3x3.md", "p6_05_06_texture_detail_3x3.md"}:
                continue
            shutil.move(prompt_path, os.path.join(ARCHIVE_PROMPTS_DIR, pname))
            print(f"[PROMPT] {pname} -> archive/asset_prompts/{pname}")


if __name__ == "__main__":
    main()
