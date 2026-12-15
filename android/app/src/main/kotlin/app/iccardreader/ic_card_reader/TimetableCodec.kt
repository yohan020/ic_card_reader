package app.iccardreader.ic_card_reader

import java.io.ByteArrayInputStream
import java.io.ByteArrayOutputStream
import java.util.zip.GZIPInputStream
import javax.crypto.Cipher
import javax.crypto.spec.GCMParameterSpec
import javax.crypto.spec.SecretKeySpec

/** Authenticated bounded decoding, with no filesystem or external entry point. */
internal object TimetableCodec {
    fun decode(bytes: ByteArray, key: ByteArray): String {
        require(bytes.size in 37..2_000_000)
        val header = "ODPTHT01".toByteArray(Charsets.US_ASCII)
        require(bytes.copyOfRange(0, 8).contentEquals(header))
        val cipher = Cipher.getInstance("AES/GCM/NoPadding")
        cipher.init(Cipher.DECRYPT_MODE, SecretKeySpec(key, "AES"),
            GCMParameterSpec(128, bytes.copyOfRange(8, 20)))
        cipher.updateAAD(header)
        val compressed = cipher.doFinal(bytes, 20, bytes.size - 20)
        try {
            val decoded = GZIPInputStream(ByteArrayInputStream(compressed)).use {
                val output = ByteArrayOutputStream()
                val buffer = ByteArray(8192)
                while (true) {
                    val count = it.read(buffer)
                    if (count < 0) break
                    require(output.size() + count <= 4_000_000)
                    output.write(buffer, 0, count)
                }
                output.toByteArray()
            }
            return try { String(decoded, Charsets.UTF_8) } finally { decoded.fill(0) }
        } finally {
            compressed.fill(0)
        }
    }
}
