extends Node

signal status_changed(message: String)
signal peer_joined(peer_id: int)
signal peer_left(peer_id: int)
signal game_state_received(state: Dictionary)

const DEFAULT_PORT := 24567
const MAX_PLAYERS := 4

var peer: ENetMultiplayerPeer
var room_open := false
var last_state: Dictionary = {}
var connection_status := "آفلاین"

func _ready() -> void:
    multiplayer.peer_connected.connect(_on_peer_connected)
    multiplayer.peer_disconnected.connect(_on_peer_disconnected)
    multiplayer.connected_to_server.connect(_on_connected)
    multiplayer.connection_failed.connect(_on_connection_failed)
    multiplayer.server_disconnected.connect(_on_server_disconnected)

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
    _set_status("اتاق آماده است؛ پورت " + str(port))
    return OK

func join_room(address: String, port: int = DEFAULT_PORT) -> Error:
    close_room()
    if address.strip_edges().is_empty():
        _set_status("آدرس میزبان را وارد کن")
        return ERR_INVALID_PARAMETER
    peer = ENetMultiplayerPeer.new()
    var error := peer.create_client(address.strip_edges(), port)
    if error != OK:
        peer = null
        _set_status("اتصال ساخته نشد: " + error_string(error))
        return error
    multiplayer.multiplayer_peer = peer
    _set_status("در حال اتصال به " + address)
    return OK

func close_room() -> void:
    room_open = false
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
    _set_status("به اتاق متصل شدی")

func _on_connection_failed() -> void:
    close_room()
    _set_status("اتصال ناموفق بود؛ آدرس و شبکه را بررسی کن")

func _on_server_disconnected() -> void:
    close_room()
    _set_status("ارتباط با میزبان قطع شد")

func _set_status(message: String) -> void:
    connection_status = message
    status_changed.emit(message)
