package ir.familyfun.bluetooth

import android.Manifest
import android.bluetooth.BluetoothAdapter
import android.bluetooth.BluetoothServerSocket
import android.bluetooth.BluetoothSocket
import android.content.pm.PackageManager
import android.os.Build
import org.godotengine.godot.Godot
import org.godotengine.godot.plugin.GodotPlugin
import org.godotengine.godot.plugin.UsedByGodot
import java.io.BufferedReader
import java.io.InputStreamReader
import java.io.OutputStreamWriter
import java.util.UUID
import java.util.concurrent.ConcurrentLinkedQueue
import kotlin.concurrent.thread

class FamilyFunBluetoothPlugin(godot: Godot) : GodotPlugin(godot) {
    override fun getPluginName() = "FamilyFunBluetooth"
    private val uuid = UUID.fromString("6d8f2a10-4f2c-4c65-9a2d-8a3c6b1f2041")
    private val events = ConcurrentLinkedQueue<String>()
    private val clients = java.util.concurrent.CopyOnWriteArrayList<BluetoothSocket>()
    @Volatile private var active: BluetoothSocket? = null
    @Volatile private var server: BluetoothServerSocket? = null
    private val adapter: BluetoothAdapter? get() = BluetoothAdapter.getDefaultAdapter()

    private fun permitted(): Boolean {
        if (Build.VERSION.SDK_INT < 31) return true
        return (activity?.checkSelfPermission(Manifest.permission.BLUETOOTH_CONNECT) == PackageManager.PERMISSION_GRANTED) &&
            (activity?.checkSelfPermission(Manifest.permission.BLUETOOTH_SCAN) == PackageManager.PERMISSION_GRANTED) &&
            (activity?.checkSelfPermission(Manifest.permission.BLUETOOTH_ADVERTISE) == PackageManager.PERMISSION_GRANTED)
    }

    @UsedByGodot fun isAvailable(): Boolean = adapter != null
    @UsedByGodot fun hasPermissions(): Boolean = permitted()
    @UsedByGodot fun requestPermissions() {
        if (Build.VERSION.SDK_INT >= 31) activity?.runOnUiThread {
            activity?.requestPermissions(arrayOf(Manifest.permission.BLUETOOTH_CONNECT, Manifest.permission.BLUETOOTH_SCAN, Manifest.permission.BLUETOOTH_ADVERTISE), 7301)
        }
    }
    @UsedByGodot fun pairedDevices(): String {
        if (!permitted()) return ""
        return try { adapter?.bondedDevices?.joinToString("\n") { "${it.name ?: "دستگاه"}|${it.address}" } ?: "" } catch (_: SecurityException) { "" }
    }
    @UsedByGodot fun startHost(): Boolean {
        if (!permitted()) { events.add("{\"type\":\"error\",\"message\":\"مجوز بلوتوث لازم است\"}"); return false }
        return try {
            stop()
            server = adapter?.listenUsingRfcommWithServiceRecord("FamilyFun", uuid)
            thread(name = "FamilyFun-BT-accept") {
                try {
                    while (server != null) {
                        val socket = server?.accept() ?: break
                        clients.add(socket)
                        events.add("{\"type\":\"connected\",\"role\":\"client\"}")
                        thread(name = "FamilyFun-BT-client") {
                            readLoop(socket)
                            clients.remove(socket)
                            try { socket.close() } catch (_: Exception) { }
                        }
                    }
                } catch (_: Exception) { events.add("{\"type\":\"disconnected\"}") }
            }
            true
        } catch (e: Exception) { events.add("{\"type\":\"error\",\"message\":\" ${e.message}\"}"); false }
    }
    @UsedByGodot fun connect(address: String): Boolean {
        if (!permitted()) return false
        return try {
            val device = adapter?.getRemoteDevice(address) ?: return false
            thread(name = "FamilyFun-BT-connect") {
                try {
                    val socket = device.createRfcommSocketToServiceRecord(uuid)
                    adapter?.cancelDiscovery()
                    socket.connect()
                    active = socket
                    events.add("{\"type\":\"connected\",\"role\":\"client\"}")
                    readLoop(socket)
                } catch (e: Exception) { events.add("{\"type\":\"error\",\"message\":\" ${e.message}\"}") }
            }
            true
        } catch (_: Exception) { false }
    }
    private fun readLoop(socket: BluetoothSocket) {
        try {
            val reader = BufferedReader(InputStreamReader(socket.inputStream, Charsets.UTF_8))
            while (true) {
                val line = reader.readLine() ?: break
                events.add("{\"type\":\"message\",\"data\":${org.json.JSONObject.quote(line)}}")
            }
        } catch (_: Exception) { }
        events.add("{\"type\":\"disconnected\"}")
    }
    @UsedByGodot fun sendMessage(message: String): Boolean {
        val targets = if (server != null) clients.toList() else listOfNotNull(active)
        if (targets.isEmpty()) return false
        var sent = false
        for (socket in targets) try {
            synchronized(socket) {
                val writer = OutputStreamWriter(socket.outputStream, Charsets.UTF_8)
                writer.write(message.replace("\n", " ") + "\n")
                writer.flush()
            }
            sent = true
        } catch (_: Exception) { }
        return sent
    }
    @UsedByGodot fun pollEvent(): String = events.poll() ?: ""
    @UsedByGodot fun stop() {
        try { server?.close() } catch (_: Exception) { }
        server = null
        try { active?.close() } catch (_: Exception) { }
        active = null
        clients.forEach { try { it.close() } catch (_: Exception) { } }
        clients.clear()
    }
}
