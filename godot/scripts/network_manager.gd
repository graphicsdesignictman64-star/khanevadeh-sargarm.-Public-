extends Node

signal status_changed(message: String)
signal peer_joined(peer_id: int)
signal peer_left(peer_id: int)
signal game_state_received(state: Dictionary)
signal rooms_updated(rooms: Array)

const DEFAULT_PORT := 24567
const DISCOVERY_PORT := 24568
const MAX_PLAYERS := 4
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
    peer_joined.emit(id)
    _set_status("بازیکن " + str(id) + " متصل شد")
    if multiplayer.is_server() and not last_state.is_empty():
        _send_initial_state.rpc_id(id, last_state)

@rpc("authority", "call_remote", "reliable")
func _send_initial_state(state: Dictionary) -> void:
    last_state = state.duplicate(true)
    game_state_received.emit(last_state)

func _on_peer_disconnected(id: int) -> void:
    peer_left.emit(id)
    _set_status("بازیکن " + str(id) + " خارج شد")

func _on_connected() -> void:
    stop_discovery()
    _set_status("به اتاق متصل شدی")

func _on_connection_failed() -> void:
    close_room()
    _set_status("اتصال ناموفق بود؛ مطمئن شو هر دو گوشی روی یک وای‌فای یا هات‌اسپات‌اند")

func _on_server_disconnected() -> void:
    close_room()
    _set_status("ارتباط با میزبان قطع شد")

func _set_status(message: String) -> void:
    connection_status = message
    status_changed.emit(message)
