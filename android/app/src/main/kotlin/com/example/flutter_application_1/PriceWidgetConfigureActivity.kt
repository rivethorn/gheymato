package com.rivethorn.gheymato

import android.app.Activity
import android.appwidget.AppWidgetManager
import android.graphics.Typeface
import android.os.Build
import android.os.Bundle
import android.text.Editable
import android.text.TextWatcher
import android.view.View
import android.view.ViewGroup
import android.widget.BaseAdapter
import android.widget.EditText
import android.widget.ImageView
import android.widget.LinearLayout
import android.widget.ListView
import android.widget.TextView
import org.json.JSONObject

/**
 * Price picker / editor for the 2x2 home-screen widget. Declared as the
 * provider's `configure` activity, so the launcher starts it when the widget
 * is placed AND whenever the user long-presses a placed widget and picks
 * "Edit price" from the context menu. Lets each widget instance
 * independently choose which price to display.
 *
 * UI is built programmatically in English only.
 */
class PriceWidgetConfigureActivity : Activity() {

    private data class Row(val name: String, val symbol: String, val price: String)

    private var appWidgetId = AppWidgetManager.INVALID_APPWIDGET_ID

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)

        // Per AppWidget docs: always return CANCELED until a selection is made.
        setResult(RESULT_CANCELED)

        appWidgetId = intent?.extras?.getInt(
            AppWidgetManager.EXTRA_APPWIDGET_ID,
            AppWidgetManager.INVALID_APPWIDGET_ID,
        ) ?: AppWidgetManager.INVALID_APPWIDGET_ID

        if (appWidgetId == AppWidgetManager.INVALID_APPWIDGET_ID) {
            finish()
            return
        }

        val rows = mutableListOf<Row>()
        val marketJson = getSharedPreferences(
            PriceWidgetProvider.PREFS_NAME,
            MODE_PRIVATE,
        ).getString(PriceWidgetProvider.MARKET_DATA_KEY, null)

        if (marketJson != null) {
            for (item: JSONObject in PriceWidgetProvider.listItems(marketJson)) {
                rows.add(
                    Row(
                        name = item.optString("name_en", ""),
                        symbol = item.optString("symbol", ""),
                        price = PriceWidgetProvider.formatPrice(item.opt("price")),
                    ),
                )
            }
        }

        val root = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            setBackgroundColor(colorOf(R.color.widget_picker_background))
            setPadding(dp(20), dp(24), dp(20), dp(16))
        }

        val title = TextView(this).apply {
            text = if (rows.isEmpty()) {
                "No prices available yet.\n\nOpen the Gheymato app once to load prices, then long-press the widget and pick \"Edit price\" to choose one."
            } else {
                "Choose a price for this widget"
            }
            textSize = 17f
            setTypeface(typeface, Typeface.BOLD)
            setTextColor(colorOf(R.color.widget_text_primary))
        }
        root.addView(title)

        if (rows.isEmpty()) {
            val close = TextView(this).apply {
                text = "Close"
                textSize = 16f
                setTypeface(typeface, Typeface.BOLD)
                setTextColor(colorOf(R.color.widget_change_up))
                setPadding(0, dp(24), 0, 0)
                gravity = gravity or android.view.Gravity.CENTER
                setOnClickListener {
                    // Finish with RESULT_OK so a launcher running us as the
                    // placement-time configure flow still keeps the new
                    // widget (it will show the placeholder) instead of
                    // canceling the whole placement.
                    PriceWidgetProvider.renderWidget(
                        applicationContext,
                        AppWidgetManager.getInstance(applicationContext),
                        appWidgetId,
                    )
                    setResult(
                        RESULT_OK,
                        intent.putExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, appWidgetId),
                    )
                    finish()
                }
            }
            root.addView(close)
        } else {
            val allRows = rows.toList()
            val shown = mutableListOf<Row>().apply { addAll(rows) }

            val list = ListView(this).apply {
                divider = null
                adapter = object : BaseAdapter() {
                    override fun getCount(): Int = shown.size
                    override fun getItem(position: Int): Row = shown[position]
                    override fun getItemId(position: Int): Long = position.toLong()

                    override fun getView(position: Int, convertView: View?, parent: ViewGroup): View {
                        val row = shown[position]
                        // Row: [icon] [name / symbol · price]
                        val itemRoot = (convertView as? LinearLayout) ?: LinearLayout(context).apply {
                            orientation = LinearLayout.HORIZONTAL
                            gravity = android.view.Gravity.CENTER_VERTICAL
                            setPadding(dp(8), dp(10), dp(8), dp(10))

                            val iconView = ImageView(context).apply {
                                id = android.R.id.icon
                                layoutParams = LinearLayout.LayoutParams(dp(38), dp(38)).apply {
                                    marginEnd = dp(12)
                                }
                            }
                            addView(iconView)

                            addView(LinearLayout(context).apply {
                                orientation = LinearLayout.VERTICAL
                                addView(TextView(context).apply { id = android.R.id.text1 })
                                addView(TextView(context).apply { id = android.R.id.text2 })
                            })
                        }
                        val iconView = itemRoot.findViewById<ImageView>(android.R.id.icon)
                        val nameView = itemRoot.findViewById<TextView>(android.R.id.text1)
                        val subView = itemRoot.findViewById<TextView>(android.R.id.text2)

                        iconView.setImageResource(PriceWidgetProvider.iconResFor(row.symbol))
                        nameView.text = row.name
                        nameView.textSize = 16f
                        nameView.setTypeface(nameView.typeface, Typeface.BOLD)
                        nameView.setTextColor(colorOf(R.color.widget_text_primary))
                        subView.text = "${row.symbol} · \$${row.price}"
                        subView.textSize = 13f
                        subView.setTextColor(colorOf(R.color.widget_text_secondary))
                        return itemRoot
                    }
                }
                setOnItemClickListener { _, _, position, _ ->
                    val prefs = getSharedPreferences(PriceWidgetProvider.PREFS_NAME, MODE_PRIVATE)
                    prefs.edit()
                        .putString(PriceWidgetProvider.symbolKey(appWidgetId), shown[position].symbol)
                        .apply()

                    // Render the widget with the chosen price and hand the
                    // widget id back to the launcher.
                    PriceWidgetProvider.renderWidget(
                        applicationContext,
                        AppWidgetManager.getInstance(applicationContext),
                        appWidgetId,
                    )
                    setResult(RESULT_OK, intent.putExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, appWidgetId))
                    finish()
                }
            }

            // Live search box filtering by name or symbol.
            val search = EditText(this).apply {
                hint = "Search name or symbol"
                textSize = 15f
                setSingleLine()
                setTextColor(colorOf(R.color.widget_text_primary))
                setHintTextColor(colorOf(R.color.widget_text_secondary))
                setPadding(dp(4), dp(12), dp(4), dp(10))
                addTextChangedListener(object : TextWatcher {
                    override fun beforeTextChanged(s: CharSequence?, start: Int, count: Int, after: Int) {}
                    override fun onTextChanged(s: CharSequence?, start: Int, before: Int, count: Int) {}

                    override fun afterTextChanged(s: Editable?) {
                        val query = s?.toString()?.trim()?.lowercase().orEmpty()
                        shown.clear()
                        shown.addAll(
                            if (query.isEmpty()) allRows
                            else allRows.filter {
                                it.name.lowercase().contains(query) ||
                                    it.symbol.lowercase().contains(query)
                            },
                        )
                        (list.adapter as BaseAdapter).notifyDataSetChanged()
                    }
                })
            }

            root.addView(search)
            root.addView(
                list,
                LinearLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, 0, 1f),
            )
        }

        setContentView(root)
    }

    private fun colorOf(resId: Int): Int =
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) getColor(resId)
        else resources.getColor(resId)

    private fun dp(value: Int): Int =
        (value * resources.displayMetrics.density).toInt()
}
