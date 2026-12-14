extends Node2D

const BG := Color("#101d35")
const PANEL := Color("#1b2d4b")
const CREAM := Color("#fff4df")
const GOLD := Color("#ffc96b")
const TEAL := Color("#4ed6c4")
const RED := Color("#ff6b72")
const BLUE := Color("#5b9cff")
const GREEN := Color("#70d69b")
const PURPLE := Color("#b69aff")

var screen := "home"
var selected_game := "ludo"
var dice_value := 0
var current_player := 0
var pawn_steps := [0, 0, 0, 0]
var notice := "برای شروع، یک بازی را انتخاب کن"

func _ready() -> void:
    queue_redraw()

func _draw() -> void:
    var size := get_viewport_rect().size
    draw_rect(Rect2(Vector2.ZERO, size), BG)
    _draw_background_glow(size)
    if screen == "home":
        _draw_home(size)
    else:
        _draw_ludo(size)

func _draw_background_glow(size: Vector2) -> void:
    draw_circle(Vector2(size.x * 0.88, size.y * 0.10), size.x * 0.48, Color("#172e4b"))
    draw_circle(Vector2(size.x * 0.05, size.y * 0.78), size.x * 0.42, Color("#152844"))

func _font() -> Font:
    return ThemeDB.fallback_font

func _txt(text: String, pos: Vector2, font_size: int, color: Color, width: float = -1.0, align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT) -> void:
    draw_string(_font(), pos, text, align, width, font_size, color)

func _rounded(rect: Rect2, color: Color, radius: float = 24.0) -> void:
    var style := StyleBoxFlat.new()
    style.bg_color = color
    style.set_corner_radius_all(int(radius))
    draw_style_box(style, rect)

func _draw_home(size: Vector2) -> void:
    _txt("خانواده سرگرم", Vector2(36, 82), 42, CREAM, size.x - 72, HORIZONTAL_ALIGNMENT_CENTER)
    _txt("دورهمی‌های شاد، با یک لمس!", Vector2(36, 126), 20, Color("#b8c9df"), size.x - 72, HORIZONTAL_ALIGNMENT_CENTER)

    var hero := Rect2(28, 166, size.x - 56, 205)
    _rounded(hero, Color("#253e61"), 30)
    draw_circle(Vector2(size.x * 0.5, 260), 66, Color("#345b80"))
    draw_circle(Vector2(size.x * 0.5, 260), 49, GOLD)
    _draw_die(Vector2(size.x * 0.5, 260), 1.0)
    _txt("بازی کن، بخند، کنار هم باش", Vector2(48, 347), 22, CREAM, size.x - 96, HORIZONTAL_ALIGNMENT_CENTER)

    _txt("بازی‌ها", Vector2(34, 431), 27, CREAM)
    var gap := 14.0
    var card_w := (size.x - 2.0 * 28.0 - gap) / 2.0
    var card_h := 178.0
    var labels := ["منچ", "دوز", "شطرنج", "اسم‌فامیل"]
    var colors := [RED, TEAL, CREAM, PURPLE]
    var icons := ["●", "× ○", "♞", "✎"]
    for i in range(4):
        var col := i % 2
        var row := i / 2
        var r := Rect2(28 + col * (card_w + gap), 455 + row * (card_h + 14), card_w, card_h)
        _rounded(r, PANEL, 22)
        draw_circle(Vector2(r.position.x + r.size.x * 0.5, r.position.y + 55), 33, Color(colors[i], 0.18))
        _txt(icons[i], Vector2(r.position.x + 5, r.position.y + 69), 38, colors[i], r.size.x - 10, HORIZONTAL_ALIGNMENT_CENTER)
        _txt(labels[i], Vector2(r.position.x + 8, r.position.y + 132), 25, CREAM, r.size.x - 16, HORIZONTAL_ALIGNMENT_CENTER)
        _txt("برای ورود لمس کن", Vector2(r.position.x + 8, r.position.y + 158), 13, Color("#a9bad0"), r.size.x - 16, HORIZONTAL_ALIGNMENT_CENTER)

    _rounded(Rect2(28, size.y - 100, size.x - 56, 58), Color("#254c60"), 18)
    _txt("بازی گروهی و دورهمی", Vector2(38, size.y - 63), 19, TEAL, size.x - 76, HORIZONTAL_ALIGNMENT_CENTER)

func _draw_die(center: Vector2, scale: float) -> void:
    var side := 88.0 * scale
    var rect := Rect2(center - Vector2.ONE * side * 0.5, Vector2.ONE * side)
    _rounded(rect, CREAM, 18)
    var spots := [Vector2(-0.23,-0.23), Vector2(0.23,0.23), Vector2(-0.23,0.23), Vector2(0.23,-0.23), Vector2(0,0), Vector2(0,-0.23), Vector2(0,0.23)]
    var count := maxi(1, dice_value)
    for i in range(count):
        draw_circle(center + spots[i] * side, 6.0 * scale, Color("#263b59"))

func _draw_ludo(size: Vector2) -> void:
    _txt("‹ بازگشت", Vector2(22, 42), 18, GOLD, 110)
    _txt("منچ", Vector2(24, 66), 34, CREAM, size.x - 48, HORIZONTAL_ALIGNMENT_CENTER)
    _txt("نوبت بازیکن " + str(current_player + 1), Vector2(24, 108), 18, [RED, BLUE, GREEN, GOLD][current_player], size.x - 48, HORIZONTAL_ALIGNMENT_CENTER)

    var board_size := minf(size.x - 44, size.y * 0.58)
    var board := Rect2((size.x - board_size) * 0.5, 155, board_size, board_size)
    _rounded(board, Color("#f5ead6"), 28)
    var cell := board_size / 15.0
    # Four colored home yards and a classic cross-shaped track.
    var homes := [
        Rect2(board.position + Vector2(cell, cell), Vector2(cell * 5, cell * 5)),
        Rect2(board.position + Vector2(cell * 9, cell), Vector2(cell * 5, cell * 5)),
        Rect2(board.position + Vector2(cell, cell * 9), Vector2(cell * 5, cell * 5)),
        Rect2(board.position + Vector2(cell * 9, cell * 9), Vector2(cell * 5, cell * 5))
    ]
    var cols := [RED, BLUE, GREEN, GOLD]
    for i in range(4):
        _rounded(homes[i], Color(cols[i], 0.9), 15)
        var inner := homes[i].grow(-cell * 0.85)
        _rounded(inner, Color("#fff8e9"), 13)
        for p in range(4):
            var px := inner.position.x + inner.size.x * (0.28 if p % 2 == 0 else 0.72)
            var py := inner.position.y + inner.size.y * (0.28 if p < 2 else 0.72)
            draw_circle(Vector2(px, py), cell * 0.27, Color(cols[i]))
            draw_circle(Vector2(px, py), cell * 0.18, Color("#fff4df"))

    # Track cells along the cross arms.
    for y in range(6, 9):
        for x in range(15):
            if x >= 6 and x <= 8:
                continue
            _rounded(Rect2(board.position + Vector2(x * cell + 1, y * cell + 1), Vector2(cell - 2, cell - 2)), Color("#fffdf6"), 3)
    for x in range(6, 9):
        for y in range(15):
            if y >= 6 and y <= 8:
                continue
            _rounded(Rect2(board.position + Vector2(x * cell + 1, y * cell + 1), Vector2(cell - 2, cell - 2)), Color("#fffdf6"), 3)

    # Colored finish lanes and center.
    for i in range(6):
        _rounded(Rect2(board.position + Vector2((6 + i) * cell + 1, 7 * cell + 1), Vector2(cell - 2, cell - 2)), Color(RED, 0.85), 3)
        _rounded(Rect2(board.position + Vector2(7 * cell + 1, (6 + i) * cell + 1), Vector2(cell - 2, cell - 2)), Color(BLUE, 0.85), 3)
    _rounded(Rect2(board.position + Vector2(6 * cell, 6 * cell), Vector2(3 * cell, 3 * cell)), Color("#e8d8b8"), 8)
    var c := board.position + Vector2(board_size * 0.5, board_size * 0.5)
    draw_colored_polygon(PackedVector2Array([c, c + Vector2(-cell*1.5,-cell*1.5), c + Vector2(cell*1.5,-cell*1.5)]), RED)
    draw_colored_polygon(PackedVector2Array([c, c + Vector2(cell*1.5,-cell*1.5), c + Vector2(cell*1.5,cell*1.5)]), BLUE)
    draw_colored_polygon(PackedVector2Array([c, c + Vector2(cell*1.5,cell*1.5), c + Vector2(-cell*1.5,cell*1.5)]), GOLD)
    draw_colored_polygon(PackedVector2Array([c, c + Vector2(-cell*1.5,cell*1.5), c + Vector2(-cell*1.5,-cell*1.5)]), GREEN)

    # Simple animated-ready pawn markers on the home areas.
    for i in range(4):
        var center := homes[i].get_center()
        var offset := Vector2((pawn_steps[i] % 2) * 15 - 7, int(pawn_steps[i] / 2) * 15 - 7)
        draw_circle(center + offset, cell * 0.32, Color(cols[i]).darkened(0.18))
        draw_circle(center + offset, cell * 0.20, Color(cols[i]))
    var die_rect := Rect2(size.x * 0.5 - 55, board.position.y + board_size + 38, 110, 110)
    _rounded(die_rect, Color("#243b5b"), 24)
    _draw_die(die_rect.get_center(), 0.88)
    _txt("تاس را لمس کن", Vector2(24, die_rect.end.y + 35), 19, GOLD, size.x - 48, HORIZONTAL_ALIGNMENT_CENTER)
    _txt(notice, Vector2(24, size.y - 42), 16, Color("#b8c9df"), size.x - 48, HORIZONTAL_ALIGNMENT_CENTER)

func _input(event: InputEvent) -> void:
    var point := Vector2.ZERO
    var pressed := false
    if event is InputEventScreenTouch and event.pressed:
        point = event.position
        pressed = true
    elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
        point = event.position
        pressed = true
    if not pressed:
        return

    var size := get_viewport_rect().size
    if screen == "home":
        var gap := 14.0
        var card_w := (size.x - 56.0 - gap) / 2.0
        for i in range(4):
            var col := i % 2
            var row := i / 2
            var r := Rect2(28 + col * (card_w + gap), 455 + row * 192, card_w, 178)
            if r.has_point(point):
                if i == 0:
                    screen = "ludo"
                    notice = "تاس را بزن و مهره را لمس کن"
                else:
                    selected_game = ["ludo", "tic", "chess", "words"][i]
                    notice = "این بازی در مرحله ساخت است"
                queue_redraw()
                return
    else:
        if point.y < 125 and point.x < 100:
            screen = "home"
            queue_redraw()
            return
        var board_size := minf(size.x - 44, size.y * 0.58)
        var board_bottom := 155 + board_size
        var die_rect := Rect2(size.x * 0.5 - 55, board_bottom + 38, 110, 110)
        if die_rect.has_point(point):
            dice_value = randi_range(1, 6)
            notice = "عدد " + str(dice_value) + " آمد؛ مهره‌ات را لمس کن"
        elif dice_value > 0 and point.y > 155 and point.y < board_bottom:
            var cell := board_size / 15.0
            var home_centers := [
                Vector2((size.x - board_size) * 0.5 + cell * 3.5, 155 + cell * 3.5),
                Vector2((size.x - board_size) * 0.5 + cell * 11.5, 155 + cell * 3.5),
                Vector2((size.x - board_size) * 0.5 + cell * 3.5, 155 + cell * 11.5),
                Vector2((size.x - board_size) * 0.5 + cell * 11.5, 155 + cell * 11.5)
            ]
            if point.distance_to(home_centers[current_player]) < cell * 2.8:
                pawn_steps[current_player] += dice_value
                notice = "مهره حرکت کرد؛ نوبت بعدی"
                dice_value = 0
                current_player = (current_player + 1) % 4
            else:
                notice = "مهره رنگ بازیکن فعال را لمس کن"
        queue_redraw()
