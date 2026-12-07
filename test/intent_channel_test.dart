import 'package:arus_freedive/booking_store.dart';
import 'package:arus_freedive/ticket_actions.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Android ticket and share receive the same schedule payload', (
    tester,
  ) async {
    const channel = MethodChannel('id.arusfreedive/intents');
    final calls = <MethodCall>[];
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      return null;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));

    final session = CourseSession(
      id: 1,
      title: 'Dasar Freedive di Kolam',
      type: CourseType.pool,
      venue: 'Kolam Niskala, Jakarta',
      coach: 'Kirana Putri',
      description: 'Sesi kolam untuk pemula.',
      image: 'pool',
      starts: DateTime.utc(2026, 12, 17, 2),
      duration: const Duration(hours: 2),
      capacity: 4,
      attendees: const [],
    );
    final booking = Booking(9, session, false);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => Column(
              children: [
                TextButton(
                  onPressed: () => openTicket(context, booking),
                  child: const Text('Buka tiket'),
                ),
                TextButton(
                  onPressed: () => shareSchedule(context, booking),
                  child: const Text('Bagikan jadwal'),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Buka tiket'));
    await tester.pump();
    await tester.tap(find.text('Bagikan jadwal'));
    await tester.pump();

    const schedule = {
      'title': 'Dasar Freedive di Kolam',
      'schedule': 'Kam, 17 Des 2026, 09.00–11.00 WIB',
      'venue': 'Kolam Niskala, Jakarta',
    };
    expect(calls.map((call) => call.method), ['openTicket', 'shareSchedule']);
    expect(calls.first.arguments, {...schedule, 'code': 'APN-0009'});
    expect(calls.last.arguments, schedule);
  }, variant: TargetPlatformVariant({TargetPlatform.android}));
}
