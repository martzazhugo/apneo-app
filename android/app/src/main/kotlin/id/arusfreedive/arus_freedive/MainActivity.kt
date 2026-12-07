package id.arusfreedive.arus_freedive

import android.content.ActivityNotFoundException
import android.content.Intent
import android.util.Log
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "id.arusfreedive/intents")
            .setMethodCallHandler { call, result ->
                if (call.method !in listOf("openTicket", "shareSchedule")) {
                    result.notImplemented()
                    return@setMethodCallHandler
                }

                val title = call.argument<String>("title")
                val schedule = call.argument<String>("schedule")
                val venue = call.argument<String>("venue")
                if (title.isNullOrBlank() || schedule.isNullOrBlank() || venue.isNullOrBlank()) {
                    result.error("INVALID_SESSION", "Detail sesi belum lengkap.", null)
                    return@setMethodCallHandler
                }

                try {
                    when (call.method) {
                        "openTicket" -> {
                            val code = call.argument<String>("code")
                            if (code.isNullOrBlank()) {
                                result.error("INVALID_TICKET", "Kode tiket belum tersedia.", null)
                                return@setMethodCallHandler
                            }
                            val ticket = Intent(this, TicketActivity::class.java).apply {
                                putExtra(TicketActivity.TITLE, title)
                                putExtra(TicketActivity.SCHEDULE, schedule)
                                putExtra(TicketActivity.VENUE, venue)
                                putExtra(TicketActivity.CODE, code)
                            }
                            startActivity(ticket)
                            Log.i("ApneoIntent", "Explicit Activity requested: TicketActivity")
                        }
                        "shareSchedule" -> {
                            val share = Intent(Intent.ACTION_SEND).apply {
                                type = "text/plain"
                                putExtra(Intent.EXTRA_SUBJECT, title)
                                putExtra(Intent.EXTRA_TEXT, "$title\n$schedule\n$venue")
                            }
                            startActivity(Intent.createChooser(share, "Bagikan jadwal sesi"))
                            Log.i("ApneoIntent", "Implicit share requested: ACTION_SEND text/plain")
                        }
                    }
                    result.success(null)
                } catch (_: ActivityNotFoundException) {
                    result.error("ACTIVITY_UNAVAILABLE", "Aplikasi tujuan tidak tersedia.", null)
                }
            }
    }
}
