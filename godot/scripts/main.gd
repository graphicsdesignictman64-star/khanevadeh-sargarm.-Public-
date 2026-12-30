# Android APK build trigger; no gameplay changes.
extends Node2D

const BG := Color("#050b35")
const PANEL := Color("#102b72")
const CREAM := Color("#f5f8ff")
const GOLD := Color("#35d9ff")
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
const TRACK_STEPS := 49
const FINISH_STEP := 55
const HOME_LANES := [
    [Vector2i(1, 7), Vector2i(2, 7), Vector2i(3, 7), Vector2i(4, 7), Vector2i(5, 7), Vector2i(6, 7)],
    [Vector2i(7, 1), Vector2i(7, 2), Vector2i(7, 3), Vector2i(7, 4), Vector2i(7, 5), Vector2i(7, 6)],
    [Vector2i(13, 7), Vector2i(12, 7), Vector2i(11, 7), Vector2i(10, 7), Vector2i(9, 7), Vector2i(8, 7)],
    [Vector2i(7, 13), Vector2i(7, 12), Vector2i(7, 11), Vector2i(7, 10), Vector2i(7, 9), Vector2i(7, 8)]
]

var screen := "home"
var network_layer: CanvasLayer
var network_root: Control
var network_rooms_option: OptionButton
var network_refresh_button: Button
var network_host_button: Button
var network_join_button: Button
var network_close_button: Button
var network_status_label: Label
var network_name_input: LineEdit
var network_game_option: OptionButton
var network_start_game_button: Button
var network_color_option: OptionButton
var network_color_button: Button
var network_lobby_label: Label
var sf_network_submitted := false
var sf_network_waiting := false
var sf_network_names: Array = []
var network_active_slots: Array = []
var network_slot_names: Array = ["قرمز","آبی","سبز","زرد"]
var network_local_index := -1
var network_chess_white_index := 0
var network_tic_x_index := 0
var current_player := 0
var player_count := 4
var blockades_enabled := true
var capture_bonus_enabled := false
var entry_roll_available := false
var six_choice_pending := false
var entering_pawn := false
var bonus_move_pawn := -1
var dice_value := 0
var pawn_steps: Array = []
var notice := "یک بازی را انتخاب کن"
var rolling := false
var moving := false
var board_rect := Rect2()
var cell_size := 0.0
var die_rect := Rect2()
var ui_font: FontFile
var ui_bold_font: FontFile
var sfx_player: AudioStreamPlayer
var board_viewport: SubViewport
var board_3d: Node3D
var tic_size := 3
var tic_cells: Array = []
var tic_turn := 1
var tic_winner := 0
var tic_winning_cells: Array = []
var tic_board_rect := Rect2()
var tic_select_layer: CanvasLayer
var tic_select_root: Control
var tic_small_button: Button
var tic_large_button: Button
var tic_cell_buttons: Array[Button] = []
var ludo_select_layer: CanvasLayer
var ludo_select_root: Control
var ludo_count_buttons: Array[Button] = []
var chess_input_layer: CanvasLayer
var chess_input_root: Control
var chess_cell_buttons: Array[Button] = []
var chess_board: Array = []
var chess_white_turn := true
var chess_selected := Vector2i(-1, -1)
var chess_legal_targets: Array = []
var chess_status := "نوبت سفید"
var chess_board_rect := Rect2()

const SF_CATEGORIES := ["اسم", "فامیل", "شهر", "کشور", "غذا", "شغل", "میوه", "اشیا", "پوشاک", "اعضای بدن", "گل"]
const SF_LETTERS := ["آ","ا","ب","پ","ت","ث","ج","چ","ح","خ","د","ذ","ر","ز","ژ","س","ش","ص","ض","ط","ظ","ع","غ","ف","ق","ک","گ","ل","م","ن","و","ه","ی"]
const SF_ADMIN_HASH := "dccb5ce435440d9961e2785c38181c86540c2be843e791f4e706da62df8065e5"
const SF_WORDS := {
    "اسم": ["آرمان","آتنا","آیدا","آریا","امیر","احمد","الهام","باران","بهار","بهرام","پروین","پارسا","پویا","ترانه","تهمینه","جواد","جلال","چکامه","حامد","حسین","حمید","خسرو","داریوش","دانیال","رضا","رعنا","زهرا","زینب","ژاله","سارا","سعید","شادی","شهرام","صبا","طاهر","علی","عاطفه","غزل","فاطمه","فرهاد","قاسم","کامران","کیان","گلناز","لاله","مریم","محمد","مهدی","مینا","نازنین","نیما","وحید","هانیه","یاسمن"],
    "فامیل": ["آذری","ابراهیمی","احمدی","اسدی","امیری","باقری","بهشتی","پارسا","پورمحمدی","جعفری","جلالی","چگینی","حسینی","حیدری","خادمی","دادگر","رضایی","رحیمی","زارع","زندی","ژوله","سعیدی","شریفی","صادقی","طاهری","عباسی","علیزاده","فراهانی","قاسمی","کریمی","کاظمی","گلستانی","محمدی","موسوی","مرادی","نوری","هاشمی","یزدانی"],
    "شهر": ["آبادان","آمل","اراک","اردبیل","اصفهان","ایلام","بابل","بندرعباس","بوشهر","تبریز","تهران","خرم‌آباد","رشت","زنجان","ساری","سنندج","سمنان","شیراز","شهرکرد","قزوین","قم","کرج","کرمان","کاشان","گرگان","لاهیجان","مشهد","نیشابور","همدان","یزد"],
    "کشور": ["آلمان","آرژانتین","آذربایجان","افغانستان","امارات","اندونزی","ایران","برزیل","بلژیک","پاکستان","پرتغال","ترکیه","تونس","چین","دانمارک","روسیه","ژاپن","سوئد","سوئیس","شیلی","عراق","عمان","فرانسه","فنلاند","قبرس","کانادا","کره","گرجستان","لبنان","مصر","نروژ","هند","یونان"],
    "غذا": ["آش","آبگوشت","املت","انارپلو","باقالی‌پلو","بریان","پاستا","پیتزا","ترشی","ته‌چین","جوجه‌کباب","چلوکباب","حلیم","خورش","دلمه","زرشک‌پلو","سمنو","شامی","عدس‌پلو","فسنجان","قیمه","کباب","کله‌پاچه","لوبیاپلو","ماکارونی","مرصع‌پلو","میرزاقاسمی","نرگسی","واویشکا","یخنی"],
    "شغل": ["آهنگر","آشپز","آرایشگر","آتش‌نشان","بازیگر","برنامه‌نویس","باغبان","پزشک","پرستار","پلیس","تاجر","تعمیرکار","جراح","چاپچی","حسابدار","خیاط","دامپزشک","راننده","رفتگر","روزنامه‌نگار","سرباز","سفالگر","شاعر","طراح","عکاس","فروشنده","قاضی","کارمند","کشاورز","گرافیست","معلم","مهندس","نقاش","نجار","نوازنده","وکیل","یخچال‌ساز"],
    "میوه": ["آلبالو","آلو","انار","انبه","انجیر","به","پرتقال","توت","تمشک","خرمالو","خربزه","زالزالک","زردآلو","سیب","شلیل","طالبی","عناب","گلابی","گیلاس","لیمو","موز","نارنگی","نارگیل","هندوانه"],
    "اشیا": ["آینه","آچار","آلبوم","اتوبوس","اردک","ارّه","اسباب‌بازی","بشقاب","بطری","پتو","پنجره","تلفن","تخته","چتر","چمدان","حوله","خودکار","دستمال","دفتر","رادیو","زنگ","ساعت","سطل","شانه","قاشق","قلم","کتاب","کمد","لامپ","میز","مداد","نردبان","واژه‌نامه","یخچال"],
    "پوشاک": ["آستین","اورکت","بارانی","بلوز","پالتو","پیراهن","تیشرت","چادر","چکمه","دامن","روسری","روپوش","ژاکت","سارافون","شلوار","عبا","کاپشن","کلاه","مانتو","مقنعه","نیم‌بوت","جوراب"],
    "اعضای بدن": ["آرنج","بازو","بینی","پاشنه","پشت","پیشانی","چانه","چشم","حلق","دست","دندان","زانو","زبان","سر","سینه","شانه","شکم","صورت","فک","کبد","کمر","گردن","گوش","لب","مچ","معده","مو","ناخن","ناف"],
    "گل": ["آفتابگردان","ارکیده","اقاقیا","بابونه","بنفشه","پامچال","پریوش","پیونی","تاج‌خروس","جعفری","داوودی","رز","زالزالک","سوسن","سنبل","شقایق","لاله","مریم","نرگس","نیلوفر","یاس","یاسمن"]
}
var sf_players := 2
var sf_player_index := 0
var sf_letter := "م"
var sf_answers: Array = []
var sf_scores: Array = []
var sf_fields: Array[LineEdit] = []
var sf_layer: CanvasLayer
var sf_root: Control
var sf_admin_password: LineEdit
var sf_admin_hash := ""
var sf_notice := ""
var sf_selected_players := 2
var sf_words: Dictionary = {}
var sf_admin_category: OptionButton
var sf_admin_word: LineEdit
var sf_admin_save: Button

func _ready() -> void:
    set_process_input(true)
    randomize()
    if ResourceLoader.exists("res://fonts/Vazirmatn-Regular.ttf"):
        ui_font = load("res://fonts/Vazirmatn-Regular.ttf") as FontFile
    if ResourceLoader.exists("res://fonts/Vazirmatn-Bold.ttf"):
        ui_bold_font = load("res://fonts/Vazirmatn-Bold.ttf") as FontFile
    sfx_player = AudioStreamPlayer.new()
    sfx_player.volume_db = 0.0
    sfx_player.bus = "Master"
    add_child(sfx_player)
    board_viewport = SubViewport.new()
    board_viewport.name = "Game3DViewport"
    board_viewport.size = Vector2i(720, 720)
    board_viewport.transparent_bg = false
    board_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
    board_viewport.own_world_3d = true
    add_child(board_viewport)
    _create_tic_select_controls()
    _create_ludo_input_controls()
    _create_chess_input_controls()
    _create_network_controls()
    NetworkManager.game_state_received.connect(_net_apply_state)
    NetworkManager.lobby_updated.connect(_net_lobby_updated)
    NetworkManager.sf_submissions_ready.connect(_sf_network_round_ready)
    _sf_init()
    var board_scene: PackedScene = load("res://scenes/board_3d.tscn")
    board_3d = board_scene.instantiate()
    board_viewport.add_child(board_3d)
    _new_game()
    queue_redraw()


func _create_network_controls() -> void:
    network_layer = CanvasLayer.new()
    network_layer.layer = 30
    add_child(network_layer)
    network_root = Control.new()
    network_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    network_layer.add_child(network_root)
    network_name_input = LineEdit.new()
    network_name_input.placeholder_text = "نام بازیکن"
    network_name_input.text = NetworkManager.local_player_name
    network_root.add_child(network_name_input)
    network_host_button = Button.new()
    network_host_button.text = "ساخت اتاق"
    network_root.add_child(network_host_button)
    network_rooms_option = OptionButton.new()
    network_root.add_child(network_rooms_option)
    network_refresh_button = Button.new()
    network_refresh_button.text = "جست‌وجوی دوباره اتاق‌ها"
    network_root.add_child(network_refresh_button)
    network_join_button = Button.new()
    network_join_button.text = "اتصال به اتاق انتخاب‌شده"
    network_root.add_child(network_join_button)
    network_close_button = Button.new()
    network_close_button.text = "قطع اتصال"
    network_root.add_child(network_close_button)
    network_game_option = OptionButton.new()
    network_game_option.add_item("منچ")
    network_game_option.add_item("دوز")
    network_game_option.add_item("شطرنج")
    network_game_option.add_item("اسم‌وفامیل")
    network_root.add_child(network_game_option)
    network_start_game_button = Button.new()
    network_start_game_button.text = "انتخاب بازی و ادامه"
    network_root.add_child(network_start_game_button)
    network_color_option = OptionButton.new()
    for color_name in ["قرمز","آبی","سبز","زرد","بنفش","نارنجی","فیروزه‌ای","صورتی","قهوه‌ای","خاکستری"]:
        network_color_option.add_item(color_name)
    network_root.add_child(network_color_option)
    network_color_button = Button.new()
    network_color_button.text = "انتخاب رنگ من"
    network_root.add_child(network_color_button)
    network_lobby_label = Label.new()
    network_lobby_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    network_lobby_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    network_root.add_child(network_lobby_label)
    network_status_label = Label.new()
    network_status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    network_status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    network_root.add_child(network_status_label)
    network_name_input.text_submitted.connect(func(value: String): NetworkManager.set_local_player_name(value))
    network_name_input.focus_exited.connect(func(): NetworkManager.set_local_player_name(network_name_input.text))
    network_host_button.pressed.connect(func():
        NetworkManager.set_local_player_name(network_name_input.text)
        var err: Error = NetworkManager.host_room()
        if err == OK:
            network_status_label.text = "اتاق ساخته شد؛ گوشی‌های دیگر می‌توانند آن را پیدا کنند."
    )
    network_refresh_button.pressed.connect(func(): NetworkManager.start_discovery())
    network_join_button.pressed.connect(func():
        var index := network_rooms_option.selected
        if index >= 0 and index < NetworkManager.discovered_rooms.size():
            NetworkManager.connect_to_room(NetworkManager.discovered_rooms[index])
    )
    network_close_button.pressed.connect(func(): NetworkManager.close_room())
    network_start_game_button.pressed.connect(func():
        var game_ids := ["ludo","tic","chess","sf"]
        NetworkManager.host_select_game(game_ids[network_game_option.selected])
    )
    network_color_button.pressed.connect(func(): NetworkManager.select_local_color(network_color_option.selected))
    NetworkManager.status_changed.connect(func(message: String): network_status_label.text = message)
    NetworkManager.rooms_updated.connect(_network_rooms_updated)
    _sync_network_controls()
    NetworkManager.start_discovery()

func _network_rooms_updated(rooms: Array) -> void:
    if network_rooms_option == null:
        return
    var previous := network_rooms_option.selected
    network_rooms_option.clear()
    for room in rooms:
        var label := str(room.get("name", "اتاق خانواده")) + "  (" + str(room.get("players", 1)) + " نفر)"
        network_rooms_option.add_item(label)
    if network_rooms_option.item_count > 0:
        network_rooms_option.select(clamp(previous, 0, network_rooms_option.item_count - 1))

func _sync_network_controls() -> void:
    if network_root == null:
        return
    var size := get_viewport_rect().size
    var active := screen == "network"
    var connected := NetworkManager.is_connected_to_room()
    var game_chosen := not NetworkManager.selected_game.is_empty()
    network_root.visible = active

    network_name_input.visible = active
    network_name_input.position = Vector2(36, 285)
    network_name_input.size = Vector2(size.x - 72, 54)

    network_host_button.visible = active and not connected
    network_host_button.position = Vector2(36, 365)
    network_host_button.size = Vector2(size.x - 72, 58)
    network_rooms_option.visible = active and not connected
    network_rooms_option.position = Vector2(36, 445)
    network_rooms_option.size = Vector2(size.x - 72, 58)
    network_refresh_button.visible = active and not connected
    network_refresh_button.position = Vector2(36, 520)
    network_refresh_button.size = Vector2(size.x - 72, 54)
    network_join_button.visible = active and not connected
    network_join_button.position = Vector2(36, 595)
    network_join_button.size = Vector2(size.x - 72, 58)

    network_close_button.visible = active and connected
    network_close_button.position = Vector2(36, 365)
    network_close_button.size = Vector2(size.x - 72, 54)

    network_game_option.visible = active and connected and NetworkManager.is_host() and not game_chosen
    network_game_option.position = Vector2(36, 455)
    network_game_option.size = Vector2(size.x - 72, 58)
    network_start_game_button.visible = active and connected and NetworkManager.is_host() and not game_chosen
    network_start_game_button.position = Vector2(36, 530)
    network_start_game_button.size = Vector2(size.x - 72, 58)

    var choosing_color := active and connected and game_chosen
    network_color_option.visible = choosing_color
    network_color_option.position = Vector2(36, 475)
    network_color_option.size = Vector2(size.x - 72, 58)
    network_color_button.visible = choosing_color
    network_color_button.position = Vector2(36, 550)
    network_color_button.size = Vector2(size.x - 72, 58)
    network_lobby_label.visible = active and connected
    network_lobby_label.position = Vector2(30, 635)
    network_lobby_label.size = Vector2(size.x - 60, 170)
    network_status_label.position = Vector2(32, 850)
    network_status_label.size = Vector2(size.x - 64, 100)

func _draw_network(size: Vector2) -> void:
    _draw_icon_button("⌂ خانه", Rect2(14, 14, 142, 54))
    _text("بازی با گوشی‌های دیگر", Rect2(24, 115, size.x - 48, 58), 34, CREAM, HORIZONTAL_ALIGNMENT_CENTER)
    _text("هر دو گوشی به یک وای‌فای یا هات‌اسپات وصل باشند.", Rect2(30, 200, size.x - 60, 70), 20, Color("#b7c8df"), HORIZONTAL_ALIGNMENT_CENTER)
    _text("یک اتاق بساز یا اتاق‌های پیدا‌شده را انتخاب کن؛ نیازی به واردکردن IP نیست.", Rect2(30, 265, size.x - 60, 60), 18, GOLD, HORIZONTAL_ALIGNMENT_CENTER)
    _text("وضعیت: " + NetworkManager.connection_status, Rect2(24, 900, size.x - 48, 80), 18, Color("#6fe0cf"), HORIZONTAL_ALIGNMENT_CENTER)

func _net_lobby_updated(lobby: Dictionary) -> void:
    var names: Array = []
    var order: Array = lobby.get("order", [])
    var profiles: Dictionary = lobby.get("players", {})
    var colors: Dictionary = lobby.get("colors", {})
    var color_names := ["قرمز","آبی","سبز","زرد","بنفش","نارنجی","فیروزه‌ای","صورتی","قهوه‌ای","خاکستری"]
    var active_game := str(lobby.get("game", ""))
    if active_game == "chess":
        color_names = ["سفید","سیاه"]
    elif active_game == "tic":
        color_names = ["قرمز","آبی"]
    elif active_game == "ludo":
        color_names = ["قرمز","آبی","سبز","زرد"]
    sf_network_names.clear()
    network_active_slots.clear()
    network_local_index = order.find(multiplayer.get_unique_id())
    network_chess_white_index = 0
    network_tic_x_index = 0
    network_slot_names = ["قرمز","آبی","سبز","زرد"]
    for player_index in range(order.size()):
        var id = order[player_index]
        var profile: Dictionary = profiles.get(id, {})
        var player_name := str(profile.get("name", "بازیکن"))
        sf_network_names.append(player_name)
        var color_id := int(colors.get(id, -1))
        if active_game == "chess" and color_id == 0:
            network_chess_white_index = player_index
        if active_game == "tic" and color_id == 0:
            network_tic_x_index = player_index
        var suffix: String = " — " + str(color_names[color_id]) if color_id >= 0 and color_id < color_names.size() else " — در انتظار انتخاب رنگ"
        names.append(player_name + suffix)
        if color_id >= 0 and color_id < 4:
            network_active_slots.append(color_id)
            network_slot_names[color_id] = player_name
    network_lobby_label.text = "بازیکنان: " + "، ".join(names)
    var game_id_for_colors := str(lobby.get("game", ""))
    var color_limit := 10
    if game_id_for_colors == "ludo":
        color_limit = 4
    elif game_id_for_colors == "chess" or game_id_for_colors == "tic":
        color_limit = 2
    network_color_option.clear()
    for color_index in range(color_limit):
        network_color_option.add_item(color_names[color_index], color_index)
        network_color_option.set_item_disabled(color_index, colors.values().has(color_index))
    var my_id := multiplayer.get_unique_id()
    var turn_id := int(lobby.get("color_turn", -1))
    network_color_button.disabled = turn_id != my_id
    network_start_game_button.disabled = not NetworkManager.is_host()
    var game_id := str(lobby.get("game", ""))
    if not game_id.is_empty() and turn_id == -1:
        var screen_map := {"ludo":"ludo","tic":"tic_select","chess":"chess","sf":"sf_setup"}
        if screen_map.has(game_id) and screen != screen_map[game_id]:
            if game_id == "ludo":
                screen = "ludo"
                player_count = order.size()
                _new_game()
                if not network_active_slots.is_empty():
                    current_player = network_active_slots[0]
            elif game_id == "tic":
                screen = "tic_select"
            elif game_id == "chess":
                _start_chess()
            elif game_id == "sf":
                _sf_open_setup()
        queue_redraw()
    _sync_network_controls()

func _sf_network_round_ready(rows: Array) -> void:
    sf_answers = rows.duplicate(true)
    sf_players = rows.size()
    sf_scores.clear()
    for i in range(sf_players):
        sf_scores.append(0)
    _sf_score_round()
    screen = "sf_result"
    sf_network_waiting = false
    sf_network_submitted = false
    sf_notice = "پاسخ همه بازیکنان ثبت شد؛ امتیازدهی یک بار انجام شد"
    NetworkManager.publish_sf_results(sf_scores)
    queue_redraw()
    _sf_sync_controls()

func _net_publish_state() -> void:
    if not NetworkManager.is_connected_to_room():
        return
    if not NetworkManager.is_host() and screen.begins_with("sf_"):
        return
    var state := {
        "screen": screen,
        "current_player": current_player,
        "player_count": player_count,
        "blockades_enabled": blockades_enabled,
        "capture_bonus_enabled": capture_bonus_enabled,
        "dice_value": dice_value,
        "entry_roll_available": entry_roll_available,
        "six_choice_pending": six_choice_pending,
        "entering_pawn": entering_pawn,
        "bonus_move_pawn": bonus_move_pawn,
        "pawn_steps": pawn_steps.duplicate(true),
        "notice": notice,
        "tic_size": tic_size,
        "tic_cells": tic_cells.duplicate(true),
        "tic_turn": tic_turn,
        "tic_winner": tic_winner,
        "tic_winning_cells": tic_winning_cells.duplicate(true),
        "chess_board": chess_board.duplicate(true),
        "chess_white_turn": chess_white_turn,
        "chess_status": chess_status,
        "sf_letter": sf_letter,
        "sf_answers": sf_answers.duplicate(true),
        "sf_scores": sf_scores.duplicate(true),
        "sf_player_index": sf_player_index,
        "sf_players": sf_players
    }
    NetworkManager.send_game_state(state)

func _net_apply_state(state: Dictionary) -> void:
    for key in ["screen", "current_player", "player_count", "blockades_enabled", "capture_bonus_enabled", "dice_value", "entry_roll_available", "six_choice_pending", "entering_pawn", "bonus_move_pawn", "notice", "tic_size", "tic_turn", "tic_winner", "chess_white_turn", "chess_status", "sf_letter", "sf_player_index", "sf_players"]:
        if state.has(key):
            set(key, state[key])
    for key in ["pawn_steps", "tic_cells", "tic_winning_cells", "chess_board", "sf_answers", "sf_scores"]:
        if state.has(key):
            set(key, state[key].duplicate(true))
    if state.get("screen", "") == "sf_entry":
        sf_network_submitted = false
        sf_network_waiting = false
        for field in sf_fields:
            field.editable = true
            field.clear()
    chess_selected = Vector2i(-1, -1)
    chess_legal_targets.clear()
    _sf_sync_controls()
    queue_redraw()

func _create_tic_select_controls() -> void:
    tic_select_layer = CanvasLayer.new()
    tic_select_layer.layer = 20
    add_child(tic_select_layer)
    tic_select_root = Control.new()
    tic_select_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    tic_select_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
    tic_select_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
    tic_select_layer.add_child(tic_select_root)
    tic_small_button = Button.new()
    tic_large_button = Button.new()
    for button in [tic_small_button, tic_large_button]:
        button.text = ""
        button.flat = true
        button.focus_mode = Control.FOCUS_NONE
        button.mouse_filter = Control.MOUSE_FILTER_STOP
        button.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
        button.add_theme_stylebox_override("hover", StyleBoxEmpty.new())
        button.add_theme_stylebox_override("pressed", StyleBoxEmpty.new())
        button.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
        button.modulate = Color(1, 1, 1, 0)
        tic_select_root.add_child(button)
    tic_small_button.pressed.connect(_start_tic.bind(3))
    tic_large_button.pressed.connect(_start_tic.bind(5))
    for i in range(25):
        var cell_button := _make_transparent_button()
        var cell_index := i
        cell_button.pressed.connect(_on_tic_cell_pressed.bind(cell_index))
        tic_select_root.add_child(cell_button)
        tic_cell_buttons.append(cell_button)
    _sync_tic_select_controls()

func _sync_tic_select_controls() -> void:
    if tic_select_root == null:
        return
    var size := get_viewport_rect().size
    var small_rect := _tic_select_small_rect(size)
    var large_rect := _tic_select_large_rect(size)
    tic_small_button.position = small_rect.position
    tic_small_button.size = small_rect.size
    tic_large_button.position = large_rect.position
    tic_large_button.size = large_rect.size
    var active := screen == "tic_select"
    tic_small_button.visible = active
    tic_large_button.visible = active
    var board_active := screen == "tic"
    var cell := tic_board_rect.size.x / float(maxi(1, tic_size))
    for i in range(tic_cell_buttons.size()):
        var button := tic_cell_buttons[i]
        var row := int(i / tic_size)
        var col := i % tic_size
        button.position = tic_board_rect.position + Vector2(col, row) * cell
        button.size = Vector2.ONE * cell
        button.visible = board_active and i < tic_size * tic_size
        button.disabled = not board_active or tic_winner != 0 or (NetworkManager.is_connected_to_room() and network_local_index != (network_tic_x_index if tic_turn == 1 else 1 - network_tic_x_index))
        button.mouse_filter = Control.MOUSE_FILTER_STOP if button.visible else Control.MOUSE_FILTER_IGNORE

# Shared transparent hit target; callers bind each cell/player index explicitly.
func _make_transparent_button() -> Button:
    var button := Button.new()
    button.text = ""
    button.flat = true
    button.focus_mode = Control.FOCUS_NONE
    button.mouse_filter = Control.MOUSE_FILTER_STOP
    button.modulate = Color(1, 1, 1, 0)
    button.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
    button.add_theme_stylebox_override("hover", StyleBoxEmpty.new())
    button.add_theme_stylebox_override("pressed", StyleBoxEmpty.new())
    button.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
    return button

func _on_tic_cell_pressed(index: int) -> void:
    if screen != "tic" or tic_winner != 0 or index < 0 or index >= tic_cells.size():
        return
    if NetworkManager.is_connected_to_room():
        var expected := network_tic_x_index if tic_turn == 1 else 1 - network_tic_x_index
        if network_local_index != expected:
            return
    if tic_cells[index] != 0:
        return
    var row := int(index / tic_size)
    var col := index % tic_size
    tic_cells[index] = tic_turn
    if _tic_has_won(row, col, tic_turn):
        tic_winner = tic_turn
        tic_winning_cells = _tic_get_winning_cells(row, col, tic_turn)
    elif tic_cells.count(0) == 0:
        tic_winner = 3
    else:
        tic_turn = 3 - tic_turn
    queue_redraw()
    call_deferred("_net_publish_state")

func _create_ludo_input_controls() -> void:
    ludo_select_layer = CanvasLayer.new()
    ludo_select_layer.layer = 21
    add_child(ludo_select_layer)
    ludo_select_root = Control.new()
    ludo_select_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    ludo_select_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
    ludo_select_layer.add_child(ludo_select_root)
    for i in range(3):
        var button := _make_transparent_button()
        button.pressed.connect(_select_ludo_player_count.bind(i))
        ludo_select_root.add_child(button)
        ludo_count_buttons.append(button)
    _sync_ludo_input_controls()

func _select_ludo_player_count(index: int) -> void:
    if screen != "ludo" or NetworkManager.is_connected_to_room():
        return
    player_count = clampi(index + 2, 2, 4)
    _new_game()
    queue_redraw()

func _sync_ludo_input_controls() -> void:
    if ludo_select_root == null:
        return
    var size := get_viewport_rect().size
    var active := screen == "ludo" and not NetworkManager.is_connected_to_room()
    for i in range(ludo_count_buttons.size()):
        var button := ludo_count_buttons[i]
        var rect := _ludo_player_control_rect(i, size)
        button.position = rect.position
        button.size = rect.size
        button.visible = screen == "ludo"
        button.disabled = not active
        button.mouse_filter = Control.MOUSE_FILTER_STOP if active else Control.MOUSE_FILTER_IGNORE

func _create_chess_input_controls() -> void:
    chess_input_layer = CanvasLayer.new()
    chess_input_layer.layer = 21
    add_child(chess_input_layer)
    chess_input_root = Control.new()
    chess_input_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    chess_input_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
    chess_input_layer.add_child(chess_input_root)
    for i in range(64):
        var button := _make_transparent_button()
        var file := i % 8
        var rank := int(i / 8)
        button.pressed.connect(_on_chess_cell_pressed.bind(file, rank))
        chess_input_root.add_child(button)
        chess_cell_buttons.append(button)
    _sync_chess_input_controls()

func _on_chess_cell_pressed(file: int, rank: int) -> void:
    if screen != "chess":
        return
    if NetworkManager.is_connected_to_room():
        var expected := network_chess_white_index if chess_white_turn else 1 - network_chess_white_index
        if network_local_index != expected:
            return
    var turn_before := chess_white_turn
    _chess_tap(file, rank)
    if chess_white_turn != turn_before:
        call_deferred("_net_publish_state")

func _sync_chess_input_controls() -> void:
    if chess_input_root == null:
        return
    var active := screen == "chess"
    var cell := chess_board_rect.size.x / 8.0
    var size := get_viewport_rect().size
    for i in range(chess_cell_buttons.size()):
        var button := chess_cell_buttons[i]
        var file := i % 8
        var rank := int(i / 8)
        button.position = chess_board_rect.position + Vector2(file, rank) * cell
        button.size = Vector2.ONE * cell
        button.visible = active and chess_board_rect.size.x > 0
        button.disabled = NetworkManager.is_connected_to_room() and network_local_index != (network_chess_white_index if chess_white_turn else 1 - network_chess_white_index)
        button.mouse_filter = Control.MOUSE_FILTER_STOP if active else Control.MOUSE_FILTER_IGNORE

func _process(_delta: float) -> void:
    _sync_tic_select_controls()
    _sync_ludo_input_controls()
    _sync_chess_input_controls()
    _sf_sync_controls()
    _sync_network_controls()

func _play_sfx(frequency: float, duration: float = 0.11) -> void:
    if sfx_player == null:
        return
    var sample_rate := 22050
    var frame_count := maxi(1, int(float(sample_rate) * duration))
    var wav := AudioStreamWAV.new()
    wav.format = AudioStreamWAV.FORMAT_16_BITS
    wav.mix_rate = sample_rate
    wav.stereo = false
    var pcm := PackedByteArray()
    pcm.resize(frame_count * 2)
    for i in range(frame_count):
        var t := float(i) / float(sample_rate)
        var envelope := pow(1.0 - float(i) / float(frame_count), 1.8)
        var tone := sin(TAU * frequency * t)
        var overtone := sin(TAU * frequency * 2.01 * t) * 0.22
        var sample := clampf((tone + overtone) * 0.48 * envelope, -1.0, 1.0)
        pcm.encode_s16(i * 2, int(sample * 32767.0))
    wav.data = pcm
    sfx_player.stream = wav
    sfx_player.play()


func _route_indices(player: int) -> Array:
    var route: Array = []
    var index: int = STARTS[player]
    while route.size() < 52:
        if index == STARTS[player] or not (index in STARTS):
            route.append(index)
        index = (index - 1 + 52) % 52
        if index == STARTS[player]:
            break
    return route

func _route_index_for_step(player: int, step: int) -> int:
    var route := _route_indices(player)
    return int(route[step % route.size()])

func _active_player_ids() -> Array:
    if NetworkManager.is_connected_to_room() and not network_active_slots.is_empty():
        return network_active_slots.duplicate()
    if player_count == 2:
        return [0, 2]
    if player_count == 3:
        return [0, 1, 2]
    return [0, 1, 2, 3]

func _next_player(player: int) -> int:
    var active := _active_player_ids()
    var index := active.find(player)
    return int(active[(index + 1) % active.size()])

func _enemy_blockade_at(player: int, track_index: int) -> bool:
    if not blockades_enabled:
        return false
    for other in _active_player_ids():
        if other == player:
            continue
        var count := 0
        for other_pawn in range(4):
            var other_step: int = pawn_steps[other][other_pawn]
            if other_step >= 0 and other_step < TRACK_STEPS and _route_index_for_step(other, other_step) == track_index:
                count += 1
        if count >= 2:
            return true
    return false

func _move_path_clear(player: int, pawn: int, distance: int) -> bool:
    if not blockades_enabled:
        return true
    var step: int = pawn_steps[player][pawn]
    if step < 0 or step >= TRACK_STEPS:
        return true
    for offset in range(1, distance + 1):
        var next_step := step + offset
        if next_step >= TRACK_STEPS:
            break
        if _enemy_blockade_at(player, _route_index_for_step(player, next_step)):
            return false
    return true

func _new_game() -> void:
    moving = false
    rolling = false
    pawn_steps.clear()
    for player in range(4):
        pawn_steps.append([-1, -1, -1, -1])
    current_player = 0
    dice_value = 0
    entry_roll_available = false
    six_choice_pending = false
    entering_pawn = false
    bonus_move_pawn = -1
    notice = "تاس را لمس کن"

func _draw() -> void:
    var size := get_viewport_rect().size
    draw_rect(Rect2(Vector2.ZERO, size), BG)
    draw_circle(Vector2(size.x * 0.88, size.y * 0.10), size.x * 0.54, Color("#102c91", 0.58))
    draw_circle(Vector2(size.x * 0.04, size.y * 0.82), size.x * 0.42, Color("#082b80", 0.55))
    draw_circle(Vector2(size.x * 0.52, size.y * 0.52), size.x * 0.62, Color("#071e67", 0.30))
    draw_arc(Vector2(size.x * 0.92, size.y * 0.88), size.x * 0.43, 3.2, 5.8, 64, Color("#174ce0", 0.30), 3.0, true)
    if screen == "home":
        _draw_home(size)
    elif screen == "help":
        _draw_help(size)
    elif screen == "about":
        _draw_about(size)
    elif screen == "network":
        _draw_network(get_viewport_rect().size)
    elif screen == "tic_select":
        _draw_tic_select(size)
    elif screen == "tic":
        _draw_tic(size)
    elif screen == "chess":
        _draw_chess(size)
    elif screen.begins_with("sf_"):
        _draw_sf(size)
    else:
        _draw_ludo(size)

func _draw_icon_button(label: String, rect: Rect2, tint: Color = GOLD) -> void:
    _panel(rect, Color("#263f60"), 12)
    _text(label, rect.grow(-3.0), 19, tint, HORIZONTAL_ALIGNMENT_CENTER)

func _home_tile_rect(index: int, size: Vector2) -> Rect2:
    var gap_x := 14.0
    var gap_y := maxf(10.0, size.y * 0.012)
    var width := (size.x - 48.0 - gap_x) / 2.0
    var height := minf(174.0, size.y * 0.14)
    var top := size.y * 0.355
    return Rect2(24.0 + (index % 2) * (width + gap_x), top + (index / 2) * (height + gap_y), width, height)

## Home menu footer navigation: help, about, and exit.
func _draw_home(size: Vector2) -> void:
    # Glossy neon header and hero banner; all original touch rectangles stay unchanged.
    _panel(Rect2(24, 42, size.x - 48, 88), Color("#09266e"), 28)
    draw_arc(Rect2(28, 46, size.x - 56, 80).get_center(), 42, 0.1, PI - 0.1, 64, Color("#25d9ff", 0.72), 2.0, true)
    _text_bold("♛  خانواده سرگرم  ♟", Rect2(24, 48, size.x - 48, 58), 39, CREAM, HORIZONTAL_ALIGNMENT_CENTER)
    _text("همه بازی‌ها؛ همین‌جا، کنار هم", Rect2(24, 112, size.x - 48, 38), 18, Color("#b9eaff"), HORIZONTAL_ALIGNMENT_CENTER)
    _panel(Rect2(24, 170, size.x - 48, 205), Color("#073eaa"), 30)
    draw_circle(Vector2(size.x * 0.5, 255), 78, Color("#0b7fff", 0.30))
    draw_arc(Vector2(size.x * 0.5, 255), 91, 0.2, 5.9, 64, Color("#22dcff", 0.95), 4.0, true)
    draw_arc(Vector2(size.x * 0.5, 255), 102, 3.3, 6.0, 64, Color("#5964ff", 0.85), 2.0, true)
    _draw_die(Vector2(size.x * 0.5, 255), 1.0, 5)
    _text_bold("بازی کن، بخند، کنار هم باش", Rect2(36, 326, size.x - 72, 32), 21, CREAM, HORIZONTAL_ALIGNMENT_CENTER)
    _text_bold("🎮  بازی‌ها", Rect2(30, 408, size.x - 60, 42), 28, CREAM)
    draw_line(Vector2(160, 429), Vector2(size.x - 28, 429), Color("#1879ed", 0.85), 2.0, true)
    var labels := ["منچ", "دوز", "شطرنج", "اسم‌فامیل"]
    var symbols := ["●", "×  ○", "♞", "✎"]
    var tile_colors := [Color("#123cbd"), Color("#0756bd"), Color("#087e68"), Color("#a45a08")]
    for i in range(4):
        var rect := _home_tile_rect(i, size)
        _panel(rect, tile_colors[i], 24)
        draw_circle(Vector2(rect.get_center().x, rect.position.y + 55), 42, Color(COLORS[i], 0.24))
        draw_arc(Vector2(rect.get_center().x, rect.position.y + 55), 45, 0, TAU, 56, Color(COLORS[i], 0.82), 2.4, true)
        _text_bold(symbols[i], Rect2(rect.position.x + 8, rect.position.y + 20, rect.size.x - 16, 62), 42, COLORS[i], HORIZONTAL_ALIGNMENT_CENTER)
        _text_bold(labels[i], Rect2(rect.position.x + 8, rect.position.y + 98, rect.size.x - 16, 42), 29, CREAM, HORIZONTAL_ALIGNMENT_CENTER)
        _text("بازی تک‌گوشی", Rect2(rect.position.x + 8, rect.position.y + 139, rect.size.x - 16, 25), 16, Color("#c4dcff"), HORIZONTAL_ALIGNMENT_CENTER)
        draw_circle(Vector2(rect.end.x - 34, rect.get_center().y), 18, Color("#164fc0", 0.9))
        _text("›", Rect2(rect.end.x - 49, rect.get_center().y - 22, 30, 42), 30, CREAM, HORIZONTAL_ALIGNMENT_CENTER)
    _panel(Rect2(24, size.y - 142, size.x - 48, 40), Color("#0a3d8b"), 18)
    _text("◉  اتصال چندگوشی با وای‌فای یا هات‌اسپات  ◉", Rect2(34, size.y - 138, size.x - 68, 32), 17, Color("#63eaff"), HORIZONTAL_ALIGNMENT_CENTER)
    var footer_gap := 8.0
    var footer_width := (size.x - 48.0 - footer_gap * 2.0) / 3.0
    var footer_y := size.y - 88.0
    var footer_labels := ["★  راهنما", "▥  درباره ما", "خروج  ⇥"]
    var footer_colors := [Color("#3924c8"), Color("#0758ce"), Color("#c51d65")]
    for i in range(3):
        var footer_rect := Rect2(24.0 + i * (footer_width + footer_gap), footer_y, footer_width, 54.0)
        _panel(footer_rect, footer_colors[i], 22)
        _text_bold(footer_labels[i], footer_rect.grow(-3.0), 18, CREAM, HORIZONTAL_ALIGNMENT_CENTER)

func _draw_help(size: Vector2) -> void:
    _draw_icon_button("⌂ بازگشت", Rect2(14, 14, 154, 54))
    _text_bold("راهنمای بازی", Rect2(24, 96, size.x - 48, 62), 36, GOLD, HORIZONTAL_ALIGNMENT_CENTER)

    var offline_rect := Rect2(24, 180, size.x - 48, 300)
    _panel(offline_rect, PANEL, 22)
    _text_bold("بازی آفلاین | بدون اینترنت", Rect2(44, 198, size.x - 88, 42), 25, Color("#6fe0cf"), HORIZONTAL_ALIGNMENT_RIGHT)
    var offline_lines := [
        "۱. یکی از چهار بازی صفحه اصلی را انتخاب کن.",
        "۲. همه بازی‌ها روی همین گوشی اجرا می‌شوند.",
        "۳. منچ: ۲ تا ۴ نفر؛ دوز: صفحه ۳×۳ یا ۵×۵.",
        "۴. شطرنج و اسم‌وفامیل هم نوبتی و تک‌گوشی‌اند."
    ]
    for i in range(offline_lines.size()):
        _text(offline_lines[i], Rect2(44, 254 + i * 48, size.x - 88, 38), 18, CREAM, HORIZONTAL_ALIGNMENT_RIGHT)

    var online_rect := Rect2(24, 505, size.x - 48, 300)
    _panel(online_rect, PANEL, 22)
    _text_bold("بازی چندگوشی با وای‌فای", Rect2(44, 523, size.x - 88, 42), 25, Color("#6fe0cf"), HORIZONTAL_ALIGNMENT_RIGHT)
    var online_lines := [
        "۱. گوشی‌ها را به یک وای‌فای یا هات‌اسپات وصل کنید.",
        "۲. در صفحه اصلی «اتصال چندگوشی» را باز کنید.",
        "۳. یک نفر اتاق بسازد؛ بقیه اتاق را پیدا و وصل شوند.",
        "۴. میزبان بازی را انتخاب می‌کند.",
        "برای این روش اینترنت لازم نیست؛ شبکه مشترک کافی است."
    ]
    for i in range(online_lines.size()):
        _text(online_lines[i], Rect2(44, 576 + i * 42, size.x - 88, 36), 17, CREAM, HORIZONTAL_ALIGNMENT_RIGHT)

func _draw_about(size: Vector2) -> void:
    _draw_icon_button("⌂ بازگشت", Rect2(14, 14, 154, 54))
    _text_bold("درباره ما", Rect2(24, 112, size.x - 48, 66), 36, GOLD, HORIZONTAL_ALIGNMENT_CENTER)

    var about_rect := Rect2(30, 220, size.x - 60, 370)
    _panel(about_rect, PANEL, 24)
    _text_bold("خانواده سرگرم", Rect2(50, 258, size.x - 100, 58), 32, CREAM, HORIZONTAL_ALIGNMENT_CENTER)
    _text("بازی‌های ساده و خانوادگی برای لحظه‌های شاد", Rect2(52, 340, size.x - 104, 42), 20, Color("#d5e0ef"), HORIZONTAL_ALIGNMENT_CENTER)
    _text("کنار دوستان و اعضای خانواده.", Rect2(52, 384, size.x - 104, 42), 20, Color("#d5e0ef"), HORIZONTAL_ALIGNMENT_CENTER)

    _panel(Rect2(54, 470, size.x - 108, 82), Color("#24495b"), 18)
    _text_bold("تماس با ما", Rect2(70, 474, size.x - 140, 30), 17, Color("#b7c8df"), HORIZONTAL_ALIGNMENT_CENTER)
    _text_bold("۰۹۱۹۱۵۲۴۲۴۵", Rect2(70, 505, size.x - 140, 40), 27, Color("#6fe0cf"), HORIZONTAL_ALIGNMENT_CENTER)

func _home_footer_button_rect(index: int, size: Vector2) -> Rect2:
    var gap := 8.0
    var width := (size.x - 48.0 - gap * 2.0) / 3.0
    return Rect2(24.0 + index * (width + gap), size.y - 88.0, width, 54.0)

func _ludo_player_control_rect(index: int, size: Vector2) -> Rect2:
    var gap := 8.0
    var width := (size.x - 32.0 - gap * 2.0) / 3.0
    return Rect2(16.0 + index * (width + gap), 116.0, width, 54.0)

func _ludo_option_rect(index: int, size: Vector2) -> Rect2:
    var gap := 12.0
    var width := (size.x - 48.0 - gap) / 2.0
    return Rect2(24.0 + index * (width + gap), 180.0, width, 46.0)

func _draw_ludo(size: Vector2) -> void:
    _draw_icon_button("⌂ خانه", Rect2(14, 14, 142, 54))
    _text("منچ", Rect2(120, 22, size.x - 240, 42), 30, CREAM, HORIZONTAL_ALIGNMENT_CENTER)
    _panel(Rect2(24, 68, size.x - 48, 42), Color("#1b2b46"), 18)
    draw_circle(Vector2(48, 89), 9, COLORS[current_player])
    var current_name: String = str(network_slot_names[current_player]) if NetworkManager.is_connected_to_room() and current_player < network_slot_names.size() else str(PLAYER_NAMES[current_player])
    _text("نوبت " + current_name, Rect2(64, 72, size.x - 88, 34), 21, CREAM, HORIZONTAL_ALIGNMENT_CENTER)
    for i in range(3):
        var player_rect := _ludo_player_control_rect(i, size)
        var selected := i + 2 == player_count
        _panel(player_rect, Color("#527b9c") if selected else Color("#31506b"), 13)
        _text(["۲ بازیکن", "۳ بازیکن", "۴ بازیکن"][i], player_rect.grow(-3), 20, CREAM, HORIZONTAL_ALIGNMENT_CENTER)
    var blockade_rect := _ludo_option_rect(0, size)
    var capture_rect := _ludo_option_rect(1, size)
    _panel(blockade_rect, Color("#38634e") if blockades_enabled else Color("#f4f8ff"), 13)
    _panel(capture_rect, Color("#38634e") if capture_bonus_enabled else Color("#f4f8ff"), 13)
    _text("سد: " + ("روشن" if blockades_enabled else "خاموش"), blockade_rect.grow(-3), 18, CREAM, HORIZONTAL_ALIGNMENT_CENTER)
    _text("پاداش زدن: " + ("روشن" if capture_bonus_enabled else "خاموش"), capture_rect.grow(-3), 18, CREAM, HORIZONTAL_ALIGNMENT_CENTER)

    var board_size := minf(size.x - 32.0, size.y * 0.46)
    board_rect = Rect2((size.x - board_size) * 0.5, 236, board_size, board_size)
    cell_size = board_size / 15.0
    # The Ludo play surface is rendered by the reusable real 3D stage.
    if board_viewport != null and board_3d != null:
        board_3d.sync_pawns(pawn_steps, current_player, dice_value, _active_player_ids())
        draw_texture_rect(board_viewport.get_texture(), board_rect, false)
    var die_y := board_rect.end.y + 18
    die_rect = Rect2(size.x * 0.5 - 96, die_y, 192, 104)
    var dice_hint := "تاس را لمس کن" if dice_value == 0 else "عدد " + str(dice_value) + " — مهره را انتخاب کن"
    _panel(die_rect, Color("#243b5b"), 22)
    _text(dice_hint, die_rect.grow(-5), 23, GOLD, HORIZONTAL_ALIGNMENT_CENTER)
    var notice_rect := Rect2(14, size.y - 62, size.x - 28, 48)
    _panel(notice_rect, Color("#1b2b46"), 15)
    _text(notice, notice_rect.grow(-5), 23, Color("#f1f5ff"), HORIZONTAL_ALIGNMENT_CENTER)


func _load_ludo_board() -> void:
    if board_viewport == null:
        return
    if board_3d != null:
        board_3d.queue_free()
    var packed: PackedScene = load("res://scenes/board_3d.tscn")
    board_3d = packed.instantiate()
    board_viewport.add_child(board_3d)

func _start_chess() -> void:
    chess_board.clear()
    for ch in "rnbqkbnrpppppppp................................PPPPPPPPRNBQKBNR":
        chess_board.append(ch)
    chess_white_turn = true
    chess_selected = Vector2i(-1, -1)
    chess_legal_targets.clear()
    chess_status = "نوبت سفید"
    screen = "chess"
    queue_redraw()

func _draw_chess(size: Vector2) -> void:
    _draw_icon_button("⌂ خانه", Rect2(14, 14, 154, 54))
    _text("شطرنج", Rect2(150, 22, size.x - 180, 48), 31, CREAM, HORIZONTAL_ALIGNMENT_CENTER)
    _panel(Rect2(24, 82, size.x - 48, 62), Color("#263f60"), 18)
    var chess_turn_label := chess_status
    if NetworkManager.is_connected_to_room() and sf_network_names.size() >= 2 and (chess_status == "نوبت سفید" or chess_status == "نوبت سیاه"):
        var chess_turn_index := network_chess_white_index if chess_white_turn else 1 - network_chess_white_index
        chess_turn_label = "نوبت " + str(sf_network_names[chess_turn_index])
    _text(chess_turn_label, Rect2(34, 88, size.x - 68, 50), 23, GOLD, HORIZONTAL_ALIGNMENT_CENTER)
    var side := minf(size.x - 32.0, size.y - 360.0)
    side = maxf(240.0, side)
    chess_board_rect = Rect2((size.x - side) * 0.5, 158, side, side)
    var cell := side / 8.0
    var glyphs := {"K":"♔","Q":"♕","R":"♖","B":"♗","N":"♘","P":"♙","k":"♚","q":"♛","r":"♜","b":"♝","n":"♞","p":"♟"}
    draw_rect(chess_board_rect.grow(11.0), Color("#081a58"), true)
    draw_rect(chess_board_rect.grow(5.0), Color("#27d7ff"), false, 3.0)
    for rank in range(8):
        for file in range(8):
            var rect := Rect2(chess_board_rect.position + Vector2(file, rank) * cell, Vector2.ONE * cell)
            var coord := Vector2i(file, rank)
            var light := (rank + file) % 2 == 1
            draw_rect(rect, Color("#1765b9") if light else Color("#09245e"), true)
            if chess_selected == coord:
                draw_rect(rect, Color("#e8c84a", 0.68), true)
            elif coord in chess_legal_targets:
                draw_rect(rect, Color("#72d69a", 0.30), true)
            var piece := _chess_piece(file, rank)
            if piece != ".":
                var piece_color := Color("#fffaf0") if _chess_is_white(piece) else Color("#202633")
                var outline := Color("#302a24") if _chess_is_white(piece) else Color("#f5e8d2")
                var font := ThemeDB.fallback_font
                var font_size := int(cell * 0.78)
                var text_size := font.get_string_size(glyphs[piece], HORIZONTAL_ALIGNMENT_LEFT, -1, font_size)
                var text_pos := rect.position + Vector2((cell - text_size.x) * 0.5, (cell + text_size.y * 0.72) * 0.5)
                draw_string_outline(font, text_pos, glyphs[piece], HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, 3, outline)
                draw_string(font, text_pos, glyphs[piece], HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, piece_color)
            if file == 0:
                draw_string(ThemeDB.fallback_font, rect.position + Vector2(3, 13), str(8 - rank), HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color("#4b392b"))
            if rank == 7:
                draw_string(ThemeDB.fallback_font, rect.position + Vector2(cell - 13, cell - 3), "abcdefgh"[file], HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color("#4b392b"))
    _panel(Rect2(24, size.y - 100, size.x - 48, 62), Color("#263f60"), 18)
    _text("مهره را لمس کن، سپس خانه مقصد را انتخاب کن", Rect2(32, size.y - 94, size.x - 64, 50), 19, CREAM, HORIZONTAL_ALIGNMENT_CENTER)
    _draw_icon_button("↻ شروع دوباره", Rect2(size.x - 174, size.y - 158, 154, 48))

func _chess_piece(file: int, rank: int) -> String:
    if file < 0 or file > 7 or rank < 0 or rank > 7:
        return "."
    return str(chess_board[rank * 8 + file])

func _chess_is_white(piece: String) -> bool:
    return piece != "." and piece == piece.to_upper()

func _chess_pseudo(board: Array, file: int, rank: int) -> Array:
    var piece: String = board[rank * 8 + file]
    if piece == ".":
        return []
    var white := _chess_is_white(piece)
    var kind := piece.to_lower()
    var result: Array = []
    var add := func(x: int, y: int):
        if x < 0 or x > 7 or y < 0 or y > 7:
            return false
        var target: String = board[y * 8 + x]
        if target != "." and _chess_is_white(target) == white:
            return false
        result.append(Vector2i(x, y))
        return target == "."
    if kind == "p":
        var step := -1 if white else 1
        var next := rank + step
        if next >= 0 and next < 8 and board[next * 8 + file] == ".":
            add.call(file, next)
            var home := 6 if white else 1
            if rank == home and board[(rank + step * 2) * 8 + file] == ".":
                add.call(file, rank + step * 2)
        for dx: int in [-1, 1]:
            var x: int = file + dx
            if x >= 0 and x < 8 and next >= 0 and next < 8:
                var target: String = board[next * 8 + x]
                if target != "." and _chess_is_white(target) != white:
                    add.call(x, next)
    elif kind == "n":
        for d in [Vector2i(1,2),Vector2i(2,1),Vector2i(-1,2),Vector2i(-2,1),Vector2i(1,-2),Vector2i(2,-1),Vector2i(-1,-2),Vector2i(-2,-1)]:
            add.call(file + d.x, rank + d.y)
    else:
        var dirs: Array = []
        if kind in ["b", "q"]:
            dirs += [Vector2i(1,1),Vector2i(1,-1),Vector2i(-1,1),Vector2i(-1,-1)]
        if kind in ["r", "q"]:
            dirs += [Vector2i(1,0),Vector2i(-1,0),Vector2i(0,1),Vector2i(0,-1)]
        if kind == "k":
            dirs = [Vector2i(1,1),Vector2i(1,-1),Vector2i(-1,1),Vector2i(-1,-1),Vector2i(1,0),Vector2i(-1,0),Vector2i(0,1),Vector2i(0,-1)]
        for d: Vector2i in dirs:
            var x: int = file + d.x
            var y: int = rank + d.y
            while x >= 0 and x < 8 and y >= 0 and y < 8:
                var keep_going: bool = add.call(x, y)
                if not keep_going or kind == "k":
                    break
                x += d.x
                y += d.y
    return result

func _chess_attacked(board: Array, file: int, rank: int, by_white: bool) -> bool:
    for y in range(8):
        for x in range(8):
            var p: String = board[y * 8 + x]
            if p == "." or _chess_is_white(p) != by_white:
                continue
            var kind := p.to_lower()
            var dx := file - x
            var dy := rank - y
            if kind == "p":
                var step := -1 if by_white else 1
                if dy == step and abs(dx) == 1:
                    return true
            elif kind == "n":
                if abs(dx) * abs(dy) == 2:
                    return true
            elif kind == "k":
                if max(abs(dx), abs(dy)) == 1:
                    return true
            else:
                var diagonal: bool = abs(dx) == abs(dy) and dx != 0
                var straight: bool = (dx == 0) != (dy == 0)
                if (kind == "b" and not diagonal) or (kind == "r" and not straight) or (kind == "q" and not (diagonal or straight)):
                    continue
                var steps := maxi(abs(dx), abs(dy))
                var sx := signi(dx)
                var sy := signi(dy)
                var clear := true
                for n in range(1, steps):
                    if board[(y + sy * n) * 8 + x + sx * n] != ".":
                        clear = false
                        break
                if clear:
                    return true
    return false

func _chess_in_check(board: Array, white: bool) -> bool:
    var king := "K" if white else "k"
    var king_index := board.find(king)
    if king_index < 0:
        return true
    return _chess_attacked(board, king_index % 8, int(king_index / 8), not white)

func _chess_legal_moves(file: int, rank: int) -> Array:
    var piece := _chess_piece(file, rank)
    if piece == "." or _chess_is_white(piece) != chess_white_turn:
        return []
    var legal_moves: Array = []
    for target in _chess_pseudo(chess_board, file, rank):
        var copy := chess_board.duplicate()
        copy[target.y * 8 + target.x] = piece
        copy[rank * 8 + file] = "."
        if piece.to_lower() == "p" and (target.y == 0 or target.y == 7):
            copy[target.y * 8 + target.x] = "Q" if chess_white_turn else "q"
        if not _chess_in_check(copy, chess_white_turn):
            legal_moves.append(target)
    return legal_moves

func _chess_tap(file: int, rank: int) -> void:
    var piece := _chess_piece(file, rank)
    if chess_selected.x >= 0 and Vector2i(file, rank) in chess_legal_targets:
        var from := chess_selected
        var moving_piece := _chess_piece(from.x, from.y)
        chess_board[rank * 8 + file] = moving_piece
        chess_board[from.y * 8 + from.x] = "."
        if moving_piece.to_lower() == "p" and (rank == 0 or rank == 7):
            chess_board[rank * 8 + file] = "Q" if chess_white_turn else "q"
        chess_white_turn = not chess_white_turn
        chess_selected = Vector2i(-1, -1)
        chess_legal_targets.clear()
        _chess_update_status()
        queue_redraw()
        return
    if piece != "." and _chess_is_white(piece) == chess_white_turn:
        chess_selected = Vector2i(file, rank)
        chess_legal_targets = _chess_legal_moves(file, rank)
    else:
        chess_selected = Vector2i(-1, -1)
        chess_legal_targets.clear()
    queue_redraw()

func _chess_update_status() -> void:
    var side_name := "سفید" if chess_white_turn else "سیاه"
    var has_move := false
    for rank in range(8):
        for file in range(8):
            var p := _chess_piece(file, rank)
            if p != "." and _chess_is_white(p) == chess_white_turn and not _chess_legal_moves(file, rank).is_empty():
                has_move = true
                break
        if has_move:
            break
    if not has_move:
        chess_status = ("کیش‌ومات! " + ("سیاه" if chess_white_turn else "سفید") + " برنده شد") if _chess_in_check(chess_board, chess_white_turn) else "پات؛ بازی مساوی شد"
    elif _chess_in_check(chess_board, chess_white_turn):
        chess_status = "کیش! نوبت " + side_name
    else:
        chess_status = "نوبت " + side_name

func _tic_select_small_rect(size: Vector2) -> Rect2:
    var card_h := minf(196.0, size.y * 0.16)
    return Rect2(24.0, size.y * 0.30, size.x - 48.0, card_h)

func _tic_select_large_rect(size: Vector2) -> Rect2:
    var small_rect := _tic_select_small_rect(size)
    return Rect2(24.0, small_rect.end.y + 18.0, size.x - 48.0, small_rect.size.y)

func _draw_tic_select(size: Vector2) -> void:
    var small_rect := _tic_select_small_rect(size)
    var large_rect := _tic_select_large_rect(size)
    _draw_icon_button("⌂ خانه", Rect2(14, 14, 142, 54))
    _text("انتخاب اندازه دوز", Rect2(24, size.y * 0.12, size.x - 48, 62), 38, CREAM, HORIZONTAL_ALIGNMENT_CENTER)
    _text("قبل از شروع، صفحه بازی را انتخاب کن", Rect2(24, size.y * 0.22, size.x - 48, 44), 21, Color("#b7c8df"), HORIZONTAL_ALIGNMENT_CENTER)
    _panel(small_rect, Color("#263f60"), 24)
    _panel(large_rect, Color("#263f60"), 24)
    _text("دوز کوچک", Rect2(small_rect.position.x + 8, small_rect.position.y + 12, small_rect.size.x - 16, 44), 30, CREAM, HORIZONTAL_ALIGNMENT_CENTER)
    _text("۳ × ۳  |  ۳ مهره پشت سر هم", Rect2(small_rect.position.x + 8, small_rect.position.y + 66, small_rect.size.x - 16, 54), 25, GOLD, HORIZONTAL_ALIGNMENT_CENTER)
    _text("برای شروع لمس کن", Rect2(small_rect.position.x + 8, small_rect.position.y + 124, small_rect.size.x - 16, 38), 19, CREAM, HORIZONTAL_ALIGNMENT_CENTER)
    _text("دوز بزرگ", Rect2(large_rect.position.x + 8, large_rect.position.y + 12, large_rect.size.x - 16, 44), 30, CREAM, HORIZONTAL_ALIGNMENT_CENTER)
    _text("۵ × ۵  |  ۴ مهره پشت سر هم", Rect2(large_rect.position.x + 8, large_rect.position.y + 66, large_rect.size.x - 16, 54), 25, GOLD, HORIZONTAL_ALIGNMENT_CENTER)
    _text("برای شروع لمس کن", Rect2(large_rect.position.x + 8, large_rect.position.y + 124, large_rect.size.x - 16, 38), 19, CREAM, HORIZONTAL_ALIGNMENT_CENTER)
    _text("دو نفره، نوبتی روی یک گوشی", Rect2(24, large_rect.end.y + 18, size.x - 48, 48), 22, Color("#b7c8df"), HORIZONTAL_ALIGNMENT_CENTER)

func _start_tic(board_size: int) -> void:
    if NetworkManager.is_connected_to_room() and not NetworkManager.is_host():
        return
    tic_size = board_size
    tic_cells.clear()
    for i in range(board_size * board_size):
        tic_cells.append(0)
    tic_turn = 1
    tic_winner = 0
    tic_winning_cells.clear()
    screen = "tic"
    queue_redraw()
    call_deferred("_net_publish_state")

func _draw_tic(size: Vector2) -> void:
    _draw_icon_button("↩ برگشت", Rect2(14, 14, 154, 54))
    _text("دوز " + str(tic_size) + " × " + str(tic_size), Rect2(180, 22, size.x - 360, 48), 30, CREAM, HORIZONTAL_ALIGNMENT_CENTER)
    if tic_winner == 1:
        var winner_x_name := str(sf_network_names[network_tic_x_index]) if NetworkManager.is_connected_to_room() and sf_network_names.size() > network_tic_x_index else "بازیکن X"
        _text(winner_x_name + " برنده شد!", Rect2(24, 100, size.x - 48, 58), 30, GOLD, HORIZONTAL_ALIGNMENT_CENTER)
    elif tic_winner == 2:
        var winner_o_index := 1 - network_tic_x_index
        var winner_o_name := str(sf_network_names[winner_o_index]) if NetworkManager.is_connected_to_room() and sf_network_names.size() > winner_o_index else "بازیکن O"
        _text(winner_o_name + " برنده شد!", Rect2(24, 100, size.x - 48, 58), 30, GOLD, HORIZONTAL_ALIGNMENT_CENTER)
    elif tic_winner == 3:
        _text("بازی مساوی شد", Rect2(24, 100, size.x - 48, 58), 30, GOLD, HORIZONTAL_ALIGNMENT_CENTER)
    else:
        var tic_turn_index := network_tic_x_index if tic_turn == 1 else 1 - network_tic_x_index
        var tic_turn_name := str(sf_network_names[tic_turn_index]) if NetworkManager.is_connected_to_room() and sf_network_names.size() >= 2 else "بازیکن " + ("X" if tic_turn == 1 else "O")
        _text("نوبت " + tic_turn_name, Rect2(24, 100, size.x - 48, 58), 28, CREAM, HORIZONTAL_ALIGNMENT_CENTER)
    var board_top := minf(260.0, maxf(160.0, size.y * 0.20))
    var side := minf(size.x - 64.0, size.y - board_top - 150.0)
    side = maxf(180.0, side)
    tic_board_rect = Rect2((size.x - side) * 0.5, board_top, side, side)
    _panel(tic_board_rect.grow(9), Color("#263f60"), 16)
    var cell_w := side / float(tic_size)
    for row in range(tic_size):
        for col in range(tic_size):
            var rect := Rect2(tic_board_rect.position + Vector2(col, row) * cell_w, Vector2.ONE * cell_w)
            var cell_index := row * tic_size + col
            draw_rect(rect, Color("#1267ad") if cell_index in tic_winning_cells else (Color("#103b88") if (row + col) % 2 == 0 else Color("#081f62")), true)
            draw_rect(rect, Color("#35d9ff"), false, 2.5)
            draw_line(rect.position + Vector2(5, 5), rect.position + Vector2(rect.size.x - 5, 5), Color(1, 1, 1, 0.28), 1.0, true)
            var mark: int = tic_cells[cell_index]
            if mark == 1:
                var inset := cell_w * 0.25
                draw_line(rect.position + Vector2(inset, inset), rect.end - Vector2(inset, inset), Color("#ff4e83"), maxf(5.0, cell_w * 0.075), true)
                draw_line(Vector2(rect.end.x - inset, rect.position.y + inset), Vector2(rect.position.x + inset, rect.end.y - inset), Color("#ff4e83"), maxf(5.0, cell_w * 0.075), true)
            elif mark == 2:
                draw_arc(rect.get_center(), cell_w * 0.29, 0, TAU, 48, Color("#38e6ff"), maxf(5.0, cell_w * 0.075), true)
    var bottom_action := Rect2(90, size.y - 112.0, size.x - 180.0, 82.0)
    if tic_winner != 0:
        _panel(bottom_action, Color("#31506b"), 20)
        _draw_icon_button("↻ بازی دوباره", bottom_action, CREAM)
    else:
        _text("برای گذاشتن X یا O خانه‌ای خالی را لمس کن", Rect2(24, size.y - 88.0, size.x - 48.0, 54.0), 19, Color("#b7c8df"), HORIZONTAL_ALIGNMENT_CENTER)

func _tic_get_winning_cells(row: int, col: int, player: int) -> Array:
    var target := 3 if tic_size == 3 else 4
    var directions := [Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1), Vector2i(1, -1)]
    for direction in directions:
        var cells: Array = [row * tic_size + col]
        var before: Array = []
        var after: Array = []
        for sign in [-1, 1]:
            var r := row
            var c := col
            var collected: Array = []
            while true:
                r += direction.y * sign
                c += direction.x * sign
                if r < 0 or r >= tic_size or c < 0 or c >= tic_size:
                    break
                if tic_cells[r * tic_size + c] != player:
                    break
                collected.append(r * tic_size + c)
            if sign == -1:
                before = collected
            else:
                after = collected
        cells = before + cells + after
        if cells.size() >= target:
            return cells.slice(0, target)
    return [row * tic_size + col]

func _tic_has_won(row: int, col: int, player: int) -> bool:
    var target := 3 if tic_size == 3 else 4
    var directions := [Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1), Vector2i(1, -1)]
    for direction in directions:
        var count := 1
        for sign in [-1, 1]:
            var r := row
            var c := col
            while true:
                r += direction.y * sign
                c += direction.x * sign
                if r < 0 or r >= tic_size or c < 0 or c >= tic_size:
                    break
                if tic_cells[r * tic_size + c] != player:
                    break
                count += 1
        if count >= target:
            return true
    return false

func _draw_board_2d() -> void:
    _panel(board_rect.grow(5.0), Color("#704b35"), 18)
    draw_rect(board_rect, Color("#ead4ad"), true)

    # Four colored home quarters with inset ivory yards.
    var yard_origins := [
        Vector2i(0, 0), Vector2i(9, 0),
        Vector2i(9, 9), Vector2i(0, 9)
    ]
    for player in range(4):
        var origin: Vector2i = yard_origins[player]
        var yard := Rect2(board_rect.position + Vector2(origin) * cell_size, Vector2.ONE * cell_size * 6.0)
        draw_rect(yard, COLORS[player].darkened(0.12), true)
        draw_rect(yard, Color("#3a2b27"), false, 2.0)
        var inset := yard.grow(-cell_size * 0.78)
        draw_rect(inset, Color("#fff1d9"), true)
        draw_rect(inset, Color("#9c8060"), false, 2.0)

    # The 52 perimeter squares.
    for i in range(TRACK.size()):
        var coord: Vector2i = TRACK[i]
        var tile := _cell_rect(coord).grow(-1.0)
        var tile_color := Color("#fffaf0")
        for player in range(4):
            if i == STARTS[player]:
                tile_color = COLORS[player]
        draw_rect(tile, tile_color, true)
        draw_rect(tile, Color("#806e59"), false, 1.2)
        if i in SAFE_CELLS:
            draw_circle(tile.get_center(), cell_size * 0.105, Color("#d5a84f"))

    # Colored home lanes leading into the center.
    for player in range(4):
        for coord in HOME_LANES[player]:
            var lane_tile := _cell_rect(coord).grow(-1.0)
            draw_rect(lane_tile, COLORS[player].lightened(0.10), true)
            draw_rect(lane_tile, Color("#806e59"), false, 1.2)

    # Four triangular center pieces.
    _draw_center()

    # Small decorative markers in each home yard.
    for player in range(4):
        var slots := _home_slot_positions(player)
        for slot in slots:
            draw_circle(slot, cell_size * 0.35, Color("#d6c3a5"))
            draw_circle(slot, cell_size * 0.29, Color("#fff8e9"))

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
            elif step < TRACK_STEPS:
                center = _grid_center(TRACK[_route_index_for_step(player, step)])
            elif step < FINISH_STEP:
                center = _grid_center(HOME_LANES[player][step - TRACK_STEPS])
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
    if step == FINISH_STEP:
        return false
    if step == -1:
        return entering_pawn and dice_value == 0
    return dice_value > 0 and step + dice_value <= FINISH_STEP and _move_path_clear(player, pawn, dice_value)

func _text(value: String, rect: Rect2, size: int, color: Color, align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT, valign: VerticalAlignment = VERTICAL_ALIGNMENT_CENTER) -> void:
    var font: Font = ui_font if ui_font != null else ThemeDB.fallback_font
    var y := rect.position.y + (rect.size.y - size) * 0.5 + size
    var baseline := Vector2(rect.position.x, y)
    draw_string_outline(font, baseline, value, align, rect.size.x, size, 2, Color("#07111f"))
    draw_string(font, baseline, value, align, rect.size.x, size, color)

func _text_bold(value: String, rect: Rect2, size: int, color: Color, align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT) -> void:
    var font: Font = ui_bold_font if ui_bold_font != null else (ui_font if ui_font != null else ThemeDB.fallback_font)
    var y := rect.position.y + (rect.size.y - size) * 0.5 + size
    var baseline := Vector2(rect.position.x, y)
    draw_string_outline(font, baseline, value, align, rect.size.x, size, 2, Color("#07111f"))
    draw_string(font, baseline, value, align, rect.size.x, size, color)

func _panel(rect: Rect2, color: Color, radius: float) -> void:
    var style := StyleBoxFlat.new()
    style.bg_color = color
    style.set_corner_radius_all(int(radius))
    style.shadow_color = Color("#087bff", 0.42)
    style.shadow_size = 16
    style.shadow_offset = Vector2(0, 6)
    style.border_width_left = 2
    style.border_width_top = 2
    style.border_width_right = 2
    style.border_width_bottom = 2
    style.border_color = Color("#28cfff", 0.72)
    draw_style_box(style, rect)
    draw_line(rect.position + Vector2(radius, 2.0), rect.position + Vector2(rect.size.x - radius, 2.0), Color("#b9f4ff", 0.42), 1.8, true)

func _input(event: InputEvent) -> void:
    var point := Vector2.ZERO
    var pressed := false
    if event is InputEventScreenTouch and event.pressed:
        point = make_input_local(event).position
        pressed = true
    elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
        point = make_input_local(event).position
        pressed = true
    if not pressed or (screen == "ludo" and (moving or rolling)):
        return
    var size := get_viewport_rect().size
    if screen == "home":
        if point.y > size.y - 100.0:
            for i in range(3):
                if _home_footer_button_rect(i, size).has_point(point):
                    if i == 0:
                        screen = "help"
                    elif i == 1:
                        screen = "about"
                    else:
                        get_tree().quit()
                    queue_redraw()
                    return
        if point.y > size.y - 155.0 and point.y < size.y - 98.0:
            screen = "network"
            queue_redraw()
            return
    if screen == "help" or screen == "about":
        if Rect2(14, 14, 170, 60).has_point(point):
            screen = "home"
            queue_redraw()
        return
    if screen == "network":
        if point.y < 100 and point.x < 160:
            screen = "home"
            queue_redraw()
        return
    # Handle navigation before multiplayer turn checks.
    if screen == "ludo" and Rect2(14, 14, 142, 54).has_point(point):
        screen = "home"
        _load_ludo_board()
        queue_redraw()
        return
    if screen == "chess" and Rect2(14, 14, 154, 54).has_point(point):
        screen = "home"
        _load_ludo_board()
        queue_redraw()
        return
    if screen == "tic" and Rect2(14, 14, 178, 54).has_point(point):
        screen = "tic_select"
        queue_redraw()
        return
    if screen == "tic_select" and Rect2(14, 14, 154, 54).has_point(point):
        screen = "home"
        queue_redraw()
        return
    if NetworkManager.is_connected_to_room():
        if screen == "tic":
            var expected_tic_index := network_tic_x_index if tic_turn == 1 else 1 - network_tic_x_index
            if network_local_index != expected_tic_index:
                return
        if screen == "chess":
            var expected_chess_index := network_chess_white_index if chess_white_turn else 1 - network_chess_white_index
            if network_local_index != expected_chess_index:
                return
        if screen == "ludo" and not network_active_slots.is_empty() and network_local_index >= 0 and network_active_slots[network_local_index] != current_player:
            return
    if screen == "home":
        for i in range(4):
            var rect := _home_tile_rect(i, size)
            if rect.has_point(point):
                if i == 0:
                    screen = "ludo"
                    _new_game()
                elif i == 1:
                    screen = "tic_select"
                elif i == 2:
                    _start_chess()
                else:
                    _sf_open_setup()
                queue_redraw()
                return
    elif screen.begins_with("sf_"):
        _sf_handle_input(point, size)
        return
    elif screen == "tic_select":
        return
    elif screen == "chess":
        if point.y < 105 and point.x < 165:
            screen = "home"
            _load_ludo_board()
            queue_redraw()
            return
        if Rect2(size.x - 174.0, size.y - 158.0, 154.0, 48.0).has_point(point):
            _start_chess()
            return
        if chess_board_rect.has_point(point):
            return
    elif screen == "tic":
        if point.y < 95 and point.x < 150:
            screen = "tic_select"
            queue_redraw()
            return
        if tic_winner != 0 or tic_cells.count(0) == 0:
            if Rect2(90.0, size.y - 112.0, size.x - 180.0, 82.0).has_point(point):
                if not NetworkManager.is_connected_to_room() or NetworkManager.is_host():
                    _start_tic(tic_size)
            return
        if tic_board_rect.has_point(point):
            return
    else:
        if point.y < 65 and point.x < 130:
            screen = "home"
            _load_ludo_board()
            queue_redraw()
            return
        if NetworkManager.is_connected_to_room():
            for network_setting_index in range(3):
                if _ludo_player_control_rect(network_setting_index, size).has_point(point):
                    return
            if _ludo_option_rect(0, size).has_point(point) or _ludo_option_rect(1, size).has_point(point):
                return
        if _ludo_option_rect(0, size).has_point(point):
            blockades_enabled = not blockades_enabled
            queue_redraw()
            return
        if _ludo_option_rect(1, size).has_point(point):
            capture_bonus_enabled = not capture_bonus_enabled
            queue_redraw()
            return
        if die_rect.has_point(point):
            if dice_value == 0 and not six_choice_pending and not entering_pawn:
                _roll_dice()
            return
        if board_rect.has_point(point):
            var local_point := point - board_rect.position
            var board_center := board_rect.size * 0.5
            if dice_value == 0 and not six_choice_pending and local_point.distance_to(board_center) < cell_size * 1.15:
                _roll_dice()
                return
            if six_choice_pending:
                var home_pawn := _home_pawn_touched(point)
                if home_pawn >= 0:
                    six_choice_pending = false
                    _enter_new_pawn(current_player, home_pawn)
                    return
                var selected_pawn := _pawn_touched_any(point)
                if selected_pawn >= 0 and pawn_steps[current_player][selected_pawn] >= 0 and pawn_steps[current_player][selected_pawn] < FINISH_STEP:
                    six_choice_pending = false
                    bonus_move_pawn = selected_pawn
                    notice = "مهره انتخاب شد؛ تاس دوباره برای تعداد حرکت"
                    queue_redraw()
                    _roll_dice()
                else:
                    notice = "مهره خودت را لمس کن: مهره خانه برای ورود یا مهره مسیر برای حرکت"
                    queue_redraw()
                return
            if entering_pawn:
                var home_pawn := _home_pawn_touched(point)
                if home_pawn >= 0:
                    _enter_new_pawn(current_player, home_pawn)
                return
            if dice_value <= 0:
                return
            var pawn := _pawn_touched(point)
            if pawn >= 0:
                _move_pawn(current_player, pawn)
            else:
                notice = "یکی از مهره‌های روشن را لمس کن"
                queue_redraw()


func _sf_init() -> void:
    sf_layer = CanvasLayer.new()
    sf_layer.layer = 25
    add_child(sf_layer)
    sf_root = Control.new()
    sf_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    sf_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
    sf_layer.add_child(sf_root)
    for category in SF_CATEGORIES:
        sf_words[category] = SF_WORDS[category].duplicate()
    _sf_add_builtin_words()
    var words_config := ConfigFile.new()
    if words_config.load("user://sf_words.cfg") == OK:
        for category in SF_CATEGORIES:
            var saved: Array = words_config.get_value("words", category, [])
            for word in saved:
                if not sf_words[category].has(str(word)):
                    sf_words[category].append(str(word))
    for i in range(SF_CATEGORIES.size()):
        var field := LineEdit.new()
        field.placeholder_text = "اینجا بنویس..."
        field.alignment = HORIZONTAL_ALIGNMENT_RIGHT
        field.max_length = 28
        field.add_theme_font_size_override("font_size", 24)
        var style := StyleBoxFlat.new()
        style.bg_color = Color("#f7fbff")
        style.border_color = Color("#35d9ff")
        style.border_width_left = 2
        style.border_width_top = 2
        style.border_width_right = 2
        style.border_width_bottom = 3
        style.set_corner_radius_all(10)
        style.content_margin_left = 12
        style.content_margin_right = 12
        style.content_margin_top = 5
        style.content_margin_bottom = 5
        field.add_theme_stylebox_override("normal", style)
        field.add_theme_stylebox_override("focus", style)
        field.add_theme_color_override("font_color", Color("#26364a"))
        field.add_theme_color_override("font_placeholder_color", Color("#687d9b"))
        field.add_theme_color_override("caret_color", Color("#075bb4"))
        field.visible = false
        sf_root.add_child(field)
        sf_fields.append(field)
    sf_admin_password = LineEdit.new()
    sf_admin_password.placeholder_text = "رمز تولیدکننده"
    sf_admin_password.secret = true
    sf_admin_password.add_theme_font_size_override("font_size", 22)
    sf_admin_password.visible = false
    sf_root.add_child(sf_admin_password)
    sf_admin_password.text_submitted.connect(_sf_admin_login)
    sf_admin_category = OptionButton.new()
    sf_admin_category.add_theme_font_size_override("font_size", 20)
    for category in SF_CATEGORIES:
        sf_admin_category.add_item(category)
    sf_root.add_child(sf_admin_category)
    sf_admin_word = LineEdit.new()
    sf_admin_word.placeholder_text = "کلمه جدید را وارد کن"
    sf_admin_word.alignment = HORIZONTAL_ALIGNMENT_RIGHT
    sf_admin_word.add_theme_font_size_override("font_size", 20)
    sf_root.add_child(sf_admin_word)
    sf_admin_save = Button.new()
    sf_admin_save.text = "ذخیره واژه در بانک"
    sf_admin_save.add_theme_font_size_override("font_size", 19)
    sf_root.add_child(sf_admin_save)
    sf_admin_save.pressed.connect(_sf_add_word)
    _sf_sync_controls()

func _sf_sync_controls() -> void:
    if sf_root == null:
        return
    var size := get_viewport_rect().size
    var active := screen == "sf_entry"
    var top := 242.0
    var gap_y := 54.0
    for i in range(sf_fields.size()):
        var field := sf_fields[i]
        field.visible = active
        field.position = Vector2(170.0, top + i * gap_y)
        field.size = Vector2(maxf(190.0, size.x - 205.0), 44.0)
    sf_admin_password.visible = screen == "sf_admin_login" or screen == "sf_admin_setup"
    sf_admin_password.position = Vector2(48, 390)
    sf_admin_password.size = Vector2(size.x - 96, 64)
    var admin_active := screen == "sf_admin"
    sf_admin_category.visible = admin_active
    sf_admin_word.visible = admin_active
    sf_admin_save.visible = admin_active
    sf_admin_category.position = Vector2(62, 390)
    sf_admin_category.size = Vector2(size.x - 124, 58)
    sf_admin_word.position = Vector2(62, 475)
    sf_admin_word.size = Vector2(size.x - 124, 58)
    sf_admin_save.position = Vector2(62, 565)
    sf_admin_save.size = Vector2(size.x - 124, 64)

func _sf_open_setup() -> void:
    sf_selected_players = 2
    sf_notice = "تعداد بازیکنان را انتخاب کن"
    screen = "sf_setup"
    queue_redraw()

func _sf_begin_round() -> void:
    sf_players = sf_selected_players
    if NetworkManager.is_connected_to_room() and NetworkManager.is_host():
        sf_players = maxi(2, sf_network_names.size())
    sf_player_index = 0
    sf_letter = SF_LETTERS[randi_range(0, SF_LETTERS.size() - 1)]
    if NetworkManager.is_connected_to_room() and NetworkManager.is_host():
        NetworkManager.begin_sf_round(sf_letter)
    sf_answers.clear()
    sf_scores.clear()
    for p in range(sf_players):
        var row: Array = []
        for i in range(SF_CATEGORIES.size()):
            row.append("")
        sf_answers.append(row)
        sf_scores.append(0)
    sf_network_submitted = false
    sf_network_waiting = false
    for field in sf_fields:
        field.text = ""
        field.editable = true
    screen = "sf_entry"
    sf_notice = "بازیکن اول، جواب‌هایت را بنویس"
    queue_redraw()
    _sf_sync_controls()
    call_deferred("_net_publish_state")

func _sf_submit() -> void:
    if NetworkManager.is_connected_to_room():
        if sf_network_submitted:
            return
        var my_answers: Array = []
        for i in range(SF_CATEGORIES.size()):
            my_answers.append(sf_fields[i].text.strip_edges())
            sf_fields[i].editable = false
        sf_network_submitted = true
        sf_network_waiting = true
        NetworkManager.submit_sf_answers(my_answers, sf_letter)
        sf_notice = "برگه ثبت شد؛ منتظر پاسخ بقیه بازیکنان بمان"
        screen = "sf_wait"
    else:
        for i in range(SF_CATEGORIES.size()):
            sf_answers[sf_player_index][i] = sf_fields[i].text.strip_edges()
            sf_fields[i].text = ""
        sf_player_index += 1
        if sf_player_index < sf_players:
            sf_notice = "نوبت بازیکن " + str(sf_player_index + 1)
        else:
            _sf_score_round()
            screen = "sf_result"
            sf_notice = "برگه‌ها بررسی شدند"
    queue_redraw()
    _sf_sync_controls()

func _sf_add_builtin_words() -> void:
    var additions := {
        "اسم": ["آرزو","آزاده","آرمیتا","آرین","آرتین","آرش","آوا","آوین","آیلین","ابوالفضل","ابراهیم","اسماعیل","افشین","امید","ایلیا","ایمان","بابک","بهنام","بهنوش","بیتا","پرستو","پریسا","پریا","پدرام","پژمان","پونه","پوریا","پیمان","ترنم","ثریا","جابر","جاوید","چیا","حبیب","حدیث","حورا","خدیجه","دلارام","دینا","رادین","رامتین","رامین","ریحانه","روژان","روژین","رویا","رها","زهره","زیبا","ساغر","سامان","سپهر","سپیده","سحر","سودابه","سوگل","سیاوش","شایان","شهرزاد","شیما","شیرین","طناز","عادل","عرفان","فرزانه","فرزاد","فرناز","فرنوش","فریبا","کاوه","کتایون","کیانا","کیارش","مانا","مانی","مهراد","مهسا","مهتاب","مهرداد","مهرناز","مونا","نادر","نسترن","نگار","نیکا","هومن","هلیا","یگانه"],
        "فامیل": ["آزاد","آزادی","آقایی","ابوترابی","اخوان","ارجمند","اردکانی","اسماعیلی","افشار","اکبری","الهی","انصاری","ایزدی","بابایی","بختیاری","بدری","برزگر","برومند","بهزادی","بیات","پاکزاد","پارسی","پارسامنش","پناهی","پهلوان","پورحسین","پورعلی","تاجیک","ترابی","توکلی","ثابتی","جاهد","جوانمرد","جهانگیری","چاووشی","حاجی‌زاده","حکیمی","خسروی","دانش","درگاهی","دهقان","ذاکری","راد","رستمی","رسولی","رضوانی","رفیعی","رنجبر","روحانی","زاهدی","زرین","زارعی","سبحانی","سجادی","سلیمانی","شادمان","شاکری","شاهی","شمس","شیخی","صفری","طباطبایی","عابدی","عزیزی","عقیلی","غفاری","فدایی","فلاح","قنبری","کاشانی","کریمیان","کمالی","گلپایگانی","محمدزاده","محمودی","مدنی","میرزایی","مهدوی","نعمتی","نیکنام","هادیان","یوسفی"],
        "شهر": ["آستارا","آشتیان","آق‌قلا","ابرکوه","ابهر","ازنا","استهبان","اسلامشهر","اشتهارد","اهر","ایذه","بابلسر","بانه","بجنورد","بردسکن","بروجن","بم","بهبهان","بوکان","پاکدشت","پردیس","پارس‌آباد","پلدختر","تاکستان","تربت‌حیدریه","تفرش","تکاب","جهرم","چابهار","چالوس","خرمشهر","خمین","دامغان","درگز","دزفول","دماوند","رامسر","رفسنجان","رودسر","زرند","سقز","سلماس","شوش","شوشتر","طبس","فومن","فردوس","فیروزآباد","قائم‌شهر","کازرون","گنبدکاووس","گناباد","لار","لنگرود","ماکو","مراغه","مرند","ملایر","مهاباد","میانه","میناب","ورامین","اردکان","بندرلنگه","بندرترکمن","کنگان","کاشمر"],
        "کشور": ["آلبانی","آنگولا","اتریش","اتیوپی","اردن","ارمنستان","اریتره","اسپانیا","استرالیا","استونی","اسلواکی","اسلوونی","السالوادور","اوگاندا","اوکراین","اروگوئه","اکوادور","ایسلند","باربادوس","باهاما","بحرین","بنگلادش","بنین","بوتان","بوتسوانا","بورکینافاسو","بوروندی","بولیوی","بوسنی","پاپوا گینه نو","پاراگوئه","پرو","تایلند","تاجیکستان","تانزانیا","ترکمنستان","جامائیکا","جیبوتی","چاد","دومینیکا","رومانی","زامبیا","زیمبابوه","سنگال","سریلانکا","سودان","سوریه","سومالی","سیرالئون","صربستان","عربستان","غنا","گامبیا","گرنادا","گواتمالا","گویان","لائوس","لیبی","لیتوانی","مالزی","مالدیو","مالی","مالت","مراکش","مکزیک","مغولستان","نپال","نیجر","نیجریه","نیوزیلند","هلند","ونزوئلا"],
        "غذا": ["آش رشته","آش دوغ","آش شله‌قلمکار","آش انار","آش جو","آب‌دوغ‌خیار","آلو اسفناج","باقلا قاتق","باقالی‌پلو با ماهیچه","بستنی","بیسکویت","بامیه","باقلوا","بُزقرمه","پلو مخلوط","پوره سیب‌زمینی","پاناکوتا","پیده","پیراشکی","تاس‌کباب","ته‌چین مرغ","تیرامیسو","جوجه ترش","جغوربغور","خوراک لوبیا","خورش بادمجان","خورش کرفس","خورش بامیه","خورش آلو","خورش خلال","دیزی","دوپیازه","رشته‌پلو","رولت","زولبیا","زرشک‌پلو با مرغ","سوهان","سمبوسه","سوپ جو","سوپ شیر","شیر برنج","شله‌زرد","قلیه ماهی","قیمه نثار","کوفته تبریزی","کوفته برنجی","کشک بادمجان","کتلت","کباب برگ","کباب تابه‌ای","کباب ترش","کلم‌پلو","لازانیا","لوبیا چیتی","ماش‌پلو","ماهی شکم‌پر","مرغ شکم‌پر","نان بربری","نان سنگک","نان لواش","نخودآب","حلوای هویج","حلوا ارده","یخ در بهشت"],
        "شغل": ["آبدارچی","آمارگر","آهنگساز","آینده‌پژوه","اپراتور","استاد دانشگاه","استادکار","افسر","الکتریسین","امدادگر","انباردار","باربر","بازرس","بازاریاب","بازی‌ساز","بنا","بیمه‌گر","بوم‌شناس","پالایشگر","پژوهشگر","پزشکیار","پیک","تدوینگر","تراشکار","تکنسین","تولیدکننده","جوشکار","جواهرساز","چرم‌دوز","حروف‌چین","حسابرس","خلبان","خوشنویس","دندانپزشک","داروساز","دامدار","دریانورد","راهنمای گردشگری","روانشناس","زنبوردار","زمین‌شناس","زیست‌شناس","ساعت‌ساز","سردبیر","سرآشپز","سفالگر","شیشه‌گر","صندوقدار","طلافروش","طراح لباس","عینک‌ساز","غواص","فیزیوتراپیست","فیلمبردار","فیلم‌ساز","کارگردان","کتابدار","مترجم","مکانیک","مهماندار","ناشر","نظامی","نویسنده","هواشناس","ویراستار","برقکار","مدیر","مدرس"],
        "میوه": ["آووکادو","آلوچه","آلو سیاه","آلو زرد","انگور","انگور فرنگی","بالنگ","پاپایا","پرتقال خونی","پرتقال تامسون","پوملو","تمرهندی","خرما","دراگون‌فروت","دوریان","زیتون","سنجد","شاتوت","شلیل انجیری","فیسالیس","کامکوات","کاکتوس‌فروت","گوجه سبز","گواوا","لیموترش","لیموشیرین","نارنج","نکتارین","هلو","هلو انجیری","بلوبری","تمشک سیاه","توت سفید","توت قرمز","آناناس","چیکو","رامبوتان","لیچی","منگوستین"],
        "اشیا": ["آب‌پاش","آبکش","آبمیوه‌گیری","آچارفرانسه","آفتابه","اتود","اجاق","اسکوتر","اسکنر","اسپیکر","استکان","اسفنج","اره‌برقی","بخاری","پارچ","پاوربانک","پرده","پرگار","پریز","پنس","پمپ","پونز","ترازو","تلفن همراه","تخته‌پاک‌کن","جاروبرقی","جعبه","چراغ","چراغ‌قوه","چرخ‌خیاطی","چسب","چنگال","خردکن","دریل","دستبند","دماسنج","دوربین","رنده","زودپز","سشوار","سنجاق","سه‌پایه","شارژر","شمع","ظرف","فندک","فلاسک","قابلمه","قفل","قندان","کابل","کاغذ","کیبورد","گلدان","گیره","مخلوط‌کن","میکروفون","ناخن‌گیر","هندزفری"],
        "پوشاک": ["آفتابگیر","اسلیپر","اورال","بافت","بافتنی","پاپیون","پانچو","پیش‌بند","تنبان","جلیقه","جوراب‌شلواری","دستکش","دستمال گردن","دوبنده","رکابی","روبدوشامبر","روپوش پزشکی","ساق‌بند","ساق‌دست","سویشرت","شال","شلوارک","شنل","صندل","عینک آفتابی","قبا","کفش ورزشی","کلاه‌گیس","کراوات","گرمکن","گوش‌گیر","لباس خواب","لباس شنا","مانتو کتی","مچ‌بند","نقاب","نیم‌تنه","هودی","یقه اسکی"],
        "اعضای بدن": ["آرواره","ابرو","استخوان","انگشت","انگشت پا","بند انگشت","پلک","پستان","پرده گوش","تالاموس","تاندون","تار صوتی","تیموس","جمجمه","حفره بینی","حنجره","خون","دنده","روده","ریه","ساعد","سیاهرگ","شبکیه","شریان","طحال","عصب","عضله","غضروف","فک پایین","فک بالا","قرنیه","کاسه چشم","کف پا","کف دست","کشکک","گلو","لوزالمعده","مغز","مفصل","نای","نایژه","پوست","مری","مهره","مچ پا","مچ دست"],
        "گل": ["آلاله","آنتوریوم","آمارانتوس","آماریلیس","آویشن","ارمریا","استرلیتزیا","اسطوخودوس","اقحوان","بگونیا","بومادران","پیچ امین‌الدوله","پیچک","پتونیا","پرنده بهشتی","پنیرک","تاج‌الملوک","جعفری زینتی","رز مینیاتوری","رز هلندی","رعنا زیبا","رزماری","زنبق","ساعتی","سوسن چلچراغ","شمعدانی","فریزیا","فلوکس","قرنفل","کاملیا","کالانکوئه","گل ابری","گل آهار","گل اطلسی","گل ادریسی","گل ختمی","گل کاغذی","گل کوکب","گل میخک","گل ناز","گل همیشه‌بهار","گلایل","لاله واژگون","مارگریت","مینا چمنی","نسترن","نیلوفر آبی"]
    }
    for category in SF_CATEGORIES:
        for word in additions[category]:
            var key := _sf_normalize(word)
            var found := false
            for existing in sf_words[category]:
                if _sf_normalize(str(existing)) == key:
                    found = true
                    break
            if not found:
                sf_words[category].append(word)

func _sf_normalize(value: String) -> String:
    var normalized := value.strip_edges().to_lower()
    normalized = normalized.replace("ي", "ی").replace("ى", "ی").replace("ك", "ک")
    normalized = normalized.replace("ۀ", "ه").replace("ة", "ه").replace("ؤ", "و")
    normalized = normalized.replace("أ", "ا").replace("إ", "ا").replace("ٱ", "ا")
    normalized = normalized.replace("‌", "").replace("ـ", "").replace(" ", "")
    normalized = normalized.replace(".", "").replace("،", "").replace(",", "").replace("!", "").replace("؟", "").replace("?", "")
    return normalized

func _sf_valid(index: int, value: String) -> bool:
    if index < 0 or index >= SF_CATEGORIES.size():
        return false
    var word := _sf_normalize(value)
    var letter := _sf_normalize(sf_letter)
    if word.is_empty() or letter.is_empty() or not word.begins_with(letter):
        return false
    var category_words: Array = sf_words.get(SF_CATEGORIES[index], [])
    for known in category_words:
        if _sf_normalize(str(known)) == word:
            return true
    return false

func _sf_score_round() -> void:
    sf_scores.resize(sf_players)
    for p in range(sf_players):
        sf_scores[p] = 0
    for ci in range(SF_CATEGORIES.size()):
        var counts: Dictionary = {}
        var valid_players: Array[int] = []
        var normalized_answers: Dictionary = {}
        for p in range(sf_players):
            if p >= sf_answers.size() or ci >= sf_answers[p].size():
                continue
            var answer := str(sf_answers[p][ci])
            if _sf_valid(ci, answer):
                var key := _sf_normalize(answer)
                normalized_answers[p] = key
                counts[key] = int(counts.get(key, 0)) + 1
                valid_players.append(p)
        for p in valid_players:
            var key := str(normalized_answers[p])
            var points := 0
            if valid_players.size() == 1:
                points = 20
            elif int(counts.get(key, 0)) > 1:
                points = 5
            else:
                points = 10
            sf_scores[p] += points

func _sf_admin_login(value: String) -> void:
    if value.sha256_text() == SF_ADMIN_HASH:
        screen = "sf_admin"
        sf_notice = "ورود موفق"
    else:
        sf_notice = "رمز اشتباه است"
    sf_admin_password.clear()
    queue_redraw()
    _sf_sync_controls()


func _sf_word_count() -> int:
    var total := 0
    for category in SF_CATEGORIES:
        total += sf_words[category].size()
    return total

func _sf_add_word() -> void:
    var word := sf_admin_word.text.strip_edges()
    if word.is_empty():
        sf_notice = "اول یک واژه وارد کن"
    else:
        var category: String = str(SF_CATEGORIES[sf_admin_category.selected])
        var normalized := _sf_normalize(word)
        var exists := false
        for known in sf_words[category]:
            if _sf_normalize(str(known)) == normalized:
                exists = true
                break
        if exists:
            sf_notice = "این واژه از قبل در بانک هست"
        else:
            sf_words[category].append(word)
            var config := ConfigFile.new()
            for key in SF_CATEGORIES:
                var custom: Array = []
                for item in sf_words[key]:
                    if not SF_WORDS[key].has(item):
                        custom.append(item)
                config.set_value("words", key, custom)
            var save_error := config.save("user://sf_words.cfg")
            sf_notice = "واژه به بانک اضافه شد" if save_error == OK else "ذخیره واژه ناموفق بود"
            sf_admin_word.clear()
    queue_redraw()

func _draw_sf(size: Vector2) -> void:
    draw_rect(Rect2(Vector2.ZERO, size), Color("#050b35"))
    draw_circle(Vector2(size.x * 0.9, size.y * 0.12), size.x * 0.5, Color("#10378c", 0.55))
    _draw_icon_button("⌂ خانه", Rect2(14, 14, 142, 54))
    var paper := Rect2(22, 86, size.x - 44, size.y - 120)
    _panel(paper, Color("#0a286d"), 24)
    draw_rect(Rect2(paper.position + Vector2(0, 4), Vector2(paper.size.x, 3)), Color("#27cfff", 0.65))
    for y in range(190, int(size.y - 65), 52):
        draw_line(Vector2(42, y), Vector2(size.x - 42, y), Color("#2464b9", 0.42), 1.2)
    draw_line(Vector2(57, 110), Vector2(57, size.y - 48), Color("#27dfff", 0.65), 2.0)
    _text_bold("اسم‌فامیل", Rect2(78, 105, size.x - 150, 48), 28, CREAM, HORIZONTAL_ALIGNMENT_CENTER)
    if screen == "sf_setup":
        _text("تعداد بازیکنان (۲ تا ۱۰ نفر)", Rect2(70, 235, size.x - 140, 55), 25, Color("#f4f8ff"), HORIZONTAL_ALIGNMENT_CENTER)
        for i in range(9):
            var r := Rect2(34 + (i % 3) * ((size.x - 68) / 3.0), 330 + (i / 3) * 62, (size.x - 82) / 3.0, 54)
            _panel(r, Color("#123e91"), 8)
            _text(str(i + 2) + " نفر", r, 20, Color("#f4f8ff"), HORIZONTAL_ALIGNMENT_CENTER)
            if sf_selected_players == i + 2:
                draw_rect(r, Color("#26dfff"), false, 3)
        _panel(Rect2(70, 535, size.x - 140, 64), Color("#075bb4"), 8)
        _text("▶ شروع بازی", Rect2(70, 535, size.x - 140, 64), 24, Color("#effaff"), HORIZONTAL_ALIGNMENT_CENTER)
        _panel(Rect2(70, 620, size.x - 140, 64), Color("#123e91"), 8)
        _text("ورود تولیدکننده", Rect2(70, 620, size.x - 140, 64), 21, Color("#f4f8ff"), HORIZONTAL_ALIGNMENT_CENTER)
    elif screen == "sf_entry":
        var sf_current_name := NetworkManager.local_player_name if NetworkManager.is_connected_to_room() else "بازیکن " + str(sf_player_index + 1)
        _text("حرف: " + sf_letter + "     " + sf_current_name, Rect2(75, 165, size.x - 125, 48), 23, Color("#42e2ff"), HORIZONTAL_ALIGNMENT_CENTER)
        for i in range(SF_CATEGORIES.size()):
            var y := 242.0 + i * 54.0
            _text_bold(SF_CATEGORIES[i], Rect2(38.0, y, 118.0, 44.0), 22, Color("#f5f8ff"), HORIZONTAL_ALIGNMENT_RIGHT)
        _panel(Rect2(70, 850, size.x - 140, 62), Color("#075bb4"), 8)
        _text("✓ ثبت برگه و تحویل نوبت", Rect2(70, 850, size.x - 140, 62), 19, Color("#effaff"), HORIZONTAL_ALIGNMENT_CENTER)
    elif screen == "sf_admin_login" or screen == "sf_admin_setup":
        _text("بخش تولیدکننده", Rect2(70, 230, size.x - 140, 60), 26, Color("#f4f8ff"), HORIZONTAL_ALIGNMENT_CENTER)
        _text("رمز ورود بخش مدیریت را وارد کن.", Rect2(65, 300, size.x - 130, 75), 17, Color("#b8d7ff"), HORIZONTAL_ALIGNMENT_CENTER)
    elif screen == "sf_admin":
        _text("مدیریت بانک واژه", Rect2(70, 240, size.x - 140, 60), 25, Color("#f4f8ff"), HORIZONTAL_ALIGNMENT_CENTER)
        _text("دسته را انتخاب کن و واژه تازه را اضافه کن.", Rect2(65, 315, size.x - 130, 55), 17, Color("#b8d7ff"), HORIZONTAL_ALIGNMENT_CENTER)
        _text("واژه‌های ثبت‌شده: " + str(_sf_word_count()), Rect2(65, 660, size.x - 130, 48), 17, Color("#b8d7ff"), HORIZONTAL_ALIGNMENT_CENTER)
    elif screen == "sf_wait":
        _text("پاسخ شما ثبت شد", Rect2(70, 300, size.x - 140, 70), 28, Color("#f4f8ff"), HORIZONTAL_ALIGNMENT_CENTER)
        _text("تا ثبت پاسخ همه بازیکنان صبر کن.", Rect2(70, 390, size.x - 140, 70), 21, Color("#b8d7ff"), HORIZONTAL_ALIGNMENT_CENTER)
    elif screen == "sf_result":
        _text("نتیجه برگه‌ها", Rect2(70, 205, size.x - 140, 60), 27, Color("#f4f8ff"), HORIZONTAL_ALIGNMENT_CENTER)
        var result_row_height := minf(82.0, (size.y - 430.0) / float(maxi(1, sf_players)))
        for p in range(sf_players):
            var y := 280.0 + p * result_row_height
            var result_name := str(sf_network_names[p]) if NetworkManager.is_connected_to_room() and p < sf_network_names.size() else "بازیکن " + str(p + 1)
            _text(result_name + " : " + str(sf_scores[p]) + " امتیاز", Rect2(80, y, size.x - 160, result_row_height - 4.0), 20, Color("#f4f8ff"), HORIZONTAL_ALIGNMENT_CENTER)
        var next_round_rect := Rect2(70, size.y - 105.0, size.x - 140, 64)
        _panel(next_round_rect, Color("#075bb4"), 8)
        _text("↻ دور بعد", next_round_rect, 24, Color("#effaff"), HORIZONTAL_ALIGNMENT_CENTER)
    _text(sf_notice, Rect2(40, size.y - 78, size.x - 80, 48), 16, Color("#fff4df"), HORIZONTAL_ALIGNMENT_CENTER)

func _sf_handle_input(point: Vector2, size: Vector2) -> void:
    if point.y < 75 and point.x < 145:
        screen = "home"
        queue_redraw()
        return
    if screen == "sf_setup":
        if NetworkManager.is_connected_to_room() and not NetworkManager.is_host():
            sf_notice = "میزبان باید دور را آغاز کند"
            queue_redraw()
            return
        for i in range(9):
            var r := Rect2(34 + (i % 3) * ((size.x - 68) / 3.0), 330 + (i / 3) * 62, (size.x - 82) / 3.0, 54)
            if r.has_point(point):
                sf_selected_players = i + 2
                queue_redraw()
                return
        if Rect2(70, 535, size.x - 140, 64).has_point(point):
            _sf_begin_round()
        elif Rect2(70, 620, size.x - 140, 64).has_point(point):
            var config := ConfigFile.new()
            config.load("user://sf_admin.cfg")
            screen = "sf_admin_login"
            sf_notice = ""
            queue_redraw()
            _sf_sync_controls()
    elif screen == "sf_entry":
        if Rect2(70, 850, size.x - 140, 62).has_point(point):
            _sf_submit()
    elif screen == "sf_admin_login" or screen == "sf_admin_setup":
        sf_admin_password.grab_focus()
    elif screen == "sf_result":
        if Rect2(70, size.y - 105.0, size.x - 140, 64).has_point(point):
            if not NetworkManager.is_connected_to_room() or NetworkManager.is_host():
                _sf_begin_round()
    elif screen == "sf_admin":
        pass

func _pawn_touched_any(point: Vector2) -> int:
    var best := -1
    var best_distance := cell_size * 1.5
    for pawn in range(4):
        var step: int = pawn_steps[current_player][pawn]
        if step < 0 or step >= FINISH_STEP:
            continue
        var projected: Vector2 = board_3d.get_pawn_screen_position(current_player, pawn) if board_3d != null else Vector2.ZERO
        var center: Vector2
        if board_3d != null and board_viewport != null:
            center = board_rect.position + Vector2(projected.x / 720.0 * board_rect.size.x, projected.y / 720.0 * board_rect.size.y)
        elif step < TRACK_STEPS:
            center = _grid_center(TRACK[_route_index_for_step(current_player, step)])
        else:
            center = _grid_center(HOME_LANES[current_player][step - TRACK_STEPS])
        var distance := center.distance_to(point)
        if distance < best_distance:
            best_distance = distance
            best = pawn
    return best

func _home_pawn_touched(point: Vector2) -> int:
    var best := -1
    var best_distance := cell_size * 1.55
    var slots := _home_slot_positions(current_player)
    for pawn in range(4):
        if pawn_steps[current_player][pawn] != -1:
            continue
        var center: Vector2 = slots[pawn]
        if board_3d != null and board_viewport != null:
            var projected: Vector2 = board_3d.get_pawn_screen_position(current_player, pawn)
            center = board_rect.position + Vector2(projected.x / 720.0 * board_rect.size.x, projected.y / 720.0 * board_rect.size.y)
        var distance := center.distance_to(point)
        if distance < best_distance:
            best_distance = distance
            best = pawn
    return best

func _enter_new_pawn(player: int, pawn: int) -> void:
    if pawn_steps[player][pawn] != -1:
        return
    pawn_steps[player][pawn] = 0
    entering_pawn = false
    entry_roll_available = false
    _play_sfx(390.0, 0.18)
    notice = "مهره وارد خانه شروع شد؛ نوبت اضافه داری، دوباره تاس بنداز"
    queue_redraw()
    call_deferred("_net_publish_state")

func _pawn_touched(point: Vector2) -> int:
    var best := -1
    var best_distance := cell_size * 1.35
    for pawn in range(4):
        if not _is_movable(current_player, pawn):
            continue
        var center: Vector2
        if board_3d != null and board_viewport != null:
            var projected: Vector2 = board_3d.get_pawn_screen_position(current_player, pawn)
            center = board_rect.position + Vector2(projected.x / 720.0 * board_rect.size.x, projected.y / 720.0 * board_rect.size.y)
        else:
            var step: int = pawn_steps[current_player][pawn]
            if step == -1:
                center = _home_slot_positions(current_player)[pawn]
            elif step < TRACK_STEPS:
                center = _grid_center(TRACK[_route_index_for_step(current_player, step)])
            elif step < FINISH_STEP:
                center = _grid_center(HOME_LANES[current_player][step - TRACK_STEPS])
            else:
                continue
        var distance := center.distance_to(point)
        if distance < best_distance:
            best_distance = distance
            best = pawn
    return best

func _roll_dice() -> void:
    rolling = true
    if board_3d != null:
        board_3d.animate_dice_roll()
    for i in range(9):
        dice_value = randi_range(1, 6)
        _play_sfx(220.0 + float(i % 3) * 55.0, 0.045)
        queue_redraw()
        await get_tree().create_timer(0.075).timeout
    dice_value = randi_range(1, 6)
    if board_3d != null:
        board_3d.set_dice_value(dice_value)
    _play_sfx(520.0 + float(dice_value) * 85.0, 0.28)
    rolling = false
    call_deferred("_net_publish_state")
    if bonus_move_pawn >= 0:
        var chosen_pawn := bonus_move_pawn
        bonus_move_pawn = -1
        if _is_movable(current_player, chosen_pawn):
            await _move_pawn(current_player, chosen_pawn)
        else:
            dice_value = 0
            notice = "این مهره با این عدد قابل حرکت نیست؛ نوبت بعدی"
            _finish_turn(false, 0)
        call_deferred("_net_publish_state")
        return
    if dice_value == 6:
        entry_roll_available = true
        six_choice_pending = true
        entering_pawn = false
        notice = "شش آمد! مهره موردنظرت را لمس کن."
        dice_value = 0
        queue_redraw()
        call_deferred("_net_publish_state")
        return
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
        call_deferred("_net_publish_state")

func _move_pawn(player: int, pawn: int) -> void:
    if not _is_movable(player, pawn):
        return
    moving = true
    var rolled_value := dice_value
    for i in range(rolled_value):
        pawn_steps[player][pawn] += 1
        _play_sfx(300.0 + float((pawn_steps[player][pawn] % 4) * 35), 0.045)
        queue_redraw()
        await get_tree().create_timer(0.12).timeout
    var captured_count := _capture_if_needed(player, pawn)
    entry_roll_available = false
    var won := true
    for step in pawn_steps[player]:
        if step < FINISH_STEP:
            won = false
    dice_value = 0
    moving = false
    if won:
        notice = "بازیکن " + PLAYER_NAMES[player] + " برنده شد!"
        queue_redraw()
        call_deferred("_net_publish_state")
        return
    _finish_turn(true, rolled_value, captured_count > 0)
    call_deferred("_net_publish_state")

func _capture_if_needed(player: int, pawn: int) -> int:
    var step: int = pawn_steps[player][pawn]
    if step < 0 or step >= TRACK_STEPS:
        return 0
    var landing: int = _route_index_for_step(player, step)
    if landing in SAFE_CELLS:
        return 0
    var captured := 0
    for other in range(4):
        if other == player:
            continue
        for other_pawn in range(4):
            var other_step: int = pawn_steps[other][other_pawn]
            if other_step >= 0 and other_step < TRACK_STEPS:
                var other_landing: int = _route_index_for_step(other, other_step)
                if other_landing == landing:
                    pawn_steps[other][other_pawn] = -1
                    captured += 1
    if captured > 0:
        _play_sfx(165.0, 0.22)
        notice = "مهره حریف به خانه خودش برگشت!"
    return captured

func _finish_turn(moved: bool, rolled_value: int, captured: bool = false) -> void:
    if rolled_value == 6:
        notice = "شش آوردی؛ دوباره تاس بنداز!"
    elif capture_bonus_enabled and captured:
        notice = "مهره حریف را زدی؛ نوبت اضافه داری!"
    else:
        current_player = _next_player(current_player)
        notice = "نوبت " + PLAYER_NAMES[current_player] + "؛ تاس را لمس کن"
    entry_roll_available = false
    dice_value = 0
    queue_redraw()
    call_deferred("_net_publish_state")
