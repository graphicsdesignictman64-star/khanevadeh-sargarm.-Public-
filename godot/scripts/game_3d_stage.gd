extends Node3D
## Shared 3D foundation for every game added to Family Fun.
## Game scenes inherit this script and add their own board, pieces and props.

@export var camera_size: float = 19.2
@export var camera_position: Vector3 = Vector3(0, 30, 6)
@export var ambient_color: Color = Color("#a4a9b0")
@export var background_color: Color = Color("#101b30")

var game_camera: Camera3D

func _ready() -> void:
    var world := WorldEnvironment.new()
    var env := Environment.new()
    env.background_mode = Environment.BG_COLOR
    env.background_color = background_color
    env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    env.ambient_light_color = ambient_color
    env.ambient_light_energy = 0.38
    world.environment = env
    add_child(world)

    game_camera = Camera3D.new()
    game_camera.name = "GameCamera3D"
    game_camera.projection = Camera3D.PROJECTION_ORTHOGONAL
    game_camera.size = camera_size
    game_camera.position = camera_position
    add_child(game_camera)
    game_camera.look_at_from_position(game_camera.position, Vector3.ZERO, Vector3(0, 0, -1))
    game_camera.current = true

    var key_light := DirectionalLight3D.new()
    key_light.name = "GameKeyLight"
    key_light.rotation_degrees = Vector3(-48, -28, 0)
    key_light.light_energy = 0.62
    key_light.shadow_enabled = true
    key_light.shadow_bias = 0.08
    add_child(key_light)
