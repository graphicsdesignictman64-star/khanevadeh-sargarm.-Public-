extends Node

signal status_changed(message: String)
signal peer_joined(peer_id: int)
signal peer_left(peer_id: int)
signal game_state_received(state: Dictionary)
signal rooms_updated(rooms: Array)
signal lobby_updated(lobby: Dictionary)
signal sf_submissions_ready(answers: Array)

const DEFAULT_PORT := 24567
const DISCOVERY_PORT := 24568
const MAX_PLAYERS := 10
const DISCOVERY_INTERVAL := 2.0

var peer: ENetMultiplayerPeer
var room_open := false
var last_state: Dictionary = {}
var connection_status := "آفلاین"
var room_name := "اتاق خانواده"
var discovery_socket: PacketPeerUDP
var probe_socket: PacketPeerUDP
var discovered_rooms: Array = []
var discovery_elapsed := 0.0
var discovery_active := false
var local_player_name := "بازیکن"
var selected_game := ""
var player_order: Array[int] = []
var player_profiles: Dictionary = {}
var selected_colors: Dictionary = {}
var color_turn_index := 0
var sf_submissions: Dictionary = {}
var sf_round_locked := false

func _ready() -> void:
    multiplayer.peer_connected.connect(_on_peer_connected)
    multiplayer.peer_disconnected.connect(_on_peer_disconnected)
    multiplayer.connected_to_server.connect(_on_connected)
    multiplayer.connection_failed.connect(_on_connection_failed)
    multiplayer.server_disconnected.connect(_on_server_disconnected)

func _process(delta: float) -> void:
    if room_open and discovery_socket != null:
        while discovery_socket.get_available_packet_count() > 0:
            var packet := discovery_socket.get_packet().get_string_from_utf8()
            var sender_ip := discovery_socket.get_packet_ip()
            var sender_port := discovery_socket.get_packet_port()
            if packet == "FAMILY_FUN_DISCOVER":
                var reply := JSON.stringify({"type":"FAMILY_FUN_ROOM","name":room_name,"port":DEFAULT_PORT,"players":multiplayer.get_peers().size() + 1})
                discovery_socket.set_dest_address(sender_ip, sender_port)
                discovery_socket.put_packet(reply.to_utf8_buffer())
    if discovery_active and probe_socket != null:
        while probe_socket.get_available_packet_count() > 0:
            var packet := probe_socket.get_packet().get_string_from_utf8()
            var parsed: Variant = JSON.parse_string(packet)
            if parsed is Dictionary and str(parsed.get("type", "")) == "FAMILY_FUN_ROOM":
                var address := probe_socket.get_packet_ip()
                var found := false
                for i in range(discovered_rooms.size()):
                    if str(discovered_rooms[i].get("address", "")) == address:
                        discovered_rooms[i] = {"name":str(parsed.get("name","اتاق خانواده")),"address":address,"port":int(parsed.get("port",DEFAULT_PORT)),"players":int(parsed.get("players",1))}
                        found = true
                        break
                if not found:
                    discovered_rooms.append({"name":str(parsed.get("name","اتاق خانواده")),"address":address,"port":int(parsed.get("port",DEFAULT_PORT)),"players":int(parsed.get("players",1))})
                rooms_updated.emit(discovered_rooms.duplicate(true))
        discovery_elapsed += delta
        if discovery_elapsed >= DISCOVERY_INTERVAL:
            discovery_elapsed = 0.0
            _send_discovery_probe()

func host_room(port: int = DEFAULT_PORT) -> Error:
    close_room()
    peer = ENetMultiplayerPeer.new()
    var error := peer.create_server(port, MAX_PLAYERS - 1)
    if error != OK:
        peer = null
        _set_status("ساخت اتاق ناموفق بود: " + error_string(error))
        return error
    multiplayer.multiplayer_peer = peer
    room_open = true
    local_player_name = _load_player_name()
    player_order = [1]
    player_profiles = {1: {"name": "میزبان" if local_player_name == "بازیکن" else local_player_name}}
    selected_colors.clear()
    selected_game = ""
    color_turn_index = 0
    sf_submissions.clear()
    sf_round_locked = false
    discovery_socket = PacketPeerUDP.new()
    var discovery_error := discovery_socket.bind(DISCOVERY_PORT, "*")
    if discovery_error != OK:
        discovery_socket = null
        _set_status("اتاق ساخته شد؛ اما پیدا کردن خودکار اتاق در این شبکه فعال نشد")
    else:
        _set_status("اتاق «" + room_name + "» ساخته شد و آماده اتصال است")
    return OK

func join_room(address: String, port: int = DEFAULT_PORT) -> Error:
    close_room()
    if address.strip_edges().is_empty():
        _set_status("یک اتاق را از فهرست انتخاب کن")
        return ERR_INVALID_PARAMETER
    peer = ENetMultiplayerPeer.new()
    var error := peer.create_client(address.strip_edges(), port)
    if error != OK:
        peer = null
        _set_status("اتصال ساخته نشد: " + error_string(error))
        return error
    multiplayer.multiplayer_peer = peer
    _set_status("در حال اتصال به اتاق…")
    return OK

func start_discovery() -> void:
    stop_discovery()
    discovered_rooms.clear()
    probe_socket = PacketPeerUDP.new()
    var error := probe_socket.bind(0, "*")
    if error != OK:
        probe_socket = null
        _set_status("جست‌وجوی اتاق‌ها در این شبکه شروع نشد")
        return
    probe_socket.set_broadcast_enabled(true)
    discovery_active = true
    discovery_elapsed = DISCOVERY_INTERVAL
    _send_discovery_probe()
    rooms_updated.emit(discovered_rooms.duplicate(true))

func _send_discovery_probe() -> void:
    if probe_socket == null:
        return
    probe_socket.set_dest_address("255.255.255.255", DISCOVERY_PORT)
    probe_socket.put_packet("FAMILY_FUN_DISCOVER".to_utf8_buffer())

func stop_discovery() -> void:
    discovery_active = false
    if probe_socket != null:
        probe_socket.close()
        probe_socket = null

func connect_to_room(room: Dictionary) -> Error:
    return join_room(str(room.get("address", "")), int(room.get("port", DEFAULT_PORT)))

func close_room() -> void:
    room_open = false
    stop_discovery()
    if discovery_socket != null:
        discovery_socket.close()
        discovery_socket = null
    if multiplayer.multiplayer_peer != null:
        multiplayer.multiplayer_peer.close()
        multiplayer.multiplayer_peer = null
    peer = null
    _set_status("آفلاین")

func is_host() -> bool:
    return multiplayer.multiplayer_peer != null and multiplayer.is_server()

func is_connected_to_room() -> bool:
    return multiplayer.multiplayer_peer != null and (multiplayer.is_server() or multiplayer.multiplayer_peer.get_connection_status() == MultiplayerPeer.CONNECTION_CONNECTED)

func local_ipv4_addresses() -> PackedStringArray:
    var result := PackedStringArray()
    for address in IP.get_local_addresses():
        if address.contains(".") and not address.begins_with("127.") and not address.begins_with("169.254."):
            result.append(address)
    return result

func send_game_state(state: Dictionary) -> void:
    if not is_connected_to_room():
        return
    last_state = state.duplicate(true)
    if multiplayer.is_server():
        _relay_state.rpc(last_state)
    else:
        _submit_state.rpc_id(1, last_state)

@rpc("any_peer", "call_remote", "reliable")
func _submit_state(state: Dictionary) -> void:
    if not multiplayer.is_server():
        return
    var sender := multiplayer.get_remote_sender_id()
    if sender <= 1 or not multiplayer.get_peers().has(sender):
        return
    last_state = state.duplicate(true)
    game_state_received.emit(last_state)
    _relay_state.rpc(last_state)

@rpc("authority", "call_remote", "reliable")
func _relay_state(state: Dictionary) -> void:
    last_state = state.duplicate(true)
    game_state_received.emit(last_state)

func _on_peer_connected(id: int) -> void:
    if multiplayer.is_server() and not selected_game.is_empty():
        multiplayer.multiplayer_peer.disconnect_peer(id)
        return
    peer_joined.emit(id)
    _set_status("بازیکن " + str(id) + " متصل شد")
    if multiplayer.is_server():
        if not player_order.has(id):
            player_order.append(id)
        if not player_profiles.has(id):
            player_profiles[id] = {"name":"بازیکن " + str(player_order.size())}
        _broadcast_lobby()
        if not last_state.is_empty():
            _send_initial_state.rpc_id(id, last_state)

@rpc("authority", "call_remote", "reliable")
func _send_initial_state(state: Dictionary) -> void:
    last_state = state.duplicate(true)
    game_state_received.emit(last_state)

func _on_peer_disconnected(id: int) -> void:
    peer_left.emit(id)
    player_profiles.erase(id)
    selected_colors.erase(id)
    player_order.erase(id)
    sf_submissions.erase(id)
    if multiplayer.is_server():
        color_turn_index = mini(color_turn_index, player_order.size())
        _broadcast_lobby()
    _set_status("بازیکن " + str(id) + " خارج شد")

func _on_connected() -> void:
    stop_discovery()
    _set_status("به اتاق متصل شدی")
    local_player_name = _load_player_name()
    _register_player.rpc_id(1, local_player_name)

func _on_connection_failed() -> void:
    close_room()
    _set_status("اتصال ناموفق بود؛ مطمئن شو هر دو گوشی روی یک وای‌فای یا هات‌اسپات‌اند")

func _on_server_disconnected() -> void:
    close_room()
    _set_status("ارتباط با میزبان قطع شد")

func _set_status(message: String) -> void:
    connection_status = message
    status_changed.emit(message)

func _load_player_name() -> String:
    var config := ConfigFile.new()
    if config.load("user://player.cfg") == OK:
        var saved := str(config.get_value("profile", "name", ""))
        if not saved.strip_edges().is_empty():
            return saved.strip_edges()
    return "بازیکن"

func set_local_player_name(value: String) -> void:
    var clean := value.strip_edges()
    if clean.is_empty():
        clean = "بازیکن"
    local_player_name = clean.substr(0, 18)
    var config := ConfigFile.new()
    config.set_value("profile", "name", local_player_name)
    config.save("user://player.cfg")
    if is_connected_to_room() and not multiplayer.is_server():
        _register_player.rpc_id(1, local_player_name)
    elif is_host():
        player_profiles[1] = {"name":local_player_name}
        _broadcast_lobby()

@rpc("any_peer", "call_remote", "reliable")
func _register_player(player_name: String) -> void:
    if not multiplayer.is_server():
        return
    var sender := multiplayer.get_remote_sender_id()
    if not player_order.has(sender):
        player_order.append(sender)
    var clean_name := player_name.strip_edges().substr(0,18)
    if clean_name.is_empty() or clean_name == "بازیکن":
        clean_name = "بازیکن " + str(player_order.size())
    player_profiles[sender] = {"name":clean_name}
    _broadcast_lobby()

func _broadcast_lobby() -> void:
    var data := {"players":player_profiles.duplicate(true),"order":player_order.duplicate(),"game":selected_game,"colors":selected_colors.duplicate(true),"color_turn":player_order[color_turn_index] if color_turn_index < player_order.size() else -1}
    lobby_updated.emit(data)
    if multiplayer.is_server() and multiplayer.get_peers().size() > 0:
        _lobby_update.rpc(data)

@rpc("authority", "call_remote", "reliable")
func _lobby_update(data: Dictionary) -> void:
    lobby_updated.emit(data)

func host_select_game(game_id: String) -> bool:
    if not is_host():
        return false
    var limits := {"chess":2,"tic":2,"ludo":4,"sf":10}
    if not limits.has(game_id) or player_order.size() < 2 or player_order.size() > int(limits[game_id]):
        _set_status("تعداد بازیکنان باید حداقل ۲ نفر و حداکثر ظرفیت بازی باشد")
        return false
    selected_game = game_id
    selected_colors.clear()
    color_turn_index = 0
    sf_submissions.clear()
    sf_round_locked = false
    _broadcast_lobby()
    return true

func select_local_color(color_index: int) -> bool:
    if not is_connected_to_room():
        return false
    if multiplayer.is_server():
        return _host_assign_color(1, color_index)
    _request_color.rpc_id(1, color_index)
    return true

@rpc("any_peer", "call_remote", "reliable")
func _request_color(color_index: int) -> void:
    if multiplayer.is_server():
        _host_assign_color(multiplayer.get_remote_sender_id(), color_index)

func _host_assign_color(peer_id: int, color_index: int) -> bool:
    if not is_host() or color_turn_index >= player_order.size():
        return false
    if player_order[color_turn_index] != peer_id or color_index < 0 or color_index > 9:
        return false
    var color_limit := 10
    if selected_game == "ludo":
        color_limit = 4
    elif selected_game == "chess" or selected_game == "tic":
        color_limit = 2
    if color_index >= color_limit or selected_colors.values().has(color_index):
        return false
    selected_colors[peer_id] = color_index
    color_turn_index += 1
    _broadcast_lobby()
    return true

func submit_sf_answers(answers: Array, letter: String) -> void:
    if not is_connected_to_room():
        return
    if multiplayer.is_server():
        _host_receive_sf_answers(1, answers, letter)
    else:
        _submit_sf_answers.rpc_id(1, answers, letter)

@rpc("any_peer", "call_remote", "reliable")
func _submit_sf_answers(answers: Array, letter: String) -> void:
    if multiplayer.is_server():
        _host_receive_sf_answers(multiplayer.get_remote_sender_id(), answers, letter)

func _host_receive_sf_answers(peer_id: int, answers: Array, letter: String) -> void:
    if not is_host() or sf_round_locked or sf_submissions.has(peer_id) or letter != str(last_state.get("sf_letter", letter)):
        return
    sf_submissions[peer_id] = answers.duplicate(true)
    if sf_submissions.size() >= player_order.size():
        sf_round_locked = true
        var rows: Array = []
        for id in player_order:
            if sf_submissions.has(id):
                rows.append(sf_submissions[id])
        sf_submissions_ready.emit(rows)

func begin_sf_round(letter: String) -> void:
    if not is_host():
        return
    sf_submissions.clear()
    sf_round_locked = false
    last_state["sf_letter"] = letter

func publish_sf_results(scores: Array) -> void:
    if not is_host():
        return
    sf_round_locked = true
    _sf_results.rpc(scores)

@rpc("authority", "call_remote", "reliable")
func _sf_results(scores: Array) -> void:
    game_state_received.emit({"sf_scores":scores,"screen":"sf_result","sf_player_index":0})
