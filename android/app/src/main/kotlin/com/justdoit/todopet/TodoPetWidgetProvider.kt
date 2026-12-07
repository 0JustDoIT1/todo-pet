package com.justdoit.todopet

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.graphics.BitmapFactory
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider
import org.json.JSONArray
import org.json.JSONObject
import java.io.File
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale

/**
 * 홈 위젯 4×2 (PRD 3.16): 함께하는 펫 기본 칸·이름·오늘 완료/전체·남은 할일 제목 최대 3개.
 * 내용은 앱이 저장한 값(lib/features/home_widget/data/home_widget_service.dart)으로 그린다.
 * 앱은 오늘·내일 두 날을 저장하고 자정에 다시 그리게 예약하므로, 여기서는 오늘 날짜와 같은 날을 고른다.
 * 누르면 앱을 연다.
 */
class TodoPetWidgetProvider : HomeWidgetProvider() {
  override fun onUpdate(
      context: Context,
      appWidgetManager: AppWidgetManager,
      appWidgetIds: IntArray,
      widgetData: SharedPreferences,
  ) {
    val views = buildViews(context, widgetData)
    for (id in appWidgetIds) {
      appWidgetManager.updateAppWidget(id, views)
    }
  }

  private fun buildViews(context: Context, data: SharedPreferences): RemoteViews {
    val views = RemoteViews(context.packageName, R.layout.todopet_widget)
    views.setOnClickPendingIntent(
        R.id.widget_root,
        HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java),
    )

    val name = data.getString("pet_name", null)
    val imagePath = data.getString("pet_image", null)
    val bitmap = imagePath?.let { path ->
      if (File(path).exists()) BitmapFactory.decodeFile(path) else null
    }
    if (name != null && bitmap != null) {
      views.setImageViewBitmap(R.id.pet_image, bitmap)
    } else {
      views.setImageViewResource(R.id.pet_image, R.mipmap.ic_launcher)
    }
    views.setTextViewText(R.id.pet_name, name ?: context.getString(R.string.app_name_widget))

    val lines = listOf(R.id.line1, R.id.line2, R.id.line3)
    val today = SimpleDateFormat("yyyy-MM-dd", Locale.US).format(Date())
    val day = if (name == null) null else findDay(data.getString("days", null), today)

    val texts: List<String>
    if (name == null) {
      views.setTextViewText(R.id.header, context.getString(R.string.widget_header))
      texts = listOf(context.getString(R.string.widget_no_pet))
    } else if (day == null) {
      views.setTextViewText(R.id.header, context.getString(R.string.widget_header))
      texts = listOf(context.getString(R.string.widget_open_app))
    } else {
      val done = day.optInt("done")
      val total = day.optInt("total")
      // 할 일이 없는 날은 0/0 대신 제목만 (아래 줄이 "오늘 할 일이 없어요")
      views.setTextViewText(
          R.id.header,
          if (total == 0) context.getString(R.string.widget_header)
          else context.getString(R.string.widget_header_count, done, total),
      )
      val remaining = day.optJSONArray("remaining") ?: JSONArray()
      texts = when {
        total == 0 -> listOf(context.getString(R.string.widget_empty))
        remaining.length() == 0 -> listOf(context.getString(R.string.widget_all_done))
        else -> (0 until minOf(remaining.length(), lines.size)).map { "· " + remaining.optString(it) }
      }
    }
    lines.forEachIndexed { i, id ->
      if (i < texts.size) {
        views.setTextViewText(id, texts[i])
        views.setViewVisibility(id, View.VISIBLE)
      } else {
        views.setViewVisibility(id, View.GONE)
      }
    }
    return views
  }

  private fun findDay(json: String?, date: String): JSONObject? {
    if (json == null) return null
    return try {
      val days = JSONArray(json)
      (0 until days.length()).map { days.getJSONObject(it) }.firstOrNull { it.optString("date") == date }
    } catch (e: org.json.JSONException) {
      null
    }
  }
}
