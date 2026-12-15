package app.iccardreader.ic_card_reader

import java.io.File

/** Runs on the JVM against the actual generated asset; prints no timetable/key. */
fun main() {
    val encrypted = File("assets/data/alighting_timer/hanzomon.odpt").readBytes()
    val key = TimetableKey.bytes()
    val decoded = TimetableCodec.decode(encrypted, key)
    check(decoded.contains("\"route\":\"TokyoMetro.Hanzomon\""))
    val notice = File("assets/licenses/tokyo-metro-hanzomon-timetable-NOTICE.txt").readText()
    val version = Regex("Feed version: ([0-9]+);").find(notice)!!.groupValues[1]
    check(decoded.contains("\"version\":\"$version\""))
    check(decoded.contains("\"Z-14\""))
    for (route in listOf("Ginza", "Marunouchi", "Hibiya", "Tozai", "Chiyoda", "Yurakucho", "Namboku", "Fukutoshin")) {
        val metro = TimetableCodec.decode(File("assets/data/alighting_timer/metro/${route.lowercase()}.odpt").readBytes(), key)
        check(metro.contains("\"route\":\"TokyoMetro.$route\""))
    }
    val rinkai = TimetableCodec.decode(File("assets/data/alighting_timer/rinkai.odpt").readBytes(), key)
    check(rinkai.contains("\"route\":\"TWR.Rinkai\""))
    check(rinkai.contains("\"R-08\""))
    for (offset in listOf(0, 8, 20, encrypted.lastIndex)) {
        val corrupt = encrypted.copyOf()
        corrupt[offset] = (corrupt[offset].toInt() xor 1).toByte()
        check(runCatching { TimetableCodec.decode(corrupt, key) }.isFailure)
    }
    check(runCatching { TimetableCodec.decode(encrypted, ByteArray(32)) }.isFailure)
    check(runCatching { TimetableCodec.decode(encrypted.copyOf(25), key) }.isFailure)
    key.fill(0)
    println("Protected timetable JVM: Hanzomon + 8 Metro + Rinkai and 6 rejection checks passed")
}
