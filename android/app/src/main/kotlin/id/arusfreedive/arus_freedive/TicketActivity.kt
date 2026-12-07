package id.arusfreedive.arus_freedive

import android.app.Activity
import android.graphics.Color
import android.graphics.Typeface
import android.graphics.drawable.GradientDrawable
import android.os.Bundle
import android.util.Log
import android.view.ViewGroup.LayoutParams.MATCH_PARENT
import android.view.ViewGroup.LayoutParams.WRAP_CONTENT
import android.widget.Button
import android.widget.LinearLayout
import android.widget.ScrollView
import android.widget.TextView

class TicketActivity : Activity() {
    companion object {
        const val TITLE = "id.arusfreedive.TITLE"
        const val SCHEDULE = "id.arusfreedive.SCHEDULE"
        const val VENUE = "id.arusfreedive.VENUE"
        const val CODE = "id.arusfreedive.CODE"
    }

    private val paperColor = Color.rgb(244, 247, 243)
    private val ink = Color.rgb(16, 44, 42)
    private val green = Color.rgb(201, 242, 148)

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        val title = intent.getStringExtra(TITLE)
        val schedule = intent.getStringExtra(SCHEDULE)
        val venue = intent.getStringExtra(VENUE)
        val code = intent.getStringExtra(CODE)
        if (title == null || schedule == null || venue == null || code == null) {
            finish()
            return
        }

        val body = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            setPadding(dp(24), dp(24), dp(24), dp(32))
        }
        val root = ScrollView(this).apply {
            setBackgroundColor(paperColor)
            fitsSystemWindows = true
            isFillViewport = true
            addView(body, MATCH_PARENT, MATCH_PARENT)
        }
        setContentView(root)
        Log.i("ApneoIntent", "TicketActivity received session extras")

        body.addView(label("APNEO", 15f, ink, true))
        body.addView(label("Tiket sesi", 36f, ink, true, top = 16, bottom = 24))

        val ticket = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            background = rounded(ink, 24)
            setPadding(dp(24), dp(24), dp(24), dp(24))
        }
        body.addView(ticket, MATCH_PARENT, WRAP_CONTENT)
        ticket.addView(label("BOOKING BERHASIL", 12f, green, true))
        ticket.addView(label(title, 27f, Color.WHITE, true, top = 12))
        ticket.addView(label(schedule, 16f, Color.WHITE, top = 20))
        ticket.addView(label(venue, 16f, Color.WHITE, top = 6))
        ticket.addView(label("KODE BOOKING", 12f, green, true, top = 22))
        ticket.addView(label(code, 22f, Color.WHITE, true, top = 4))

        body.addView(Button(this).apply {
            text = "Kembali ke booking"
            isAllCaps = false
            setTextColor(ink)
            setTypeface(typeface, Typeface.BOLD)
            background = rounded(green, 16)
            minHeight = dp(52)
            layoutParams = LinearLayout.LayoutParams(MATCH_PARENT, WRAP_CONTENT).apply {
                topMargin = dp(24)
            }
            setOnClickListener { finish() }
        })
    }

    private fun label(
        value: String, size: Float, color: Int, bold: Boolean = false, top: Int = 0, bottom: Int = 0
    ) = TextView(this).apply {
        text = value
        textSize = size
        setTextColor(color)
        if (bold) setTypeface(typeface, Typeface.BOLD)
        setPadding(0, dp(top), 0, dp(bottom))
    }

    private fun rounded(color: Int, radius: Int) = GradientDrawable().apply {
        setColor(color)
        cornerRadius = dp(radius).toFloat()
    }

    private fun dp(value: Int) = (value * resources.displayMetrics.density + 0.5f).toInt()
}
