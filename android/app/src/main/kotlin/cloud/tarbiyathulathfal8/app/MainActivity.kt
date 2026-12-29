package cloud.tarbiyathulathfal8.app

import android.app.ActivityManager
import android.app.NotificationChannel
import android.app.NotificationManager
import android.content.pm.PackageManager
import android.os.Build
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.StandardMethodCodec

class MainActivity : FlutterActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        if (savedInstanceState == null) tutupKartuLama()
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            // Id-nya harus sama dengan channel_id di PushFcmService repo BE.
            val saluran =
                NotificationChannel("kabar", "Kabar sekolah", NotificationManager.IMPORTANCE_HIGH)
            getSystemService(NotificationManager::class.java).createNotificationChannel(saluran)
        }
    }

    // Tombol "Buka" di pemasang Android membuat kartu baru di daftar aplikasi terakhir. Kartu versi sebelumnya
    // tertinggal di sana dan tampak seperti dua aplikasi. persistentId karena penggantinya baru ada di Android 10.
    @Suppress("DEPRECATION")
    private fun tutupKartuLama() {
        getSystemService(ActivityManager::class.java).appTasks
            .filter { it.taskInfo.persistentId != taskId }
            .forEach { it.finishAndRemoveTask() }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val pesan = flutterEngine.dartExecutor.binaryMessenger
        // Di antrean latar, karena memeriksa tanda tangan membaca seluruh APK.
        MethodChannel(pesan, "pembaruan", StandardMethodCodec.INSTANCE, pesan.makeBackgroundTaskQueue())
            .setMethodCallHandler { panggilan, hasil ->
                when (panggilan.method) {
                    "samaDenganAppIni" -> hasil.success(samaDenganAppIni(panggilan.arguments as String))
                    else -> hasil.notImplemented()
                }
            }
    }

    // Android hanya membandingkan tanda tangan kalau nama paketnya sama. APK bernama paket lain ditawarkan
    // sebagai aplikasi baru, jadi keduanya diperiksa di sini. GET_SIGNATURES karena penggantinya baru ada di Android 9.
    @Suppress("DEPRECATION")
    private fun samaDenganAppIni(apk: String): Boolean {
        val baru = packageManager.getPackageArchiveInfo(apk, PackageManager.GET_SIGNATURES) ?: return false
        val ini = packageManager.getPackageInfo(packageName, PackageManager.GET_SIGNATURES)
        val tanda = baru.signatures?.toSet().orEmpty()
        return baru.packageName == packageName && tanda.isNotEmpty() && tanda == ini.signatures?.toSet()
    }
}
