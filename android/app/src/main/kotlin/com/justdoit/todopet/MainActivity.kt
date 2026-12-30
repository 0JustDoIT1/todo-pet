package com.justdoit.todopet

import android.app.WallpaperManager
import android.content.Context
import android.graphics.BitmapFactory
import android.graphics.Rect
import android.os.Handler
import android.os.Looper
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.FlutterEngineCache
import io.flutter.plugin.common.MethodChannel
import kotlin.concurrent.thread

class MainActivity : FlutterActivity() {
  /**
   * 잠금화면 배경을 바꾸면 휴대폰이 시스템 색을 다시 골라 이 화면을 새로 만든다(설정에서 막을 수 없는 변경).
   * 그때 앱이 처음부터 다시 뜨지 않게, Flutter 엔진을 화면과 따로 두었다가 새 화면에 다시 붙인다.
   * 사용자가 앱을 닫을 때(isFinishing)만 엔진을 없앤다.
   */
  override fun provideFlutterEngine(context: Context): FlutterEngine =
      FlutterEngineCache.getInstance().get(ENGINE_ID)
          ?: FlutterEngine(context.applicationContext).also {
            // 이 생성자는 플러그인을 자동으로 붙인다(automaticallyRegisterPlugins 기본 true).
            FlutterEngineCache.getInstance().put(ENGINE_ID, it)
          }

  override fun shouldDestroyEngineWithHost(): Boolean = isFinishing

  override fun onDestroy() {
    val closing = isFinishing
    super.onDestroy()
    if (closing) FlutterEngineCache.getInstance().remove(ENGINE_ID)
  }

  override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
    super.configureFlutterEngine(flutterEngine)
    // 알림 큰 아이콘 그림을 둘 앱 전용 폴더 (알림에는 그림 대신 파일 경로만 넘긴다).
    MethodChannel(flutterEngine.dartExecutor.binaryMessenger, FILES_CHANNEL)
        .setMethodCallHandler { call, result ->
          when (call.method) {
            "filesDir" -> result.success(filesDir.absolutePath)
            else -> result.notImplemented()
          }
        }
    MethodChannel(flutterEngine.dartExecutor.binaryMessenger, LOCK_CHANNEL)
        .setMethodCallHandler { call, result ->
          val prefs = getSharedPreferences(LOCK_PREFS, Context.MODE_PRIVATE)
          when (call.method) {
            "lastKey" -> result.success(prefs.getString(LOCK_KEY, null))
            "clearKey" -> {
              prefs.edit().remove(LOCK_KEY).apply()
              result.success(null)
            }
            "setLock" -> {
              val png = call.argument<ByteArray>("png")
              val key = call.argument<String>("key")
              if (png == null || key == null) {
                result.error("bad_args", null, null)
                return@setMethodCallHandler
              }
              // 큰 그림을 디코딩·적용하는 동안 화면이 멈추지 않게 따로 돌린다.
              val main = Handler(Looper.getMainLooper())
              thread {
                val ok = setLockWallpaper(png)
                if (ok) prefs.edit().putString(LOCK_KEY, key).apply()
                main.post { result.success(ok) }
              }
            }
            else -> result.notImplemented()
          }
        }
  }

  /** 잠금화면 배경만 바꾼다 (PRD 3.19). 홈 화면 배경은 그대로. 휴대폰이 막아 두었으면 false. */
  private fun setLockWallpaper(png: ByteArray): Boolean =
      try {
        val manager = WallpaperManager.getInstance(applicationContext)
        if (!manager.isWallpaperSupported || !manager.isSetWallpaperAllowed) {
          false
        } else {
          val bitmap = BitmapFactory.decodeByteArray(png, 0, png.size)
          // 그림 전체를 보이는 영역으로 알려, 휴대폰이 확대해 자르지 않게 한다.
          val visible = Rect(0, 0, bitmap.width, bitmap.height)
          manager.setBitmap(bitmap, visible, true, WallpaperManager.FLAG_LOCK)
          bitmap.recycle()
          true
        }
      } catch (e: Exception) {
        false
      }

  companion object {
    /** 앱 쪽 lib/features/lock_screen/data/wallpaper_bridge.dart와 같아야 한다. */
    private const val LOCK_CHANNEL = "todopet/lock_wallpaper"
    private const val FILES_CHANNEL = "todopet/files"
    private const val LOCK_PREFS = "lock_wallpaper"
    private const val LOCK_KEY = "last_key"
    private const val ENGINE_ID = "main"
  }
}
