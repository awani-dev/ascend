package app.ascend.bridge

import android.content.Context
import android.media.AudioAttributes
import android.media.MediaPlayer
import android.net.Uri
import java.io.File
import java.io.IOException

/** The sounds of the app, and the ones the user added. */
object Sounds {
    private val bundled = mapOf(
        "chime" to R.raw.ascend_chime,
        "soft" to R.raw.ascend_soft,
        "dawn" to R.raw.ascend_dawn,
        "adhan" to R.raw.ascend_adhan_placeholder,
    )

    fun bundledUri(context: Context, soundId: String): Uri = Uri.parse(
        "android.resource://${context.packageName}/${bundled[soundId] ?: R.raw.ascend_chime}",
    )

    /** The user's own file when it still exists, otherwise a bundled tone. */
    fun uri(context: Context, soundId: String, path: String?): Uri =
        path?.let(::File)?.takeIf(File::exists)?.let(Uri::fromFile) ?: bundledUri(context, soundId)

    /**
     * Ready to start, with the bundled tone when the user's own file cannot be
     * played. Null when neither can.
     */
    fun player(
        context: Context,
        soundId: String,
        path: String?,
        attributes: AudioAttributes,
    ): MediaPlayer? =
        listOf(uri(context, soundId, path), bundledUri(context, soundId)).distinct()
            .firstNotNullOfOrNull { candidate ->
                val player = MediaPlayer()
                try {
                    player.setAudioAttributes(attributes)
                    player.setDataSource(context, candidate)
                    player.prepare()
                    player
                } catch (_: IOException) {
                    player.also(MediaPlayer::release).let { null }
                } catch (_: RuntimeException) {
                    // Damaged files end in several of these.
                    player.also(MediaPlayer::release).let { null }
                }
            }
}
