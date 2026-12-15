extends "res://scripts/game_3d_stage.gd"

const COLORS := [
    Color("#f20d16"), Color("#1018ef"),
    Color("#079b12"), Color("#fff000")
]
const TRACK := [
    Vector2i(6,1),Vector2i(6,2),Vector2i(6,3),Vector2i(6,4),Vector2i(6,5),
    Vector2i(5,6),Vector2i(4,6),Vector2i(3,6),Vector2i(2,6),Vector2i(1,6),Vector2i(0,6),
    Vector2i(0,7),Vector2i(0,8),Vector2i(1,8),Vector2i(2,8),Vector2i(3,8),Vector2i(4,8),Vector2i(5,8),
    Vector2i(6,9),Vector2i(6,10),Vector2i(6,11),Vector2i(6,12),Vector2i(6,13),Vector2i(6,14),
    Vector2i(7,14),Vector2i(8,14),Vector2i(8,13),Vector2i(8,12),Vector2i(8,11),Vector2i(8,10),Vector2i(8,9),
    Vector2i(9,8),Vector2i(10,8),Vector2i(11,8),Vector2i(12,8),Vector2i(13,8),Vector2i(14,8),
    Vector2i(14,7),Vector2i(14,6),Vector2i(13,6),Vector2i(12,6),Vector2i(11,6),Vector2i(10,6),Vector2i(9,6),
    Vector2i(8,5),Vector2i(8,4),Vector2i(8,3),Vector2i(8,2),Vector2i(8,1),Vector2i(8,0),
    Vector2i(7,0),Vector2i(6,0)
]
const STARTS := [10,49,36,23]
const SAFE_CELLS := [0,8,10,13,21,23,26,34,36,39,47,49]
const TRACK_STEPS := 49
const FINISH_STEP := 55
const LANES := [
    [Vector2i(1,7),Vector2i(2,7),Vector2i(3,7),Vector2i(4,7),Vector2i(5,7),Vector2i(6,7)],
    [Vector2i(7,1),Vector2i(7,2),Vector2i(7,3),Vector2i(7,4),Vector2i(7,5),Vector2i(7,6)],
    [Vector2i(13,7),Vector2i(12,7),Vector2i(11,7),Vector2i(10,7),Vector2i(9,7),Vector2i(8,7)],
    [Vector2i(7,13),Vector2i(7,12),Vector2i(7,11),Vector2i(7,10),Vector2i(7,9),Vector2i(7,8)]
]
const HOME_SLOTS := [
    [Vector2(1.7,1.7),Vector2(3.1,1.7),Vector2(1.7,3.1),Vector2(3.1,3.1)],
    [Vector2(11.9,1.7),Vector2(13.3,1.7),Vector2(11.9,3.1),Vector2(13.3,3.1)],
    [Vector2(11.9,11.9),Vector2(13.3,11.9),Vector2(11.9,13.3),Vector2(13.3,13.3)],
    [Vector2(1.7,11.9),Vector2(3.1,11.9),Vector2(1.7,13.3),Vector2(3.1,13.3)]
]

var pawn_nodes: Array = []
var dice_visual: Node3D
var dice_pips: Array = []

func _ready() -> void:
    super._ready()
    _make_board()
    _make_pawns()
    _make_dice()

func _material(color: Color, metallic: float = 0.0, roughness: float = 0.38) -> StandardMaterial3D:
    var m := StandardMaterial3D.new()
    m.albedo_color = color
    m.metallic = metallic
    m.roughness = roughness
    return m

func _box(parent: Node3D, size: Vector3, pos: Vector3, color: Color, bevel: float = 0.0) -> MeshInstance3D:
    var mesh := BoxMesh.new()
    mesh.size = size
    var node := MeshInstance3D.new()
    node.mesh = mesh
    node.position = pos
    node.material_override = _material(color)
    node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
    parent.add_child(node)
    return node

func _cylinder(parent: Node3D, radius: float, height: float, pos: Vector3, color: Color, radial: int = 32) -> MeshInstance3D:
    var mesh := CylinderMesh.new()
    mesh.top_radius = radius
    mesh.bottom_radius = radius
    mesh.height = height
    mesh.radial_segments = radial
    var node := MeshInstance3D.new()
    node.mesh = mesh
    node.position = pos
    node.material_override = _material(color, 0.12, 0.28)
    node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
    parent.add_child(node)
    return node

func _make_board() -> void:
    _box(self, Vector3(15.5,0.42,15.5), Vector3(0,-0.30,0), Color("#8e6847"))
    _box(self, Vector3(15.15,0.12,15.15), Vector3(0,-0.035,0), Color("#bda98d"))

    # Raised colored home quarters with inset ivory pads.
    var yards := [Vector3(-5,0,-5),Vector3(5,0,-5),Vector3(5,0,5),Vector3(-5,0,5)]
    for p in range(4):
        _box(self, Vector3(4.95,0.18,4.95), yards[p] + Vector3(0,0.02,0), COLORS[p].darkened(0.10))
        _box(self, Vector3(3.45,0.10,3.45), yards[p] + Vector3(0,0.17,0), Color("#d8c6a7"))
        for slot in HOME_SLOTS[p]:
            var v := _grid(slot)
            _cylinder(self, 0.49, 0.16, Vector3(v.x,0.30,v.z), COLORS[p].darkened(0.04))

    # Individual raised path tiles and colored home lanes.
    for i in range(TRACK.size()):
        var c: Vector2i = TRACK[i]
        var col := Color("#d6d0c3")
        for p in range(4):
            if i == STARTS[p]:
                col = COLORS[p]
        var v := _grid(Vector2(c))
        _cylinder(self, 0.43, 0.18, Vector3(v.x,0.18,v.z), col)
        _cylinder(self, 0.31, 0.025, Vector3(v.x,0.285,v.z), col.lightened(0.18))
        if i in SAFE_CELLS:
            _cylinder(self, 0.105, 0.035, Vector3(v.x,0.315,v.z), Color("#e8b94f"), 20)
    for p in range(4):
        for c in LANES[p]:
            var v := _grid(Vector2(c))
            _box(self, Vector3(0.88,0.16,0.88), Vector3(v.x,0.16,v.z), COLORS[p].lightened(0.10))
    # Four-piece colored center medallion.
    _box(self, Vector3(2.75,0.20,2.75), Vector3(0,0.16,0), Color("#fff0d8"))
    _box(self, Vector3(1.32,0.08,1.32), Vector3(-0.68,0.31,-0.68), COLORS[0])
    _box(self, Vector3(1.32,0.08,1.32), Vector3(0.68,0.31,-0.68), COLORS[1])
    _box(self, Vector3(1.32,0.08,1.32), Vector3(0.68,0.31,0.68), COLORS[2])
    _box(self, Vector3(1.32,0.08,1.32), Vector3(-0.68,0.31,0.68), COLORS[3])


func _make_dice() -> void:
    dice_visual = Node3D.new()
    dice_visual.name = "ThreeDimensionalDice"
    dice_visual.position = Vector3(0, 0.95, 8.55)
    dice_visual.scale = Vector3.ONE * 1.35
    add_child(dice_visual)

    var cube := MeshInstance3D.new()
    var cube_mesh := BoxMesh.new()
    cube_mesh.size = Vector3(0.92, 0.92, 0.92)
    cube.mesh = cube_mesh
    cube.material_override = _material(Color("#fff8e9"), 0.08, 0.2)
    cube.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
    dice_visual.add_child(cube)

    var spots := [
        Vector2(0, 0),
        Vector2(-0.22, -0.22), Vector2(0.22, 0.22),
        Vector2(-0.22, -0.22), Vector2(0, 0), Vector2(0.22, 0.22),
        Vector2(-0.22, -0.22), Vector2(0.22, -0.22), Vector2(-0.22, 0.22), Vector2(0.22, 0.22),
        Vector2(-0.22, -0.22), Vector2(0.22, -0.22), Vector2(0, 0), Vector2(-0.22, 0.22), Vector2(0.22, 0.22),
        Vector2(-0.22, -0.25), Vector2(-0.22, 0), Vector2(-0.22, 0.25), Vector2(0.22, -0.25), Vector2(0.22, 0), Vector2(0.22, 0.25)
    ]
    var starts := [0, 1, 3, 6, 10, 15]
    var counts := [1, 2, 3, 4, 5, 6]
    for i in range(21):
        var pip := MeshInstance3D.new()
        var sphere := SphereMesh.new()
        sphere.radius = 0.075
        sphere.height = 0.12
        pip.mesh = sphere
        pip.position = Vector3(spots[i].x, 0.475, spots[i].y)
        pip.material_override = _material(Color("#243b59"), 0.0, 0.3)
        dice_visual.add_child(pip)
        dice_pips.append(pip)
    set_dice_value(1)

func set_dice_value(value: int) -> void:
    if dice_visual == null:
        return
    var counts := [1, 2, 3, 4, 5, 6]
    var starts := [0, 1, 3, 6, 10, 15]
    var safe_value := clampi(value, 1, 6)
    var visible_count: int = counts[safe_value - 1]
    var start_index: int = starts[safe_value - 1]
    for i in range(dice_pips.size()):
        dice_pips[i].visible = i >= start_index and i < start_index + visible_count
    dice_visual.rotation = Vector3.ZERO

func animate_dice_roll() -> void:
    if dice_visual == null:
        return
    var tween := create_tween()
    tween.set_trans(Tween.TRANS_CUBIC)
    tween.set_ease(Tween.EASE_OUT)
    tween.tween_property(dice_visual, "rotation", Vector3(TAU * 2.0 + 0.4, TAU * 3.0, TAU * 2.0 + 0.7), 0.58)
    tween.tween_callback(func(): dice_visual.rotation = Vector3.ZERO)

func _make_pawns() -> void:
    for p in range(4):
        var row: Array = []
        for n in range(4):
            var pawn := Node3D.new()
            add_child(pawn)
            _cylinder(pawn,0.31,0.13,Vector3(0,0.10,0),COLORS[p].darkened(0.36))
            _cylinder(pawn,0.24,0.48,Vector3(0,0.38,0),COLORS[p])
            var crown := MeshInstance3D.new()
            var sphere := SphereMesh.new()
            sphere.radius = 0.25
            sphere.height = 0.5
            crown.mesh = sphere
            crown.position = Vector3(0,0.68,0)
            crown.material_override = _material(COLORS[p].lightened(0.22),0.18,0.22)
            crown.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
            pawn.add_child(crown)
            row.append(pawn)
        pawn_nodes.append(row)

func _grid(c: Vector2) -> Vector3:
    return Vector3(c.x - 7.0, 0.0, c.y - 7.0)

func sync_pawns(steps: Array, active_player: int, dice: int, active_players: Array = [0,1,2,3]) -> void:
    for p in range(4):
        for n in range(4):
            var step: int = steps[p][n]
            var grid_pos: Vector2
            if step == -1:
                grid_pos = HOME_SLOTS[p][n]
            elif step < TRACK_STEPS:
                var route: Array = []
                var index: int = STARTS[p]
                while route.size() < 52:
                    if index == STARTS[p] or not (index in STARTS):
                        route.append(index)
                    index = (index - 1 + 52) % 52
                    if index == STARTS[p]:
                        break
                grid_pos = Vector2(TRACK[int(route[step])])
            elif step < FINISH_STEP:
                grid_pos = Vector2(LANES[p][step - TRACK_STEPS])
            else:
                grid_pos = Vector2(7.5,7.5)
            var world_pos := _grid(grid_pos)
            var pawn: Node3D = pawn_nodes[p][n]
            var target_position := Vector3(world_pos.x, 0.23, world_pos.z)
            if not pawn.has_meta("target_position") or pawn.get_meta("target_position") != target_position:
                pawn.set_meta("target_position", target_position)
                var move_tween := create_tween()
                move_tween.set_trans(Tween.TRANS_BACK)
                move_tween.set_ease(Tween.EASE_OUT)
                move_tween.tween_property(pawn, "position", target_position, 0.18)
            pawn.visible = active_players.has(p)
            var scale_value := 1.0
            if p == active_player and dice > 0:
                scale_value = 1.10
            pawn.scale = Vector3.ONE * scale_value

func get_pawn_screen_position(player: int, pawn_index: int) -> Vector2:
    if game_camera == null or pawn_nodes.is_empty():
        return Vector2.ZERO
    var pawn: Node3D = pawn_nodes[player][pawn_index]
    return game_camera.unproject_position(pawn.global_position + Vector3(0, 0.68, 0))
