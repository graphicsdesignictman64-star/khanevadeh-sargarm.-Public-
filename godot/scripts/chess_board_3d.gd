extends "res://scripts/game_3d_stage.gd"

const LIGHT_SQUARE := Color("#e8d6b7")
const DARK_SQUARE := Color("#52677b")
const IVORY := Color("#fff1d2")
const ONYX := Color("#202b3c")
const GOLD := Color("#d9ad58")
var piece_nodes: Array = []

func _ready() -> void:
    camera_size = 15.0
    camera_position = Vector3(19.0, 12.0, 2.5)
    super._ready()
    _build_board()
    _build_starting_pieces()

func _mat(color: Color, metallic: float = 0.0, rough: float = 0.32) -> StandardMaterial3D:
    var m := StandardMaterial3D.new()
    m.albedo_color = color
    m.metallic = metallic
    m.roughness = rough
    return m

func _mesh(parent: Node3D, mesh: Mesh, pos: Vector3, color: Color, metallic: float = 0.0) -> MeshInstance3D:
    var node := MeshInstance3D.new()
    node.mesh = mesh
    node.position = pos
    node.material_override = _mat(color, metallic)
    node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
    parent.add_child(node)
    return node

func _box(parent: Node3D, size: Vector3, pos: Vector3, color: Color) -> void:
    var m := BoxMesh.new()
    m.size = size
    _mesh(parent, m, pos, color)

func _cyl(parent: Node3D, top: float, bottom: float, height: float, y: float, color: Color, sides: int = 32) -> void:
    var m := CylinderMesh.new()
    m.top_radius = top
    m.bottom_radius = bottom
    m.height = height
    m.radial_segments = sides
    _mesh(parent, m, Vector3(0, y, 0), color, 0.12)

func _sphere(parent: Node3D, radius: float, pos: Vector3, color: Color) -> void:
    var m := SphereMesh.new()
    m.radius = radius
    m.height = radius * 2.0
    _mesh(parent, m, pos, color, 0.08)

func _build_board() -> void:
    _box(self, Vector3(14.1, 0.62, 14.1), Vector3(0, -0.42, 0), Color("#483a32"))
    _box(self, Vector3(13.8, 0.18, 13.8), Vector3(0, -0.04, 0), Color("#c59b67"))
    for rank in range(8):
        for file in range(8):
            var tile := BoxMesh.new()
            tile.size = Vector3(1.70, 0.16, 1.70)
            var color := LIGHT_SQUARE if (rank + file) % 2 == 0 else DARK_SQUARE
            _mesh(self, tile, Vector3(file - 3.5, 0.08, rank - 3.5), color)
    for side in [-1, 1]:
        _box(self, Vector3(14.0, 0.18, 0.16), Vector3(0, 0.10, side * 6.98), GOLD)
        _box(self, Vector3(0.16, 0.18, 14.0), Vector3(side * 6.98, 0.10, 0), GOLD)
    for x in [-6.65, 6.65]:
        for z in [-6.65, 6.65]:
            _cyl(self, 0.16, 0.16, 0.10, 0.20, Color("#f0cf83"), 20)

func _piece(parent: Node3D, kind: String, white: bool) -> void:
    var main := IVORY if white else ONYX
    var trim := Color("#d3b77f") if white else Color("#74859b")
    var dark := Color("#9b7b50") if white else Color("#101722")
    _cyl(parent, 0.40, 0.47, 0.18, 0.13, dark)
    _cyl(parent, 0.36, 0.39, 0.13, 0.27, trim, 40)
    _cyl(parent, 0.25, 0.33, 0.35, 0.49, main)
    _cyl(parent, 0.31, 0.31, 0.09, 0.70, trim)
    match kind:
        "P":
            _cyl(parent, 0.17, 0.22, 0.22, 0.84, main)
            _sphere(parent, 0.23, Vector3(0, 1.10, 0), main)
        "R":
            _cyl(parent, 0.27, 0.30, 0.28, 0.86, main)
            _box(parent, Vector3(0.58, 0.18, 0.58), Vector3(0, 1.08, 0), trim)
            for x in [-0.20, 0.20]:
                for z in [-0.20, 0.20]:
                    _box(parent, Vector3(0.16, 0.23, 0.16), Vector3(x, 1.26, z), main)
        "N":
            _cyl(parent, 0.22, 0.29, 0.25, 0.85, main)
            _sphere(parent, 0.28, Vector3(0, 1.12, -0.02), main)
            _mesh(parent, _cone(0.14, 0.35), Vector3(0, 1.18, -0.28), trim)
            _sphere(parent, 0.045, Vector3(0.16, 1.22, -0.20), dark)
        "B":
            _cyl(parent, 0.20, 0.27, 0.24, 0.85, main)
            _mesh(parent, _cone(0.28, 0.66), Vector3(0, 1.27, 0), main)
            _sphere(parent, 0.13, Vector3(0, 1.64, 0), trim)
            _box(parent, Vector3(0.08, 0.30, 0.34), Vector3(0, 1.29, 0), dark)
        "Q":
            _cyl(parent, 0.21, 0.28, 0.25, 0.86, main)
            _mesh(parent, _cone(0.32, 0.58), Vector3(0, 1.25, 0), main)
            _cyl(parent, 0.28, 0.28, 0.10, 1.57, trim)
            for i in range(8):
                var a := TAU * float(i) / 8.0
                _sphere(parent, 0.095, Vector3(cos(a) * 0.25, 1.72, sin(a) * 0.25), trim)
            _sphere(parent, 0.12, Vector3(0, 1.77, 0), GOLD)
        "K":
            _cyl(parent, 0.21, 0.29, 0.25, 0.86, main)
            _mesh(parent, _cone(0.30, 0.62), Vector3(0, 1.25, 0), main)
            _cyl(parent, 0.28, 0.28, 0.10, 1.59, trim)
            _box(parent, Vector3(0.13, 0.56, 0.13), Vector3(0, 1.91, 0), GOLD)
            _box(parent, Vector3(0.42, 0.13, 0.13), Vector3(0, 1.96, 0), GOLD)

func _cone(radius: float, height: float) -> Mesh:
    var m := CylinderMesh.new()
    m.top_radius = 0.015
    m.bottom_radius = radius
    m.height = height
    m.radial_segments = 32
    return m

func _build_starting_pieces() -> void:
    var back := ["R","N","B","Q","K","B","N","R"]
    for file in range(8):
        _add_piece(back[file], true, file, 7)
        _add_piece("P", true, file, 6)
        _add_piece("P", false, file, 1)
        _add_piece(back[file], false, file, 0)

func _add_piece(kind: String, white: bool, file: int, rank: int) -> void:
    var root := Node3D.new()
    root.position = Vector3(file - 3.5, 0.18, rank - 3.5)
    add_child(root)
    _piece(root, kind, white)
    piece_nodes.append(root)

func set_position_state(pieces: Array) -> void:
    for root in piece_nodes:
        root.queue_free()
    piece_nodes.clear()
    for rank in range(8):
        for file in range(8):
            var p: String = pieces[rank * 8 + file]
            if p != ".":
                _add_piece(p.to_upper(), p == p.to_upper(), file, rank)

func square_screen_position(file: int, rank: int) -> Vector2:
    if game_camera == null:
        return Vector2.ZERO
    return game_camera.unproject_position(Vector3(file - 3.5, 0.18, rank - 3.5))
