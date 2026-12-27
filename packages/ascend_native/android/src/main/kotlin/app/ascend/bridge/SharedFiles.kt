package app.ascend.bridge

import android.content.ClipData
import android.content.Context
import android.content.Intent
import androidx.core.content.FileProvider
import java.io.File

/**
 * Hands one file to the app that the user picks. It is a class of its own, because two packages
 * cannot both declare the plain FileProvider.
 */
class SharedFiles : FileProvider() {
    companion object {
        fun share(context: Context, name: String, mimeType: String, bytes: ByteArray) {
            val folder = File(context.cacheDir, "shared")
            folder.deleteRecursively()
            folder.mkdirs()
            val file = File(folder, name)
            file.writeBytes(bytes)
            val uri = getUriForFile(context, "${context.packageName}.shared", file)
            val send = Intent(Intent.ACTION_SEND)
                .setType(mimeType)
                .putExtra(Intent.EXTRA_STREAM, uri)
                .addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
            // The share sheet shows a preview only of what is in the clip.
            send.clipData = ClipData.newRawUri(null, uri)
            context.startActivity(
                Intent.createChooser(send, null).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK),
            )
        }
    }
}
