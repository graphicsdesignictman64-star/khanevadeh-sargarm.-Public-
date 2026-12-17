extends Node
## Thin Godot-side bridge for the optional FamilyFunBluetooth Android plugin.
## The existing ENet lobby remains unchanged until the Bluetooth protocol is integrated.

signal bluetooth_event(event: Dictionary)

var _plugin: Object = null
var available := false


func _ready() -> void:
	if Engine.has_singleton("FamilyFunBluetooth"):
		_plugin = Engine.get_singleton("FamilyFunBluetooth")
		available = bool(_plugin.call("isAvailable"))
		set_process(true)


func _process(_delta: float) -> void:
	if _plugin == null:
		return
	# Drain the native event queue so bursts of messages do not wait a frame each.
	for _i in range(64):
		var raw := str(_plugin.call("pollEvent"))
		if raw.is_empty():
			break
		var parsed: Variant = JSON.parse_string(raw)
		if parsed is Dictionary:
			bluetooth_event.emit(parsed)


func has_permissions() -> bool:
	return _plugin != null and bool(_plugin.call("hasPermissions"))


func request_permissions() -> void:
	if _plugin != null:
		_plugin.call("requestPermissions")


func get_paired_devices() -> Array[Dictionary]:
	var devices: Array[Dictionary] = []
	if _plugin == null or not has_permissions():
		return devices
	var raw := str(_plugin.call("pairedDevices"))
	for line in raw.split("\n", false):
		var parts := line.split("|", false, 2)
		if parts.size() == 2:
			devices.append({"name": parts[0], "address": parts[1]})
	return devices


func start_host() -> bool:
	return _plugin != null and has_permissions() and bool(_plugin.call("startHost"))


func connect_to_device(address: String) -> bool:
	return _plugin != null and has_permissions() and bool(_plugin.call("connect", address))


func send_message(message: String) -> bool:
	return _plugin != null and bool(_plugin.call("sendMessage", message))


func stop() -> void:
	if _plugin != null:
		_plugin.call("stop")
