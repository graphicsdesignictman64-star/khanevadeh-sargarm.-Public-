@tool
extends EditorPlugin

var export_plugin: AndroidBluetoothExportPlugin


func _enter_tree() -> void:
	export_plugin = AndroidBluetoothExportPlugin.new()
	add_export_plugin(export_plugin)


func _exit_tree() -> void:
	remove_export_plugin(export_plugin)
	export_plugin = null


class AndroidBluetoothExportPlugin extends EditorExportPlugin:
	func _supports_platform(platform: EditorExportPlatform) -> bool:
		return platform is EditorExportPlatformAndroid

	func _get_android_libraries(_platform: EditorExportPlatform, debug: bool) -> PackedStringArray:
		if debug:
			return PackedStringArray(["res://addons/FamilyFunBluetooth/bin/plugin-debug.aar"])
		return PackedStringArray(["res://addons/FamilyFunBluetooth/bin/plugin-release.aar"])

	func _get_name() -> String:
		return "FamilyFunBluetooth"

	func _get_android_manifest_element_contents(_platform: EditorExportPlatform, _debug: bool) -> String:
		return "" # Bluetooth permissions are declared in the AAR manifest.
