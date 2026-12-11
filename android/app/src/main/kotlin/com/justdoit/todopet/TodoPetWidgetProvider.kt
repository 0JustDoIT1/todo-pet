package com.justdoit.todopet

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.graphics.BitmapFactory
import android.net.Uri
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider
import org.json.JSONArray
import org.json.JSONObject
import java.io.File
import java.text.SimpleDateFormat
import java.util.Calendar
import java.util.Date
import java.util.Locale

/**
 * 홈 위젯 4×2 (PRD 3.16): 머리 줄(발바닥·투두펫·오늘 날짜·+ 할 일), 할 일 줄 최대 3개
 * (남은 것 먼저 빈 동그라미, 남는 칸은 끝낸 것 체크), 오른쪽에 함께하는 펫 기본 칸·완료 수·막대.
 * 내용은 앱이 저장한 값(lib/features/home_widget/data/home_widget_service.dart)으로 그린다.
 * 앱은 오늘·내일 두 날을 저장하고 자정에 다시 그리게 예약하므로, 여기서는 오늘 날짜와 같은 날을 고른다.
 * 위젯을 누르면 앱을 열고, '+ 할 일'은 앱을 열면서 할 일 등록 창을 띄운다.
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

    val now = Calendar.getInstance()
    views.setTextViewText(
        R.id.date,
        context.getString(
            R.string.widget_date,
            now.get(Calendar.MONTH) + 1,
            now.get(Calendar.DAY_OF_MONTH),
        ),
    )

    // 펫 이름은 화면에 쓰지 않고, 펫이 있는지만 본다.
    val hasPet = data.getString("pet_name", null) != null
    val imagePath = data.getString("pet_image", null)
    val bitmap = imagePath?.let { path ->
      if (File(path).exists()) BitmapFactory.decodeFile(path) else null
    }
    if (hasPet && bitmap != null) {
      views.setImageViewBitmap(R.id.pet_image, bitmap)
    } else {
      views.setImageViewResource(R.id.pet_image, R.mipmap.ic_launcher)
    }

    if (hasPet) {
      views.setViewVisibility(R.id.add_button, View.VISIBLE)
      views.setOnClickPendingIntent(
          R.id.add_button,
          HomeWidgetLaunchIntent.getActivity(
              context,
              MainActivity::class.java,
              Uri.parse(ADD_TODO_URI),
          ),
      )
    } else {
      views.setViewVisibility(R.id.add_button, View.GONE)
    }

    val today = SimpleDateFormat("yyyy-MM-dd", Locale.US).format(Date())
    val day = if (hasPet) findDay(data.getString("days", null), today) else null
    when {
      !hasPet -> showMessage(views, context.getString(R.string.widget_no_pet), null)
      day == null -> showMessage(views, context.getString(R.string.widget_open_app), null)
      day.optInt("total") == 0 ->
          showMessage(
              views,
              context.getString(R.string.widget_empty),
              context.getString(R.string.widget_empty_sub),
          )
      else -> showRows(context, views, day)
    }
    return views
  }

  /** 할 일 줄 대신 안내 문구. 완료 수·막대는 숨긴다. */
  private fun showMessage(views: RemoteViews, title: String, sub: String?) {
    views.setViewVisibility(R.id.rows, View.GONE)
    views.setViewVisibility(R.id.message, View.VISIBLE)
    views.setTextViewText(R.id.message_title, title)
    if (sub == null) {
      views.setViewVisibility(R.id.message_sub, View.GONE)
    } else {
      views.setTextViewText(R.id.message_sub, sub)
      views.setViewVisibility(R.id.message_sub, View.VISIBLE)
    }
    views.setViewVisibility(R.id.count, View.GONE)
    views.setViewVisibility(R.id.progress, View.GONE)
  }

  /** 남은 할 일을 먼저, 남는 칸에 끝낸 할 일. 오른쪽에 완료 수와 막대. */
  private fun showRows(context: Context, views: RemoteViews, day: JSONObject) {
    val done = day.optInt("done")
    val total = day.optInt("total")
    val items = mutableListOf<Pair<String, Boolean>>()
    day.optJSONArray("remaining")?.let { a ->
      for (i in 0 until a.length()) items.add(a.optString(i) to false)
    }
    day.optJSONArray("finished")?.let { a ->
      for (i in 0 until a.length()) items.add(a.optString(i) to true)
    }

    views.setViewVisibility(R.id.message, View.GONE)
    views.setViewVisibility(R.id.rows, View.VISIBLE)
    ROWS.forEachIndexed { i, (row, icon, text) ->
      val item = items.getOrNull(i)
      if (item == null) {
        views.setViewVisibility(row, View.GONE)
      } else {
        val (title, finished) = item
        views.setViewVisibility(row, View.VISIBLE)
        views.setTextViewText(text, title)
        views.setImageViewResource(
            icon,
            if (finished) R.drawable.widget_ic_check else R.drawable.widget_ic_circle,
        )
        views.setInt(
            row,
            "setBackgroundResource",
            if (finished) R.drawable.widget_row_done else R.drawable.widget_row_todo,
        )
      }
    }

    views.setTextViewText(R.id.count, context.getString(R.string.widget_count, done, total))
    views.setViewVisibility(R.id.count, View.VISIBLE)
    views.setProgressBar(R.id.progress, 100, if (total == 0) 0 else done * 100 / total, false)
    views.setViewVisibility(R.id.progress, View.VISIBLE)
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

  companion object {
    /** '+ 할 일' 버튼 주소. 앱 쪽 lib/features/home_widget/domain/widget_links.dart와 같아야 한다. */
    const val ADD_TODO_URI = "todopet://add-todo"

    private val ROWS = listOf(
        Triple(R.id.row1, R.id.row1_icon, R.id.row1_text),
        Triple(R.id.row2, R.id.row2_icon, R.id.row2_text),
        Triple(R.id.row3, R.id.row3_icon, R.id.row3_text),
    )
  }
}
