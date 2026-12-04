package com.example.cyberuday

import android.app.Activity
import android.content.Intent
import android.content.pm.ApplicationInfo
import android.content.pm.PackageInfo
import android.content.pm.PackageManager
import android.graphics.Bitmap
import android.graphics.Canvas
import android.net.Uri
import android.os.Build
import android.provider.Settings
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream

internal class AppInventoryChannel(private val activity: Activity) {
    companion object {
        private const val CHANNEL = "cyberuday/android_app_inventory"
        private const val MAX_APPS = 500
        private const val BATCH_SIZE = 12
        private const val ICON_EDGE = 48
        private const val MAX_PERMISSIONS = 512

        fun register(activity: Activity, messenger: BinaryMessenger): MethodChannel {
            // Serial queue keeps batch, cancellation, and settings access ordered.
            val channel = MethodChannel(
                messenger, CHANNEL, io.flutter.plugin.common.StandardMethodCodec.INSTANCE,
                messenger.makeBackgroundTaskQueue(),
            )
            AppInventoryChannel(activity).attach(channel)
            return channel
        }
    }

    private val packages = activity.packageManager
    private var review: InventoryWindow? = null
    private var retained: InventoryWindow? = null

    private fun attach(channel: MethodChannel) {
        channel.setMethodCallHandler { call, reply ->
            val id = call.argument<String>("reviewId")
            try {
                when (call.method) {
                    "begin" -> {
                        // Only the consent action in the Flutter route starts a review.
                        if (id.isNullOrBlank() || call.argument<Boolean>("consented") != true) {
                            reply.error("consent_required", null, null)
                            return@setMethodCallHandler
                        }
                        val retainedId = call.argument<String>("retainedReviewId")
                        retained = listOfNotNull(review, retained).firstOrNull {
                            it.id == retainedId && it.processed == it.total
                        }
                        review = null
                        val candidates = launcherPackages()
                        val window = InventoryWindow(id, candidates.take(MAX_APPS))
                        review = window
                        reply.success(mapOf(
                            "total" to window.total,
                            "limited" to (candidates.size > MAX_APPS),
                            "sdk" to Build.VERSION.SDK_INT,
                        ))
                    }
                    "next" -> {
                        val window = review
                        if (window == null || window.id != id) {
                            reply.error("review_unavailable", null, null)
                        } else {
                            val names = window.next(BATCH_SIZE)
                            val rows = names.mapNotNull { appMetadata(it) }
                            reply.success(mapOf(
                                "processed" to window.processed,
                                "apps" to rows,
                            ))
                        }
                    }
                    "clear" -> {
                        if (review?.id == id) review = null
                        if (retained?.id == id) retained = null
                        reply.success(null)
                    }
                    "settings" -> {
                        val name = call.argument<String>("packageName")
                        if (name == null || listOfNotNull(review, retained).none { it.includesProcessed(id, name) }) {
                            reply.error("review_unavailable", null, null)
                            return@setMethodCallHandler
                        }
                        activity.runOnUiThread {
                            try {
                                activity.startActivity(
                                    Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, Uri.fromParts("package", name, null)),
                                )
                                reply.success(null)
                            } catch (_: Exception) {
                                reply.error("settings_unavailable", null, null)
                            }
                        }
                    }
                    else -> reply.notImplemented()
                }
            } catch (_: Exception) {
                // Do not send package identifiers, OS exception text, or metadata to logs.
                reply.error("inventory_unavailable", null, null)
            }
        }
    }

    @Suppress("DEPRECATION")
    private fun launcherPackages(): List<String> {
        val launcher = Intent(Intent.ACTION_MAIN).addCategory(Intent.CATEGORY_LAUNCHER)
        val matches = if (Build.VERSION.SDK_INT >= 33) {
            packages.queryIntentActivities(launcher, PackageManager.ResolveInfoFlags.of(0))
        } else {
            packages.queryIntentActivities(launcher, 0)
        }
        return matches.mapNotNull { it.activityInfo?.packageName }
            .distinct()
            .sorted()
    }

    @Suppress("DEPRECATION")
    private fun appMetadata(name: String): Map<String, Any?>? {
        val info = metadataOrNull {
            val flags = PackageManager.GET_PERMISSIONS
            if (Build.VERSION.SDK_INT >= 33) {
                packages.getPackageInfo(name, PackageManager.PackageInfoFlags.of(flags.toLong()))
            } else {
                packages.getPackageInfo(name, flags)
            }
        } ?: return null
        val app = info.applicationInfo
        return mapOf(
            "packageName" to name,
            "label" to app?.let { metadataOrNull { packages.getApplicationLabel(it).toString().trim().take(150) } },
            "version" to info.versionName?.take(100),
            "kind" to app?.let {
                if (it.flags and (ApplicationInfo.FLAG_SYSTEM or ApplicationInfo.FLAG_UPDATED_SYSTEM_APP) != 0) "system" else "user"
            },
            "installer" to metadataOrNull {
                if (Build.VERSION.SDK_INT >= 30) {
                    packages.getInstallSourceInfo(name).installingPackageName
                } else {
                    packages.getInstallerPackageName(name)
                }
            },
            "installedAt" to info.firstInstallTime.takeIf { it > 0 },
            "updatedAt" to info.lastUpdateTime.takeIf { it > 0 },
            "permissions" to permissionSnapshot(
                info.requestedPermissions?.take(MAX_PERMISSIONS)?.toTypedArray(),
                info.requestedPermissionsFlags,
                PackageInfo.REQUESTED_PERMISSION_GRANTED,
            ),
            "permissionsIncomplete" to ((info.requestedPermissions?.size ?: 0) > MAX_PERMISSIONS),
            "icon" to app?.let { metadataOrNull { renderIcon(it) } },
        )
    }

    private fun renderIcon(app: ApplicationInfo): ByteArray? {
        val drawable = packages.getApplicationIcon(app)
        val bitmap = Bitmap.createBitmap(ICON_EDGE, ICON_EDGE, Bitmap.Config.ARGB_8888)
        return try {
            drawable.setBounds(0, 0, ICON_EDGE, ICON_EDGE)
            drawable.draw(Canvas(bitmap))
            val output = ByteArrayOutputStream()
            if (bitmap.compress(Bitmap.CompressFormat.PNG, 100, output)) output.toByteArray() else null
        } finally {
            bitmap.recycle()
        }
    }

    private inline fun <T> metadataOrNull(block: () -> T): T? = try {
        block()
    } catch (_: PackageManager.NameNotFoundException) {
        null
    } catch (_: RuntimeException) {
        null
    }
}
