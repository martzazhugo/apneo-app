import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'booking_store.dart';
import 'design.dart';

const _channel = MethodChannel('id.arusfreedive/intents');
bool get _isAndroid =>
    !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

Map<String, String> _payload(Booking booking) => {
  'title': booking.session.title,
  'schedule': booking.session.schedule,
  'venue': booking.session.venue,
};

Future<void> openTicket(BuildContext context, Booking booking) async {
  if (!_isAndroid) {
    await Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => _TicketPreview(booking)));
    return;
  }
  try {
    await _channel.invokeMethod<void>('openTicket', {
      ..._payload(booking),
      'code': booking.code,
    });
  } catch (error) {
    if (context.mounted) {
      _showNotice(context, 'Tiket belum bisa dibuka. Coba lagi.');
    }
    debugPrint('openTicket: $error');
  }
}

Future<void> shareSchedule(BuildContext context, Booking booking) async {
  try {
    if (_isAndroid) {
      await _channel.invokeMethod<void>('shareSchedule', _payload(booking));
    } else {
      await Clipboard.setData(
        ClipboardData(text: _payload(booking).values.join('\n')),
      );
      if (context.mounted) {
        _showNotice(context, 'Jadwal sudah disalin.');
      }
    }
  } catch (error) {
    if (context.mounted) {
      _showNotice(context, 'Jadwal belum bisa dibagikan. Coba lagi.');
    }
    debugPrint('shareSchedule: $error');
  }
}

void _showNotice(BuildContext context, String message) =>
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));

class _TicketPreview extends StatelessWidget {
  const _TicketPreview(this.booking);

  final Booking booking;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      leading: IconButton(
        tooltip: 'Kembali',
        icon: const Icon(Icons.arrow_back_rounded),
        onPressed: () => Navigator.maybePop(context),
      ),
      title: const Text('Tiket sesi'),
    ),
    body: Align(
      alignment: Alignment.topCenter,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(25),
                decoration: BoxDecoration(
                  color: ink,
                  borderRadius: BorderRadius.circular(26),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Brand(onPhoto: true),
                    const SizedBox(height: 27),
                    const StatusPill(
                      'Terkonfirmasi',
                      background: lime,
                      foreground: ink,
                      icon: Icons.check_rounded,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      booking.session.title,
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 16),
                    IconLine(
                      Icons.calendar_today_outlined,
                      booking.session.schedule,
                      color: Colors.white,
                    ),
                    const SizedBox(height: 8),
                    IconLine(
                      Icons.location_on_outlined,
                      booking.session.venue,
                      color: Colors.white,
                    ),
                    const SizedBox(height: 22),
                    const Divider(color: Color(0x556B9C8C)),
                    const SizedBox(height: 12),
                    const Text('Kode booking', style: TextStyle(color: lime)),
                    Text(
                      booking.code,
                      style: const TextStyle(
                        fontSize: 23,
                        letterSpacing: 1.8,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 17),
              FilledButton.icon(
                onPressed: () => shareSchedule(context, booking),
                icon: const Icon(Icons.copy_rounded),
                label: const Text('Salin jadwal'),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
