package com.yerdema.globsi

import android.content.Context
import android.media.AudioAttributes
import android.media.AudioManager
import android.media.SoundPool
import io.flutter.FlutterInjector
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.util.concurrent.Executors

/**
 * Short sound effects with [SoundPool] (low latency, no extra library).
 * Channel `globsi/sound`: `load` with a list of Flutter asset paths, then
 * `play` with one of them. Silent when the phone is on silent or vibrate.
 * Failures are swallowed: a missing sound never breaks the app.
 */
class SoundEffects(private val context: Context, messenger: BinaryMessenger) {
    private val pool = SoundPool.Builder()
        .setMaxStreams(4)
        .setAudioAttributes(
            AudioAttributes.Builder()
                .setUsage(AudioAttributes.USAGE_GAME)
                .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                .build(),
        )
        .build()
    private val ids = mutableMapOf<String, Int>()
    private val loaded = mutableSetOf<Int>()

    // A sound asked for before it finished loading (the opening sound at
    // app start) plays as soon as it is ready, if that is soon enough.
    private var pending: Pair<String, Long>? = null
    private val io = Executors.newSingleThreadExecutor()
    private val channel = MethodChannel(messenger, "globsi/sound")

    init {
        pool.setOnLoadCompleteListener { _, id, status ->
            if (status != 0) return@setOnLoadCompleteListener
            val asset = synchronized(ids) {
                loaded.add(id)
                ids.entries.firstOrNull { it.value == id }?.key
            }
            val (wanted, at) = pending ?: return@setOnLoadCompleteListener
            if (wanted == asset) {
                pending = null
                if (System.currentTimeMillis() - at < 1500) play(asset)
            }
        }
        channel.setMethodCallHandler { call, result ->
            when (call.method) {
                "load" -> {
                    val assets = call.argument<List<String>>("assets").orEmpty()
                    io.execute { assets.forEach(::load) }
                    result.success(null)
                }
                "play" -> {
                    call.argument<String>("asset")?.let(::play)
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
    }

    // SoundPool needs a file; Flutter assets are compressed inside the APK,
    // so each one is copied to the cache once.
    private fun load(asset: String) {
        try {
            val key = FlutterInjector.instance().flutterLoader().getLookupKeyForAsset(asset)
            val file = File(context.cacheDir, "sounds/" + asset.substringAfterLast('/'))
            file.parentFile?.mkdirs()
            context.assets.open(key).use { input ->
                file.outputStream().use { input.copyTo(it) }
            }
            // Under the lock, so the load listener always finds the id.
            synchronized(ids) { ids[asset] = pool.load(file.path, 1) }
        } catch (_: Exception) {
        }
    }

    private fun play(asset: String) {
        val audio = context.getSystemService(Context.AUDIO_SERVICE) as? AudioManager
        if (audio != null && audio.ringerMode != AudioManager.RINGER_MODE_NORMAL) return
        val id = synchronized(ids) { ids[asset]?.takeIf { it in loaded } }
        if (id == null) {
            pending = asset to System.currentTimeMillis()
            return
        }
        pool.play(id, 1f, 1f, 0, 0, 1f)
    }

    fun release() {
        channel.setMethodCallHandler(null)
        io.shutdown()
        pool.release()
    }
}
