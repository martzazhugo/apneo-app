import 'package:flutter/foundation.dart';

import 'booking_store.dart';

class BookingController extends ChangeNotifier {
  BookingController(this._store);

  final BookingStore _store;
  Member? member;
  BookingSnapshot? snapshot;

  Future<void> restore() async {
    final signedIn = await _store.restoredMember();
    if (signedIn != null) await _showBookings(signedIn);
  }

  Future<void> signIn(String username, String password) async =>
      _showBookings(await _store.signIn(username, password));

  Future<void> _showBookings(Member signedIn) async {
    final data = await _store.snapshot(signedIn.id);
    member = signedIn;
    snapshot = data;
    notifyListeners();
  }

  Future<void> signOut() async {
    await _store.signOut();
    member = null;
    snapshot = null;
    notifyListeners();
  }

  Future<void> book(int sessionId) async {
    final signedIn = member!;
    try {
      await _store.book(signedIn.id, sessionId);
    } finally {
      await _showBookings(signedIn);
    }
  }

  Future<void> cancel(int bookingId) async {
    final signedIn = member!;
    try {
      await _store.cancel(signedIn.id, bookingId);
    } finally {
      await _showBookings(signedIn);
    }
  }
}
