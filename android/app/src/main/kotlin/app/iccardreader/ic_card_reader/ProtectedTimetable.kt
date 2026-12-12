package app.iccardreader.ic_card_reader

import android.content.Context
import io.flutter.FlutterInjector
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/** Extraction deterrent, not DRM or a promise against reverse engineering.
 * No caller-controlled paths, network tokens, export methods or plaintext files.
 * This handler runs on a Flutter background task queue.
 */
internal class ProtectedTimetable(private val context: Context) {
    fun handle(call: MethodCall, result: MethodChannel.Result) {
        val asset = when (call.method) {
            "hanzomon" -> "assets/data/alighting_timer/hanzomon.odpt"
            "rinkai" -> "assets/data/alighting_timer/rinkai.odpt"
            "metro_ginza" -> "assets/data/alighting_timer/metro/ginza.odpt"
            "metro_marunouchi" -> "assets/data/alighting_timer/metro/marunouchi.odpt"
            "metro_hibiya" -> "assets/data/alighting_timer/metro/hibiya.odpt"
            "metro_tozai" -> "assets/data/alighting_timer/metro/tozai.odpt"
            "metro_chiyoda" -> "assets/data/alighting_timer/metro/chiyoda.odpt"
            "metro_yurakucho" -> "assets/data/alighting_timer/metro/yurakucho.odpt"
            "metro_namboku" -> "assets/data/alighting_timer/metro/namboku.odpt"
            "metro_fukutoshin" -> "assets/data/alighting_timer/metro/fukutoshin.odpt"
            else -> null
        }
        if (asset == null || call.arguments != null) {
            result.notImplemented()
            return
        }
        try {
            val path = FlutterInjector.instance().flutterLoader()
                .getLookupKeyForAsset(asset)
            val bytes = context.assets.open(path).use { it.readBytes() }
            val key = TimetableKey.bytes()
            try {
                result.success(TimetableCodec.decode(bytes, key))
            } finally {
                key.fill(0)
            }
        } catch (_: Exception) {
            // Never expose data, file paths or cryptographic internals in errors.
            result.error("TIMETABLE_UNAVAILABLE", "Protected timetable unavailable", null)
        }
    }

}
