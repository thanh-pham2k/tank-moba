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
from PIL import Image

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
    "004-output-file-docs-references-scene-arena-keyart-png-asset-tan.png": "scene_arena_keyart.png",
    "005-output-file-docs-references-scene-gameplay-flow-8panel-png-a.png": "scene_gameplay_flow_8panel.png",
    "006-output-file-docs-references-scene-visual-evolution-6panel-pn.png": "scene_visual_evolution_6panel.png",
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

        if fname in REF_MAP:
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
            shutil.move(prompt_path, os.path.join(ARCHIVE_PROMPTS_DIR, pname))
            print(f"[PROMPT] {pname} -> archive/asset_prompts/{pname}")


if __name__ == "__main__":
    main()
