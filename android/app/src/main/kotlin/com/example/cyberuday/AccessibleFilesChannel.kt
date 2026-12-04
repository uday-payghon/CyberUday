package com.example.cyberuday

import android.app.Activity
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.CancellationSignal
import android.provider.DocumentsContract
import android.provider.DocumentsContract.Document as Doc
import com.android.apksig.ApkVerifier
import com.android.apksig.apk.ApkFormatException
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.util.ArrayDeque
import java.util.concurrent.Executors

/** Reads only transient document grants returned to the active Android picker. */
internal class AccessibleFilesChannel(
    private val activity: Activity,
    messenger: BinaryMessenger,
) {
    companion object {
        private const val REQUEST = 0x4D04
        private const val MAX_FILES = 20
        private const val MAX_ROWS = 200
        private const val MAX_DEPTH = 3
        private val MAX_FILE = BuildConfig.CYBER_UDAY_MAX_FILE_SIZE_BYTES.toLong()
        private const val MAX_BATCH = 100L * 1024 * 1024
    }

    private data class Item(val uri: Uri, val name: String, val mime: String?, val size: Long?)
    private class Scan(val id: String, val folder: Boolean) {
        @Volatile var cancelled = false
        val signal = CancellationSignal()
        val items = ArrayList<Item>()
        var limited = false
        var inaccessible = false
        var index = 0
        var bytesRead = 0L
        var staged: File? = null
        fun release() {
            staged?.delete()
            staged = null
        }
    }

    private val channel = MethodChannel(messenger, "cyberuday/accessible_files")
    private val worker = Executors.newSingleThreadExecutor()
    private val directory = File(activity.cacheDir, "ds04-private-stage")
    private var active: Scan? = null
    private var pickerOutstanding = false
    private var pickerReply: MethodChannel.Result? = null

    init {
        worker.execute {
            // Remove only our own transient copies left by a previous interrupted process.
            directory.listFiles()?.filter { it.isFile && it.name.startsWith("ds04-") }?.forEach { it.delete() }
        }
        channel.setMethodCallHandler(::handle)
    }

    private fun handle(call: MethodCall, reply: MethodChannel.Result) {
        val id = call.argument<String>("id")
        if (id.isNullOrBlank() || id.length > 96) {
            reply.error("invalid_review", null, null)
            return
        }
        if (call.method == "pick") {
            pick(id, call.argument<Boolean>("folder") == true, reply)
            return
        }
        val scan = active?.takeIf { it.id == id }
        when (call.method) {
            "cancel" -> {
                if (scan != null) end(scan)
                reply.success(null)
            }
            "next", "signature", "release" -> {
                if (scan == null || pickerOutstanding) {
                    reply.success(null)
                    return
                }
                work(scan, reply) {
                    when (call.method) {
                        "next" -> next(scan)
                        "signature" -> verify(scan)
                        else -> { scan.release(); null }
                    }
                }
            }
            else -> reply.notImplemented()
        }
    }

    private fun pick(id: String, folder: Boolean, reply: MethodChannel.Result) {
        if (pickerOutstanding || active != null) {
            reply.error("review_in_progress", null, null)
            return
        }
        val scan = Scan(id, folder)
        val intent = Intent(if (folder) Intent.ACTION_OPEN_DOCUMENT_TREE else Intent.ACTION_OPEN_DOCUMENT)
            .addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
        if (!folder) intent.addCategory(Intent.CATEGORY_OPENABLE).type = "*/*"
        active = scan
        pickerReply = reply
        pickerOutstanding = true
        try {
            @Suppress("DEPRECATION")
            activity.startActivityForResult(intent, REQUEST)
        } catch (_: Exception) {
            pickerOutstanding = false
            pickerReply = null
            end(scan)
            reply.error("picker_unavailable", null, null)
        }
    }

    fun onActivityResult(request: Int, result: Int, data: Intent?): Boolean {
        if (request != REQUEST || !pickerOutstanding) return false
        pickerOutstanding = false
        val reply = pickerReply
        pickerReply = null
        val scan = active
        if (reply == null || scan == null) return true
        val uri = data?.data?.takeIf { it.scheme == "content" }
        if (result != Activity.RESULT_OK || uri == null) {
            end(scan)
            reply.success(null)
            return true
        }
        work(scan, reply) {
            if (scan.folder) collectTree(scan, uri) else scan.items.add(readItem(uri, scan.signal))
            mapOf("total" to scan.items.size, "limited" to scan.limited, "inaccessible" to scan.inaccessible)
        }
        return true
    }

    private fun readItem(uri: Uri, signal: CancellationSignal): Item {
        val columns = arrayOf(Doc.COLUMN_DISPLAY_NAME, Doc.COLUMN_MIME_TYPE, Doc.COLUMN_SIZE)
        return activity.contentResolver.query(uri, columns, null, null, null, signal)?.use { cursor ->
            if (!cursor.moveToFirst()) Item(uri, "", null, null) else Item(
                uri, cursor.getString(0).orEmpty().take(160), cursor.getString(1)?.take(100),
                if (cursor.isNull(2)) null else cursor.getLong(2).takeIf { it >= 0 },
            )
        } ?: Item(uri, "", null, null)
    }

    private fun collectTree(scan: Scan, tree: Uri) {
        if (!DocumentsContract.isTreeUri(tree)) throw IllegalArgumentException()
        val pending = ArrayDeque<Pair<String, Int>>()
        val visited = HashSet<String>()
        val root = DocumentsContract.getTreeDocumentId(tree)
        pending.add(root to 0)
        visited.add(root)
        val columns = arrayOf(Doc.COLUMN_DOCUMENT_ID, Doc.COLUMN_DISPLAY_NAME, Doc.COLUMN_MIME_TYPE, Doc.COLUMN_SIZE)
        var seen = 0
        while (pending.isNotEmpty() && !scan.cancelled) {
            val (parent, depth) = pending.removeFirst()
            val children = DocumentsContract.buildChildDocumentsUriUsingTree(tree, parent)
            try {
                val rows = activity.contentResolver.query(children, columns, null, null, null, scan.signal)
                if (rows == null) scan.inaccessible = true
                rows?.use { cursor ->
                    while (!scan.cancelled && cursor.moveToNext()) {
                        if (++seen > MAX_ROWS || scan.items.size >= MAX_FILES) {
                            scan.limited = true
                            return
                        }
                        val id = cursor.getString(0)
                        if (id.isNullOrBlank() || id.length > 2048 || !visited.add(id)) continue
                        val mime = cursor.getString(2)
                        if (mime == Doc.MIME_TYPE_DIR) {
                            if (depth < MAX_DEPTH) pending.add(id to depth + 1) else scan.limited = true
                        } else {
                            val uri = DocumentsContract.buildDocumentUriUsingTree(tree, id)
                            scan.items.add(Item(
                                uri, cursor.getString(1).orEmpty().take(160), mime?.take(100),
                                if (cursor.isNull(3)) null else cursor.getLong(3).takeIf { it >= 0 },
                            ))
                        }
                    }
                }
            } catch (_: Exception) {
                if (!scan.cancelled) scan.inaccessible = true
            }
        }
    }

    private fun next(scan: Scan): Map<String, Any?>? {
        scan.release()
        val item = scan.items.getOrNull(scan.index++) ?: return null
        val result = hashMapOf<String, Any?>("name" to item.name, "mime" to item.mime)
        val limit = minOf(MAX_FILE, MAX_BATCH - scan.bytesRead)
        if (limit <= 0 || (item.size != null && item.size > limit)) {
            result["issue"] = "limit"
            return result
        }
        var temporary: File? = null
        try {
            if (!directory.isDirectory && !directory.mkdirs()) throw IllegalStateException()
            val target = File.createTempFile("ds04-", ".bin", directory)
            temporary = target
            var copied = 0L
            val buffer = ByteArray(16 * 1024)
            val header = ByteArray(4)
            val descriptor = activity.contentResolver.openAssetFileDescriptor(item.uri, "r", scan.signal)
                ?: throw IllegalStateException()
            descriptor.use { source ->
                source.createInputStream().use { input ->
                target.outputStream().use { output ->
                    while (!scan.cancelled) {
                        val count = input.read(buffer, 0, minOf(buffer.size.toLong(), limit - copied + 1).toInt())
                        if (count < 0) break
                        if (count == 0) throw IllegalStateException()
                        scan.bytesRead += count
                        if (copied + count > limit) {
                            result["issue"] = "limit"
                            return result
                        }
                        if (copied < header.size) {
                            buffer.copyInto(header, copied.toInt(), 0, minOf(count, header.size - copied.toInt()))
                        }
                        output.write(buffer, 0, count)
                        copied += count
                    }
                }
                }
            }
            if (scan.cancelled) return null
            scan.staged = target
            temporary = null
            result["size"] = copied
            result["reference"] = target.path
            result["zip"] = copied >= 4 && header[0] == 0x50.toByte() && header[1] == 0x4b.toByte() &&
                (header[2] == 0x03.toByte() && header[3] == 0x04.toByte() ||
                 header[2] == 0x05.toByte() && header[3] == 0x06.toByte())
        } catch (_: Exception) {
            result["issue"] = "unavailable"
        } finally {
            temporary?.delete()
        }
        return result
    }

    private fun verify(scan: Scan): Map<String, Any> {
        val sdk = Build.VERSION.SDK_INT
        val file = scan.staged ?: return mapOf("status" to "unavailable", "sdk" to sdk)
        return try {
            val result = ApkVerifier.Builder(file)
                .setMinCheckedPlatformVersion(sdk)
                .setMaxCheckedPlatformVersion(sdk)
                .build().verify()
            mapOf(
                "status" to if (result.isVerified) "verified" else "notVerified",
                "sdk" to sdk,
                "schemes" to if (!result.isVerified) emptyList<String>() else buildList<String> {
                    if (result.isVerifiedUsingV1Scheme) add("v1")
                    if (result.isVerifiedUsingV2Scheme) add("v2")
                    if (result.isVerifiedUsingV3Scheme) add("v3")
                    if (result.isVerifiedUsingV31Scheme) add("v3.1")
                },
            )
        } catch (_: ApkFormatException) {
            mapOf("status" to "notVerified", "sdk" to sdk)
        } catch (_: Exception) {
            mapOf("status" to "unavailable", "sdk" to sdk)
        } catch (_: LinkageError) {
            mapOf("status" to "unavailable", "sdk" to sdk)
        }
    }

    private fun work(scan: Scan, reply: MethodChannel.Result, action: () -> Any?) {
        worker.execute {
            val result = runCatching { if (scan.cancelled) null else action() }
            activity.runOnUiThread {
                if (scan.cancelled || active !== scan) reply.success(null)
                else if (result.isFailure) reply.error("review_unavailable", null, null)
                else reply.success(result.getOrNull())
            }
        }
    }

    private fun end(scan: Scan) {
        if (active !== scan) return
        active = null
        scan.cancelled = true
        runCatching { scan.signal.cancel() }
        pickerReply?.success(null)
        pickerReply = null
        worker.execute { scan.release() }
    }

    fun close() {
        channel.setMethodCallHandler(null)
        active?.let(::end)
        worker.shutdown()
    }
}
