extends Node2D

const BG := Color("#101b30")
const PANEL := Color("#1b2b46")
const CREAM := Color("#fff4df")
const GOLD := Color("#ffc96b")
const COLORS := [Color("#f20d16"), Color("#1018ef"), Color("#079b12"), Color("#fff000")]
const PLAYER_NAMES := ["قرمز", "آبی", "سبز", "زرد"]
const SAFE_CELLS := [0, 8, 10, 13, 21, 23, 26, 34, 36, 39, 47, 49]
const TRACK := [
    Vector2i(6, 1), Vector2i(6, 2), Vector2i(6, 3), Vector2i(6, 4), Vector2i(6, 5),
    Vector2i(5, 6), Vector2i(4, 6), Vector2i(3, 6), Vector2i(2, 6), Vector2i(1, 6), Vector2i(0, 6),
    Vector2i(0, 7), Vector2i(0, 8), Vector2i(1, 8), Vector2i(2, 8), Vector2i(3, 8), Vector2i(4, 8), Vector2i(5, 8),
    Vector2i(6, 9), Vector2i(6, 10), Vector2i(6, 11), Vector2i(6, 12), Vector2i(6, 13), Vector2i(6, 14),
    Vector2i(7, 14), Vector2i(8, 14), Vector2i(8, 13), Vector2i(8, 12), Vector2i(8, 11), Vector2i(8, 10), Vector2i(8, 9),
    Vector2i(9, 8), Vector2i(10, 8), Vector2i(11, 8), Vector2i(12, 8), Vector2i(13, 8), Vector2i(14, 8),
    Vector2i(14, 7), Vector2i(14, 6), Vector2i(13, 6), Vector2i(12, 6), Vector2i(11, 6), Vector2i(10, 6), Vector2i(9, 6),
    Vector2i(8, 5), Vector2i(8, 4), Vector2i(8, 3), Vector2i(8, 2), Vector2i(8, 1), Vector2i(8, 0),
    Vector2i(7, 0), Vector2i(6, 0)
]
const STARTS := [10, 49, 36, 23]
const HOME_LANES := [
    [Vector2i(1, 7), Vector2i(2, 7), Vector2i(3, 7), Vector2i(4, 7), Vector2i(5, 7), Vector2i(6, 7)],
    [Vector2i(7, 1), Vector2i(7, 2), Vector2i(7, 3), Vector2i(7, 4), Vector2i(7, 5), Vector2i(7, 6)],
    [Vector2i(13, 7), Vector2i(12, 7), Vector2i(11, 7), Vector2i(10, 7), Vector2i(9, 7), Vector2i(8, 7)],
    [Vector2i(7, 13), Vector2i(7, 12), Vector2i(7, 11), Vector2i(7, 10), Vector2i(7, 9), Vector2i(7, 8)]
]

var screen := "home"
var current_player := 0
var dice_value := 0
var pawn_steps: Array = []
var notice := "یک بازی را انتخاب کن"
var rolling := false
var moving := false
var board_rect := Rect2()
var cell_size := 0.0
var die_rect := Rect2()
var sfx_player: AudioStreamPlayer
var board_viewport: SubViewport
var board_3d: Node3D

func _ready() -> void:
    randomize()
    board_viewport = SubViewport.new()
    board_viewport.size = Vector2i(720, 720)
    board_viewport.transparent_bg = false
    board_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
    add_child(board_viewport)
    board_3d = preload("res://scenes/board_3d.tscn").instantiate()
    board_viewport.add_child(board_3d)
    sfx_player = AudioStreamPlayer.new()
    var generator := AudioStreamGenerator.new()
    generator.mix_rate = 22050.0
    generator.buffer_length = 0.25
    sfx_player.stream = generator
    sfx_player.volume_db = -7.0
    add_child(sfx_player)
    sfx_player.play()
    _new_game()
    board_3d.call("sync_pawns", pawn_steps, current_player, dice_value)
    queue_redraw()

func _play_sfx(frequency: float, duration: float = 0.11) -> void:
    if sfx_player == null:
        return
    var playback := sfx_player.get_stream_playback() as AudioStreamGeneratorPlayback
    if playback == null:
        return
    var sample_rate := 22050.0
    var frame_count := int(sample_rate * duration)
    var samples := PackedVector2Array()
    samples.resize(frame_count)
    for i in range(frame_count):
        var envelope := 1.0 - float(i) / float(frame_count)
        var sample := sin(TAU * frequency * float(i) / sample_rate) * 0.17 * envelope
        samples[i] = Vector2(sample, sample)
    playback.push_buffer(samples)

func _new_game() -> void:
    pawn_steps.clear()
    for player in range(4):
        pawn_steps.append([-1, -1, -1, -1])
    current_player = 0
    dice_value = 0
    notice = "تاس را لمس کن"

func _draw() -> void:
    var size := get_viewport_rect().size
    draw_rect(Rect2(Vector2.ZERO, size), BG)
    draw_circle(Vector2(size.x * 0.88, size.y * 0.10), size.x * 0.48, Color("#172c49"))
    draw_circle(Vector2(size.x * 0.04, size.y * 0.82), size.x * 0.38, Color("#142640"))
    if screen == "home":
        _draw_home(size)
    else:
        _draw_ludo(size)

func _home_ludo_rect(size: Vector2) -> Rect2:
    return Rect2(24, 190, size.x - 48, 410)

func _home_game_rect(size: Vector2, index: int) -> Rect2:
    var gap := 12.0
    var w := (size.x - 48.0 - gap * 2.0) / 3.0
    return Rect2(24 + index * (w + gap), 690, w, 174)

func _draw_home(size: Vector2) -> void:
    _panel(Rect2(24, 34, size.x - 48, 112), Color("#1b2d49"), 28)
    draw_circle(Vector2(82, 90), 34, Color("#315477"))
    draw_circle(Vector2(82, 90), 25, Color("#ffc96b"))
    _text("✦", Rect2(53, 61, 58, 58), 36, Color("#17263d"), HORIZONTAL_ALIGNMENT_CENTER)
    _text("خانواده سرگرم", Rect2(135, 47, size.x - 170, 52), 39, CREAM)
    _text("دورهمی‌های کوچک، خاطره‌های بزرگ", Rect2(137, 99, size.x - 180, 30), 18, Color("#b7c8df"))

    var hero := _home_ludo_rect(size)
    _panel(hero, Color("#203d5d"), 30)
    draw_circle(Vector2(hero.position.x + 120, hero.position.y + 110), 115, Color("#315b79", 0.30))
    _text("پیشنهاد ویژه", Rect2(52, 214, 230, 32), 18, GOLD)
    _text("منچ سه‌بعدی", Rect2(48, 252, 270, 58), 36, CREAM)
    _text("با مهره‌های سه‌بعدی، تاس و", Rect2(48, 318, 270, 30), 18, Color("#d5e1ef"))
    _text("چهار رنگ برای بازی دورهمی", Rect2(48, 348, 270, 30), 18, Color("#d5e1ef"))
    _panel(Rect2(52, 415, 230, 62), Color("#f0b957"), 20)
    _text("شروع بازی  ←", Rect2(62, 424, 210, 42), 23, Color("#26364c"), HORIZONTAL_ALIGNMENT_CENTER)
    _text("۴ بازیکن محلی", Rect2(58, 500, 220, 30), 17, Color("#b8d5e8"))
    board_3d.call("sync_pawns", pawn_steps, current_player, dice_value)
    var preview := Rect2(size.x - 350, hero.position.y + 46, 300, 300)
    draw_texture_rect(board_viewport.get_texture(), preview, false)
    _panel(Rect2(52, 548, size.x - 104, 34), Color("#172d47"), 14)
    _text("صفحه و مهره‌های منچ به‌صورت سه‌بعدی", Rect2(62, 550, size.x - 124, 29), 16, Color("#c4d7e9"), HORIZONTAL_ALIGNMENT_CENTER)

    _text("بازی‌های دیگر", Rect2(32, 630, size.x - 64, 42), 27, CREAM)
    var labels := ["دوز", "شطرنج", "اسم‌فامیل"]
    var symbols := ["×  ○", "♞", "✎"]
    var colors := [Color("#56c6c1"), Color("#d9a8ff"), Color("#ffb76d")]
    for i in range(3):
        var rect := _home_game_rect(size, i)
        _panel(rect, Color("#1b2b46"), 22)
        draw_circle(Vector2(rect.get_center().x, rect.position.y + 53), 34, Color(colors[i], 0.16))
        _text(symbols[i], Rect2(rect.position.x + 6, rect.position.y + 24, rect.size.x - 12, 54), 34, colors[i], HORIZONTAL_ALIGNMENT_CENTER)
        _text(labels[i], Rect2(rect.position.x + 6, rect.position.y + 91, rect.size.x - 12, 38), 24, CREAM, HORIZONTAL_ALIGNMENT_CENTER)
        _text("به‌زودی", Rect2(rect.position.x + 6, rect.position.y + 132, rect.size.x - 12, 25), 15, Color("#9eb2ca"), HORIZONTAL_ALIGNMENT_CENTER)

    _panel(Rect2(24, 910, size.x - 48, 58), Color("#24495b"), 18)
    _text("بازی کن • بخند • کنار هم باش", Rect2(38, 921, size.x - 76, 34), 19, Color("#75dfd0"), HORIZONTAL_ALIGNMENT_CENTER)

func _draw_ludo(size: Vector2) -> void:
    _text("‹ بازگشت", Rect2(18, 22, 115, 38), 18, GOLD)
    _text("منچ", Rect2(120, 22, size.x - 240, 42), 30, CREAM, HORIZONTAL_ALIGNMENT_CENTER)
    _panel(Rect2(24, 68, size.x - 48, 42), Color("#1b2b46"), 18)
    draw_circle(Vector2(48, 89), 9, COLORS[current_player])
    _text("نوبت " + PLAYER_NAMES[current_player], Rect2(64, 72, size.x - 88, 34), 21, CREAM, HORIZONTAL_ALIGNMENT_CENTER)

    var board_size := minf(size.x - 32.0, size.y * 0.56)
    board_rect = Rect2((size.x - board_size) * 0.5, 125, board_size, board_size)
    cell_size = board_size / 15.0
    draw_texture_rect(board_viewport.get_texture(), board_rect, false)
    board_3d.call("sync_pawns", pawn_steps, current_player, dice_value)
    var die_y := board_rect.end.y + 24
    die_rect = Rect2(size.x * 0.5 - 48, die_y, 96, 96)
    _panel(die_rect.grow(4), Color("#365578"), 25)
    _panel(die_rect, Color("#243b5b"), 22)
    _draw_die(die_rect.get_center(), 0.82, dice_value)
    var dice_hint := "برای انداختن تاس لمس کن" if dice_value == 0 else "مهره نورانی را انتخاب کن"
    _text(dice_hint, Rect2(12, die_y + 102, size.x - 24, 32), 20, GOLD, HORIZONTAL_ALIGNMENT_CENTER)
    _text(notice, Rect2(14, size.y - 50, size.x - 28, 36), 18, Color("#c1cee0"), HORIZONTAL_ALIGNMENT_CENTER)

func _draw_home_yard(player: int, grid: Rect2) -> void:
    var slots := _home_slot_positions(player)
    for slot in slots:
        draw_circle(slot + Vector2(0, 2), cell_size * 0.36, Color("#17130e"))
        draw_circle(slot, cell_size * 0.32, COLORS[player])

func _home_slot_positions(player: int) -> Array:
    var centers := [
        [Vector2(1.7, 1.7), Vector2(3.1, 1.7), Vector2(1.7, 3.1), Vector2(3.1, 3.1)],
        [Vector2(11.9, 1.7), Vector2(13.3, 1.7), Vector2(11.9, 3.1), Vector2(13.3, 3.1)],
        [Vector2(11.9, 11.9), Vector2(13.3, 11.9), Vector2(11.9, 13.3), Vector2(13.3, 13.3)],
        [Vector2(1.7, 11.9), Vector2(3.1, 11.9), Vector2(1.7, 13.3), Vector2(3.1, 13.3)]
    ]
    var result: Array = []
    for p in centers[player]:
        result.append(board_rect.position + p * cell_size)
    return result

func _draw_center() -> void:
    var c := board_rect.position + Vector2(7.5, 7.5) * cell_size
    var half := cell_size * 1.5
    draw_colored_polygon(PackedVector2Array([c, c + Vector2(-half, -half), c + Vector2(half, -half)]), COLORS[0])
    draw_colored_polygon(PackedVector2Array([c, c + Vector2(half, -half), c + Vector2(half, half)]), COLORS[1])
    draw_colored_polygon(PackedVector2Array([c, c + Vector2(half, half), c + Vector2(-half, half)]), COLORS[3])
    draw_colored_polygon(PackedVector2Array([c, c + Vector2(-half, half), c + Vector2(-half, -half)]), COLORS[2])

func _draw_pawns() -> void:
    for player in range(4):
        var home_slots := _home_slot_positions(player)
        for pawn in range(4):
            var step: int = pawn_steps[player][pawn]
            var center: Vector2
            if step == -1:
                center = home_slots[pawn]
            elif step < 52:
                var route_index: int = (int(STARTS[player]) - step + 52) % 52
                center = _grid_center(TRACK[route_index])
            elif step < 58:
                center = _grid_center(HOME_LANES[player][step - 52])
            else:
                center = board_rect.position + Vector2(7.5, 7.5) * cell_size
            var radius := cell_size * 0.34
            if player == current_player and dice_value > 0 and _is_movable(player, pawn):
                draw_circle(center, radius * 1.42, Color(GOLD, 0.58))
            _draw_3d_pawn(center, radius, COLORS[player])

func _draw_3d_pawn(center: Vector2, radius: float, color: Color) -> void:
    # Layered ellipses and a tapered body create a raised, glossy game-piece look.
    draw_ellipse(center + Vector2(0, radius * 0.78), Vector2(radius * 1.02, radius * 0.38), Color("#17130e", 0.48))
    draw_ellipse(center + Vector2(0, radius * 0.42), Vector2(radius * 0.94, radius * 0.43), color.darkened(0.48))
    var body := PackedVector2Array([
        center + Vector2(-radius * 0.78, radius * 0.28),
        center + Vector2(-radius * 0.62, -radius * 0.48),
        center + Vector2(radius * 0.62, -radius * 0.48),
        center + Vector2(radius * 0.78, radius * 0.28)
    ])
    draw_colored_polygon(body, color.darkened(0.22))
    draw_ellipse(center + Vector2(0, -radius * 0.46), Vector2(radius * 0.63, radius * 0.40), color.lightened(0.16))
    draw_arc(center + Vector2(0, -radius * 0.46), radius * 0.63, PI, TAU, 28, color.lightened(0.48), 2.0)
    draw_line(center + Vector2(-radius * 0.48, -radius * 0.24), center + Vector2(-radius * 0.56, radius * 0.20), Color(1, 1, 1, 0.45), maxf(1.0, radius * 0.10), true)

func draw_ellipse(center: Vector2, radii: Vector2, color: Color) -> void:
    var points := PackedVector2Array()
    for i in range(32):
        var angle := TAU * float(i) / 32.0
        points.append(center + Vector2(cos(angle) * radii.x, sin(angle) * radii.y))
    draw_colored_polygon(points, color)

func _draw_die(center: Vector2, scale: float, value: int) -> void:
    var side := 88.0 * scale
    var rect := Rect2(center - Vector2.ONE * side * 0.5, Vector2.ONE * side)
    _panel(rect, CREAM, 17)
    if value <= 0:
        value = 1
    var patterns := {
        1: [Vector2(0, 0)],
        2: [Vector2(-0.23, -0.23), Vector2(0.23, 0.23)],
        3: [Vector2(-0.23, -0.23), Vector2(0, 0), Vector2(0.23, 0.23)],
        4: [Vector2(-0.23, -0.23), Vector2(0.23, -0.23), Vector2(-0.23, 0.23), Vector2(0.23, 0.23)],
        5: [Vector2(-0.23, -0.23), Vector2(0.23, -0.23), Vector2(0, 0), Vector2(-0.23, 0.23), Vector2(0.23, 0.23)],
        6: [Vector2(-0.23, -0.25), Vector2(-0.23, 0), Vector2(-0.23, 0.25), Vector2(0.23, -0.25), Vector2(0.23, 0), Vector2(0.23, 0.25)]
    }
    for spot in patterns[value]:
        draw_circle(center + spot * side, 5.8 * scale, Color("#263b59"))

func _cell(coord: Vector2i, color: Color) -> void:
    var center := _grid_center(coord)
    var radius := cell_size * 0.36
    draw_circle(center, radius + 1.4, Color("#17130e"))
    draw_circle(center, radius, color)

func _cell_rect(coord: Vector2i) -> Rect2:
    return Rect2(board_rect.position + Vector2(coord) * cell_size, Vector2.ONE * cell_size)

func _grid_center(coord: Vector2i) -> Vector2:
    return board_rect.position + (Vector2(coord) + Vector2(0.5, 0.5)) * cell_size

func _is_movable(player: int, pawn: int) -> bool:
    var step: int = pawn_steps[player][pawn]
    if step == 58:
        return false
    if step == -1:
        return dice_value == 6
    return step + dice_value <= 58

func _text(value: String, rect: Rect2, size: int, color: Color, align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT, valign: VerticalAlignment = VERTICAL_ALIGNMENT_CENTER) -> void:
    var font := ThemeDB.fallback_font
    var y := rect.position.y + (rect.size.y - size) * 0.5 + size
    var baseline := Vector2(rect.position.x, y)
    draw_string_outline(font, baseline, value, align, rect.size.x, size, 2, Color("#07111f"))
    draw_string(font, baseline, value, align, rect.size.x, size, color)

func _panel(rect: Rect2, color: Color, radius: float) -> void:
    var style := StyleBoxFlat.new()
    style.bg_color = color
    style.set_corner_radius_all(int(radius))
    style.shadow_color = Color(0, 0, 0, 0.22)
    style.shadow_size = 7
    style.shadow_offset = Vector2(0, 4)
    style.border_width_left = 1
    style.border_width_top = 1
    style.border_color = Color(1, 1, 1, 0.08)
    draw_style_box(style, rect)

func _input(event: InputEvent) -> void:
    var point := Vector2.ZERO
    var pressed := false
    if event is InputEventScreenTouch and event.pressed:
        point = event.position
        pressed = true
    elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
        point = event.position
        pressed = true
    if not pressed or moving or rolling:
        return

    var size := get_viewport_rect().size
    if screen == "home":
        if _home_ludo_rect(size).has_point(point):
            screen = "ludo"
            _new_game()
            board_3d.call("sync_pawns", pawn_steps, current_player, dice_value)
            queue_redraw()
            return
        for i in range(3):
            if _home_game_rect(size, i).has_point(point):
                notice = "این بازی در مرحله بعد اضافه می‌شود"
                queue_redraw()
                return
    else:
        if point.y < 65 and point.x < 130:
            screen = "home"
            queue_redraw()
            return
        if die_rect.has_point(point):
            if dice_value == 0:
                _roll_dice()
            return
        if dice_value > 0 and board_rect.has_point(point):
            var pawn := _pawn_touched(point)
            if pawn >= 0:
                _move_pawn(current_player, pawn)
            else:
                notice = "یکی از مهره‌های روشن را لمس کن"
                queue_redraw()

func _pawn_touched(point: Vector2) -> int:
    var best := -1
    var best_distance := cell_size * 0.88
    for pawn in range(4):
        if not _is_movable(current_player, pawn):
            continue
        var step: int = pawn_steps[current_player][pawn]
        var center: Vector2
        if step == -1:
            center = _home_slot_positions(current_player)[pawn]
        elif step < 52:
            center = _grid_center(TRACK[(STARTS[current_player] - step + 52) % 52])
        elif step < 58:
            center = _grid_center(HOME_LANES[current_player][step - 52])
        else:
            continue
        var distance := center.distance_to(point)
        if distance < best_distance:
            best_distance = distance
            best = pawn
    return best

func _roll_dice() -> void:
    rolling = true
    for i in range(9):
        dice_value = randi_range(1, 6)
        queue_redraw()
        await get_tree().create_timer(0.055).timeout
    dice_value = randi_range(1, 6)
    _play_sfx(470.0 + float(dice_value) * 65.0, 0.16)
    rolling = false
    notice = "عدد " + str(dice_value) + " آمد؛ مهره روشن را لمس کن"
    var can_move := false
    for pawn in range(4):
        if _is_movable(current_player, pawn):
            can_move = true
    if not can_move:
        notice = "حرکتی نداری؛ نوبت بعدی"
        queue_redraw()
        await get_tree().create_timer(0.7).timeout
        _finish_turn(false, dice_value)
    else:
        queue_redraw()

func _move_pawn(player: int, pawn: int) -> void:
    if not _is_movable(player, pawn):
        return
    moving = true
    var rolled_value := dice_value
    var old_step: int = pawn_steps[player][pawn]
    if old_step == -1:
        pawn_steps[player][pawn] = 0
    else:
        for i in range(dice_value):
            pawn_steps[player][pawn] += 1
            _play_sfx(300.0 + float((pawn_steps[player][pawn] % 4) * 35), 0.045)
            queue_redraw()
            await get_tree().create_timer(0.12).timeout
    if old_step == -1:
        queue_redraw()
        await get_tree().create_timer(0.12).timeout
    _capture_if_needed(player, pawn)
    var won := true
    for step in pawn_steps[player]:
        if step < 58:
            won = false
    dice_value = 0
    moving = false
    if won:
        notice = "بازیکن " + PLAYER_NAMES[player] + " برنده شد!"
        queue_redraw()
        return
    _finish_turn(true, rolled_value)

func _capture_if_needed(player: int, pawn: int) -> void:
    var step: int = pawn_steps[player][pawn]
    if step < 0 or step >= 52:
        return
    # The landing square is calculated with the same direction used to draw
    # and move every pawn. Start squares are protected safe squares.
    var landing: int = (int(STARTS[player]) - step + 52) % 52
    if landing in SAFE_CELLS:
        return
    var captured := 0
    for other in range(4):
        if other == player:
            continue
        for other_pawn in range(4):
            var other_step: int = pawn_steps[other][other_pawn]
            if other_step >= 0 and other_step < 52:
                var other_landing: int = (int(STARTS[other]) - other_step + 52) % 52
                if other_landing == landing:
                    pawn_steps[other][other_pawn] = -1
                    captured += 1
    if captured > 0:
        _play_sfx(165.0, 0.22)
        notice = "مهره حریف به خانه خودش برگشت!"

func _finish_turn(moved: bool, rolled_value: int) -> void:
    # A six grants another roll, even when it brings a pawn out of its yard.
    if rolled_value == 6:
        notice = "شش آوردی؛ نوبت اضافه داری، دوباره تاس بنداز!"
    else:
        current_player = (current_player + 1) % 4
        notice = "نوبت " + PLAYER_NAMES[current_player] + "؛ تاس را لمس کن"
    dice_value = 0
    queue_redraw()
