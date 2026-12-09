"""Build a chained phase scene (P1, P2, ...) from an existing phase main scene.

Usage: python -I tools/build_phase_scene.py <project_root> <p1|p2>

Text-level clone of a source main scene (Apoc main for P1, Light Rampant main for P2):
strips the phase-specific nodes and strat menu rows, then adds
  - EncounterController/<Chain> (scenes/fru/common/section_chain.gd, first child)
    with one sequence node + AnimationPlayer method track per section, in play order,
  - a TetherController, optional placeholder floor / boss model / clones,
and prunes unused resources. Each dropdown entry of the phase is a checkpoint
(`checkpoint_by_seq_id`). Timeline keys live in `sections` below: edit them here
and rebuild. Regenerating overwrites the scene (node unique_ids are re-rolled).
"""
import random
import re
import sys
from pathlib import Path

root = Path(sys.argv[1])
which = sys.argv[2] if len(sys.argv) > 2 else "p1"

PLACEHOLDER_UID = "uid://bqhcjqj5exljm"
TETHER_CTRL_UID = "uid://dmp33gbqijftl"
CHAIN_SCRIPT = "res://scenes/fru/common/section_chain.gd"

# Placeholder positions: Vector3 (x, z) with North = +x, East = +z.
CR = 38.0                 # Fall of Faith clones, inside the edge
CD = CR / 2 ** 0.5
UR = 46.0                 # Utopian Sky clones, just outside the death wall (43)
UD = UR / 2 ** 0.5
IMAGE = "Fatebreaker's Image"

EMV = "EncounterMenu/EncounterMenuContainer/StratMarginContainer/LeftButtonsVBox"
MENU_REMOVE = [
    *(f"{EMV}/Opt{i}Container" for i in range(1, 6)),
    f"{EMV}/BottomHBoxContainer/MitCheckButton",
    "EncounterMenu/EncounterMenuContainer/MitCheckMarginContainer",
]

CONFIGS = {
    "p1": dict(
        src="scenes/fru/p3/p3_apoc_main.tscn",
        dst="scenes/fru/p1/p1_main.tscn",
        uid="uid://cf1ctw5ndpkho",
        root_name="P1Main",
        header="P1 Config",
        chain_node="P1Chain",
        checkpoints="{7: 0, 8: 1, 6: 2, 9: 3}",
        start_arg="--p1-start=",
        remove=["EncounterController/ApocSeq", "Arena/Visual/P3PurpleApoc", "Enemies/Boss/Oracle",
                "GroundMarkers/SpecialMarkers/ApocLights"],
        reset_deathwall=True,     # P1 arena radius 43 (scale 1)
        floor=True,
        boss_label="Fatebreaker",
        placeholders={**{n: (x, z, IMAGE) for n, (x, z) in {
            "CloneN": (UR, 0.0), "CloneNE": (UD, UD), "CloneE": (0.0, UR), "CloneSE": (-UD, UD),
            "CloneS": (-UR, 0.0), "CloneSW": (-UD, -UD), "CloneW": (0.0, -UR), "CloneNW": (UD, -UD),
            "FofCloneNW": (CD, -CD), "FofCloneN": (CR, 0.0), "FofCloneNE": (CD, CD)}.items()}},
        sections=[
            dict(script="res://scenes/fru/p1/sequences/cyclonic_utopian_seq.gd",
                 seq_node="CyclonicUtopianSeq", anim_node="CbusAnim", anim="cyclonic_utopian", length=49.0,
                 times=[
                     (0.5, "move_to_clock"), (2.7, "cast_cyclonic_break"), (10.1, "cyclonic_1"),
                     (10.2, "move_after_1"), (12.1, "cyclonic_2"), (12.2, "move_after_2"), (14.1, "cyclonic_3"),
                     (14.2, "move_after_3"), (16.1, "cyclonic_4"), (16.9, "cast_powder_mark"),
                     (19.9, "powder_mark_hit"), (24.0, "move_to_utopian"), (26.7, "cast_utopian_sky"),
                     (30.7, "utopian_sky"), (36.1, "burn_mark"), (37.0, "raise_gunblades"),
                     (38.5, "info_share_1"), (40.0, "info_share_2"), (41.5, "move_to_safe"),
                     (45.0, "cast_blasting_zone"), (45.9, "sinbound"), (46.0, "blasting_zone"),
                     (46.2, "handoff"),
                 ]),
            dict(script="res://scenes/fru/p1/sequences/turn_of_heavens_seq.gd",
                 seq_node="TurnOfHeavensSeq", anim_node="TothAnim", anim="turn_of_heavens", length=39.5,
                 times=[
                     (0.5, "move_to_clock"), (1.0, "cast_cyclonic_break"), (6.6, "cyclonic_1"),
                     (6.7, "move_after_1"), (8.6, "cyclonic_2"), (8.7, "move_after_2"), (10.6, "cyclonic_3"),
                     (10.7, "move_after_3"), (10.8, "cast_burnt_strike_lightning"), (12.6, "cyclonic_4"),
                     (12.7, "move_to_dodge"), (13.8, "turn_of_the_heavens"), (14.8, "burnt_strike_lightning"),
                     (16.5, "burnout"), (16.6, "move_to_stack"), (16.8, "cast_burnt_strike_fire"),
                     (20.8, "burnt_strike_fire"), (20.9, "move_in"), (22.8, "blastburn"), (24.0, "brightfire"),
                     (25.4, "floating_fetters"), (28.6, "sinsmoke"), (31.0, "cast_burnished_glory"),
                     (36.0, "burnished_glory"), (39.0, "handoff"),
                 ]),
            dict(script="res://scenes/fru/p1/sequences/fall_of_faith_seq.gd",
                 seq_node="FallOfFaithSeq", anim_node="FofAnim", anim="fall_of_faith", length=33.5,
                 times=[
                     (0.5, "move_to_conga"), (2.7, "cast_fall_of_faith"), (5.2, "tether_2"),
                     (7.7, "tether_3"), (10.2, "tether_4"), (13.2, "fetters_1"), (16.2, "fetters_2"),
                     (16.5, "resolve_1"), (16.8, "swap_west"), (18.5, "fetters_3"), (19.4, "resolve_2"),
                     (19.7, "swap_east"), (20.9, "fetters_4"), (21.8, "resolve_3"), (24.3, "resolve_4"),
                     (27.3, "cast_burnished_glory"), (32.3, "burnished_glory_hit"), (33.0, "handoff"),
                 ]),
            dict(script="res://scenes/fru/p1/sequences/towers_seq.gd",
                 seq_node="TowersSeq", anim_node="TowersAnim", anim="towers", length=39.0,
                 times=[
                     (0.5, "move_to_gather"), (4.9, "cast_powder_mark"), (7.9, "powder_mark_hit"),
                     (12.0, "spawn_towers"), (14.3, "cast_burnt_strike"), (14.6, "move_for_strike"),
                     (19.3, "burnt_strike"), (19.4, "move_in"), (21.1, "burnout_blastburn"),
                     (22.6, "burn_mark"), (23.1, "explosion"), (28.5, "cast_enrage"), (38.2, "enrage"),
                 ]),
        ],
    ),
    "p2": dict(
        src="scenes/fru/p2/p2_lr_main.tscn",
        dst="scenes/fru/p2/p2_main.tscn",
        uid="uid://4p6r7onjjm07",
        root_name="P2Main",
        header="P2 Config",
        enc_menu="res://scenes/fru/p2/p2_chain_enc_menu.gd",
        chain_node="P2Chain",
        checkpoints="{10: 0, 11: 1, 0: 2}",
        start_arg="--p2-start=",
        remove=[],
        reset_deathwall=False,    # P2 death wall scale 1.1 -> radius 47.3
        floor=False,
        boss_label=None,          # the real Shiva model stays
        placeholders={"ReflectionModel": (0.0, 0.0, "Oracle's Reflection"),
                      "BlueMirror": (0.0, 0.0, "Frozen Mirror (blue)"),
                      "RedMirrorA": (0.0, 0.0, "Frozen Mirror (red)"),
                      "RedMirrorB": (0.0, 0.0, "Frozen Mirror (red)")},
        sections=[
            dict(script="res://scenes/fru/p2/sequences/diamond_dust_seq.gd",
                 seq_node="DiamondDustSeq", anim_node="DiamondDustAnim", anim="diamond_dust", length=59.0,
                 times=[
                     (0.3, "cast_mirror_image"), (0.5, "move_to_spread"), (2.8, "mirror_image"),
                     (4.9, "cast_diamond_dust"), (9.9, "diamond_dust"), (12.6, "cast_kick"),
                     (13.5, "frigid_stone_markers"), (13.6, "move_to_kick"), (13.7, "icicle_tell_2"),
                     (14.6, "icicle_tell_3"), (18.6, "kick"),
                     (18.7, "move_after_kick"), (19.5, "house_of_light"), (21.2, "frigid_stone"),
                     (21.3, "move_to_stack"), (21.6, "icicle_1"), (22.4, "reflection_moves"),
                     (25.5, "heavenly_strike"), (25.6, "icicle_2"), (26.0, "cast_sinbound_holy"), (27.0, "move_holy_1"),
                     (28.6, "frigid_needle"), (29.5, "icicle_3"), (29.51, "holy_1"), (29.6, "move_holy_2"),
                     (30.9, "holy_2"), (31.0, "move_holy_3"), (32.5, "holy_3"), (32.6, "move_holy_4"),
                     (33.0, "cast_shining_armor"), (34.1, "holy_4"), (34.2, "move_holy_end"),
                     (36.5, "face_outward"), (37.9, "shining_armor"), (41.5, "cast_twin"),
                     (41.6, "twin_setup"), (44.5, "twin_1"), (44.6, "twin_slide"), (46.6, "twin_2"),
                     (47.0, "ice_off"), (52.3, "cast_hallowed_ray"), (57.3, "hallowed_ray"),
                     (58.0, "handoff"),
                 ]),
            dict(script="res://scenes/fru/p2/sequences/mirror_mirror_seq.gd",
                 seq_node="MirrorMirrorSeq", anim_node="MirrorMirrorAnim", anim="mirror_mirror", length=41.0,
                 times=[
                     (0.5, "gather"), (6.0, "cast_mirror_mirror"), (9.0, "mirrors_appear"),
                     (9.5, "move_to_blue"), (16.1, "cast_scythe_kick"), (23.1, "scythe_kick"),
                     (23.5, "cast_reflected"), (23.6, "move_to_red"), (33.2, "reflected_kick"),
                     (33.4, "show_orbs"), (39.3, "banish"), (40.6, "boss_to_centre"), (40.7, "handoff"),
                 ]),
            # The original Light Rampant sequence, kept as is (its own timeline,
            # Light Rampant cast at 3.0 = cactbot 327.7) + a handoff key; Mana forced.
            dict(keep_node="EncounterController/LightRampSeq", anim_resource="Animation_pevb2",
                 props="force_strat = 3", times=[(46.0, "handoff")]),
        ],
    ),
}
cfg = CONFIGS[which]
src = (root / cfg["src"]).read_text(encoding="utf-8")
dst = root / cfg["dst"]

# ---- split into blocks ------------------------------------------------------
blocks = re.split(r"\n(?=\[)", src.strip("\n"))
header, rest = blocks[0], blocks[1:]
assert header.startswith("[gd_scene")


def kind(b):
    return re.match(r"\[(\w+)", b).group(1)


def attr(b, name):
    m = re.search(r"(?<![\w])" + name + r'="([^"]*)"', b.split("\n", 1)[0])
    return m.group(1) if m else None


def node_path(b):
    name, parent = attr(b, "name"), attr(b, "parent")
    if parent is None:
        return ""
    return name if parent == "." else parent + "/" + name


# ---- remove nodes -----------------------------------------------------------
REMOVE = MENU_REMOVE + cfg["remove"]


def removed(path):
    return path is not None and any(path == r or path.startswith(r + "/") for r in REMOVE)


def conn_removed(b):
    f, t = attr(b, "from"), attr(b, "to")
    return removed(f) or removed(t) or "MitCheckMarginContainer" in b


kept = []
for b in rest:
    k = kind(b)
    if k == "node" and removed(node_path(b)):
        continue
    if k == "connection" and conn_removed(b):
        continue
    kept.append(b)

# ---- edit existing nodes ----------------------------------------------------
used_ids = set(int(x) for x in re.findall(r"unique_id=(\d+)", src))


def new_uid():
    while True:
        n = random.randint(10_000_000, 2_000_000_000)
        if n not in used_ids:
            used_ids.add(n)
            return n


out = []
for b in kept:
    if kind(b) == "node":
        p = node_path(b)
        if p == "":
            b = re.sub(r'name="[^"]*"', f'name="{cfg["root_name"]}"', b, count=1)
        elif p == "EncounterMenu":
            b = re.sub(r'script = ExtResource\("[^"]+"\)', 'script = ExtResource("phase_enc_menu")', b)
        elif p == f"{EMV}/HeaderLabel":
            b = re.sub(r'text = "[^"]*"', f'text = "{cfg["header"]}"', b)
        elif p == "Arena/DeathWall" and cfg["reset_deathwall"]:
            b = re.sub(r"\ntransform = Transform3D\([^)]*\)", "", b)
    out.append(b)
kept = out


# ---- kept sections (an existing sequence node moved under the chain) ---------
def extra_track(anim_block, sec, seq_name):
    n = len(set(re.findall(r"tracks/(\d+)/type", anim_block)))
    times = ", ".join(f"{t:g}" for t, _ in sec["times"])
    trans = ", ".join("1" for _ in sec["times"])
    values = ", ".join('{\n"args": [],\n"method": &"%s"\n}' % m for _, m in sec["times"])
    return anim_block + f"""
tracks/{n}/type = "method"
tracks/{n}/imported = false
tracks/{n}/enabled = true
tracks/{n}/path = NodePath("{seq_name}")
tracks/{n}/interp = 1
tracks/{n}/loop_wrap = true
tracks/{n}/keys = {{
"times": PackedFloat32Array({times}),
"transitions": PackedFloat32Array({trans}),
"values": [{values}]
}}"""


kept_section_blocks = {}
for sec in cfg["sections"]:
    if "keep_node" not in sec:
        continue
    kn = sec["keep_node"]
    old_parent = kn.rsplit("/", 1)[0]
    new_parent = f'{old_parent}/{cfg["chain_node"]}'
    seq_name = kn.rsplit("/", 1)[1]
    blocks_out, rest_kept = [], []
    for b in kept:
        p = node_path(b) if kind(b) == "node" else None
        if p is not None and (p == kn or p.startswith(kn + "/")):
            par = attr(b, "parent")
            b = b.replace(f'parent="{par}"', f'parent="{new_parent}{par[len(old_parent):]}"', 1)
            if p == kn and sec.get("props"):
                # Props go after the node's lines (script = ...): Godot drops a
                # script property that is set before the script is assigned.
                b = b.rstrip("\n") + "\n" + sec["props"]
            blocks_out.append(b)
        elif kind(b) == "sub_resource" and attr(b, "id") == sec["anim_resource"]:
            rest_kept.append(extra_track(b, sec, seq_name))
        else:
            rest_kept.append(b)
    assert blocks_out, f"keep_node not found: {kn}"
    kept = rest_kept
    kept_section_blocks[kn] = blocks_out


# ---- new resources ----------------------------------------------------------
def anim_resources(i, sec):
    times = ", ".join(f"{t:g}" for t, _ in sec["times"])
    trans = ", ".join("1" for _ in sec["times"])
    values = ", ".join('{\n"args": [],\n"method": &"%s"\n}' % m for _, m in sec["times"])
    return [
        f"""[sub_resource type="Animation" id="Animation_sec{i}"]
resource_name = "{sec['anim']}"
length = {sec['length']}
step = 0.1
tracks/0/type = "method"
tracks/0/imported = false
tracks/0/enabled = true
tracks/0/path = NodePath(".")
tracks/0/interp = 1
tracks/0/loop_wrap = true
tracks/0/keys = {{
"times": PackedFloat32Array({times}),
"transitions": PackedFloat32Array({trans}),
"values": [{values}]
}}""",
        f"""[sub_resource type="AnimationLibrary" id="AnimationLibrary_sec{i}"]
_data = {{
&"{sec['anim']}": SubResource("Animation_sec{i}")
}}""",
    ]


SECTIONS = cfg["sections"]
new_ext = [
    f'[ext_resource type="Script" path="{cfg.get("enc_menu", "res://scenes/fru/p1/p1_enc_menu.gd")}" id="phase_enc_menu"]',
    f'[ext_resource type="Script" path="{CHAIN_SCRIPT}" id="phase_chain"]',
    *(f'[ext_resource type="Script" path="{sec["script"]}" id="sec{i}"]' for i, sec in enumerate(SECTIONS)
      if "script" in sec),
    f'[ext_resource type="PackedScene" uid="{PLACEHOLDER_UID}" path="res://scenes/fru/p1/enemies/fatebreaker_placeholder.tscn" id="fb_placeholder"]',
    f'[ext_resource type="PackedScene" uid="{TETHER_CTRL_UID}" path="res://scenes/common/controllers/tether_controller.tscn" id="tether_ctrl"]',
]
new_sub = [
    *(r for i, sec in enumerate(SECTIONS) if "script" in sec for r in anim_resources(i, sec)),
    """[sub_resource type="StandardMaterial3D" id="StandardMaterial3D_phasefloor"]
albedo_color = Color(0.32, 0.31, 0.3, 1)
roughness = 0.9""",
    """[sub_resource type="CylinderMesh" id="CylinderMesh_phasefloor"]
material = SubResource("StandardMaterial3D_phasefloor")
top_radius = 43.0
bottom_radius = 43.0
height = 0.1
radial_segments = 128""",
]


def node(name, parent, body="", type_=None, instance=None):
    head = f'[node name="{name}"'
    if type_:
        head += f' type="{type_}"'
    head += f' parent="{parent}" unique_id={new_uid()}'
    if instance:
        head += f' instance=ExtResource("{instance}")'
    head += "]"
    return head + ("\n" + body if body else "")


chain = cfg["chain_node"]
section_nodes = []
for i, sec in enumerate(SECTIONS):
    if "keep_node" in sec:
        section_nodes.extend(kept_section_blocks[sec["keep_node"]])
        continue
    section_nodes.append(node(sec["seq_node"], f"EncounterController/{chain}",
                              f'script = ExtResource("sec{i}")', type_="Node"))
    section_nodes.append(node(sec["anim_node"], f'EncounterController/{chain}/{sec["seq_node"]}',
                              f'unique_name_in_owner = true\nlibraries/ = SubResource("AnimationLibrary_sec{i}")',
                              type_="AnimationPlayer"))

enemy_nodes = []
if cfg["boss_label"]:
    enemy_nodes.append(node("BossModel", "Enemies/Boss",
                            f'unique_name_in_owner = true\nlabel_text = "{cfg["boss_label"]}"',
                            instance="fb_placeholder"))
for n, (x, z, label) in cfg["placeholders"].items():
    enemy_nodes.append(node(n, "Enemies",
                            "unique_name_in_owner = true\n"
                            f"transform = Transform3D(1.22, 0, 0, 0, 1.22, 0, 0, 0, 1.22, {x:.3f}, 0, {z:.3f})\n"
                            "visible = false\n"
                            f'label_text = "{label}"',
                            instance="fb_placeholder"))

new_nodes_after = {
    "EncounterController": [
        node(chain, "EncounterController",
             f'script = ExtResource("phase_chain")\ncheckpoint_by_seq_id = {cfg["checkpoints"]}\n'
             f'start_arg = "{cfg["start_arg"]}"', type_="Node"),
        *section_nodes,
        node("TetherController", ".", "unique_name_in_owner = true", instance="tether_ctrl"),
    ],
    "Enemies/Boss/HitboxRing/Trace": enemy_nodes,
}
if cfg["floor"]:
    new_nodes_after["Arena/Visual"] = [
        node("PhaseFloor", "Arena/Visual",
             'transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 0, -0.06, 0)\nmesh = SubResource("CylinderMesh_phasefloor")',
             type_="MeshInstance3D"),
    ]

final = []
for b in kept:
    final.append(b)
    if kind(b) == "node":
        p = node_path(b)
        if p in new_nodes_after:
            final.extend(new_nodes_after.pop(p))
assert not new_nodes_after, f"anchors not found: {list(new_nodes_after)}"

# ---- prune unused resources -------------------------------------------------
exts = [b for b in final if kind(b) == "ext_resource"] + new_ext
subs = [b for b in final if kind(b) == "sub_resource"] + new_sub
others = [b for b in final if kind(b) not in ("ext_resource", "sub_resource")]

changed = True
while changed:
    text = "\n".join(others + subs)
    ext_refs = set(re.findall(r'ExtResource\("([^"]+)"\)', text))
    sub_refs = set(re.findall(r'SubResource\("([^"]+)"\)', text))
    new_exts = [b for b in exts if attr(b, "id") in ext_refs]
    new_subs = [b for b in subs if attr(b, "id") in sub_refs]
    changed = len(new_exts) != len(exts) or len(new_subs) != len(subs)
    exts, subs = new_exts, new_subs

header = re.sub(r'uid="[^"]*"', f'uid="{cfg["uid"]}"', header)
header = re.sub(r" load_steps=\d+", "", header)
dst.write_text("\n\n".join([header, *exts, *subs, *others]) + "\n", encoding="utf-8", newline="\n")
print(f"wrote {dst}: {len(exts)} ext, {len(subs)} sub, {sum(kind(b) == 'node' for b in others)} nodes, "
      f"{sum(kind(b) == 'connection' for b in others)} connections")
