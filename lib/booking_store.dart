import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:sqflite/sqflite.dart';

enum CourseType {
  pool('Kolam'),
  openWater('Laut'),
  dry('Latihan kering');

  const CourseType(this.label);
  final String label;
}

const _studioVenue = 'Studio APNEO, Jakarta';

class Member {
  const Member(this.id, this.username, this.name, this.level);

  factory Member.fromRow(Map<String, Object?> row) => Member(
    row['id'] as int,
    row['username'] as String,
    row['name'] as String,
    row['level'] as String,
  );

  final int id;
  final String username;
  final String name;
  final String level;

  String get firstName => name.split(' ').first;
}

class CourseSession {
  const CourseSession({
    required this.id,
    required this.title,
    required this.type,
    required this.venue,
    required this.coach,
    required this.description,
    required this.image,
    required this.starts,
    required this.duration,
    required this.capacity,
    required this.attendees,
  });

  factory CourseSession.fromRow(
    Map<String, Object?> row,
    List<Member> attendees,
  ) => CourseSession(
    id: row['id'] as int,
    title: row['title'] as String,
    type: CourseType.values.byName(row['type'] as String),
    venue: row['venue'] as String,
    coach: row['coach'] as String,
    description: row['description'] as String,
    image: row['image'] as String,
    starts: DateTime.fromMillisecondsSinceEpoch(
      row['starts'] as int,
      isUtc: true,
    ),
    duration: Duration(minutes: row['minutes'] as int),
    capacity: row['capacity'] as int,
    attendees: List.unmodifiable(attendees),
  );

  final int id;
  final String title;
  final CourseType type;
  final String venue;
  final String coach;
  final String description;
  final String image;
  final DateTime starts;
  final Duration duration;
  final int capacity;
  final List<Member> attendees;

  DateTime get ends => starts.add(duration);
  int get remaining => capacity - attendees.length;
  String get asset => 'assets/photos/$image.jpg';
  String get schedule =>
      '${formatDay(starts)}, ${formatClock(starts)}–${formatClock(ends)} WIB';
}

class Booking {
  const Booking(this.id, this.session, this.cancelled);

  final int id;
  final CourseSession session;
  final bool cancelled;

  String get code => 'APN-${id.toString().padLeft(4, '0')}';
  bool get isActive => !cancelled && session.ends.isAfter(DateTime.now());
}

class BookingSnapshot {
  const BookingSnapshot(this.sessions, this.bookings);

  final List<CourseSession> sessions;
  final List<Booking> bookings;

  Iterable<CourseSession> get upcoming =>
      sessions.where((session) => session.starts.isAfter(DateTime.now()));
  Iterable<Booking> get active => bookings.where((booking) => booking.isActive);
  Iterable<Booking> get history =>
      bookings.reversed.where((booking) => !booking.isActive);

  Booking? bookingFor(int sessionId) =>
      active.where((booking) => booking.session.id == sessionId).firstOrNull;
}

class BookingIssue implements Exception {
  const BookingIssue(this.message);
  final String message;
}

class BookingStore {
  BookingStore(this._factory);

  final DatabaseFactory _factory;
  Future<Database>? _opening;

  Future<Database> get _db async {
    try {
      return await (_opening ??= _factory.openDatabase(
        'arus_freedive.db',
        options: OpenDatabaseOptions(
          version: 3,
          onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
          onCreate: _create,
          onUpgrade: (db, oldVersion, _) async {
            if (oldVersion < 3) {
              await db.update(
                'sessions',
                {'venue': _studioVenue},
                where: 'venue IN (?, ?)',
                whereArgs: [
                  'Studio Arus, Jakarta',
                  'Studio Temu Apnea, Jakarta',
                ],
              );
            }
          },
        ),
      ));
    } catch (_) {
      _opening = null;
      rethrow;
    }
  }

  Future<Member?> restoredMember() async {
    final db = await _db;
    final rows = await db.rawQuery('''
      SELECT members.* FROM signed_in
      JOIN members ON members.id = signed_in.member_id
      WHERE signed_in.id = 1
    ''');
    return rows.isEmpty ? null : Member.fromRow(rows.single);
  }

  Future<Member> signIn(String username, String password) async {
    final db = await _db;
    final rows = await db.query(
      'members',
      where: 'username = ?',
      whereArgs: [username.trim().toLowerCase()],
    );
    if (rows.isEmpty ||
        rows.single['password_hash'] !=
            _hash(rows.single['username'] as String, password)) {
      throw const BookingIssue('Username atau kata sandi salah.');
    }
    final member = Member.fromRow(rows.single);
    await db.insert('signed_in', {
      'id': 1,
      'member_id': member.id,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
    return member;
  }

  Future<void> signOut() async {
    final db = await _db;
    await db.delete('signed_in', where: 'id = 1');
  }

  Future<BookingSnapshot> snapshot(int memberId) async {
    final db = await _db;
    return db.transaction((txn) async {
      final attendees = <int, List<Member>>{};
      final confirmed = await txn.rawQuery('''
        SELECT members.*, bookings.session_id FROM bookings
        JOIN members ON members.id = bookings.member_id
        WHERE bookings.cancelled = 0 ORDER BY bookings.id
      ''');
      for (final row in confirmed) {
        (attendees[row['session_id'] as int] ??= []).add(Member.fromRow(row));
      }
      final sessions = [
        for (final row in await txn.query('sessions', orderBy: 'starts, id'))
          CourseSession.fromRow(row, attendees[row['id'] as int] ?? const []),
      ];
      final byId = {for (final session in sessions) session.id: session};
      final rows = await txn.rawQuery(
        '''
        SELECT bookings.* FROM bookings JOIN sessions ON sessions.id = bookings.session_id
        WHERE member_id = ? ORDER BY sessions.starts, bookings.id
      ''',
        [memberId],
      );
      return BookingSnapshot(sessions, [
        for (final row in rows)
          Booking(
            row['id'] as int,
            byId[row['session_id']]!,
            row['cancelled'] == 1,
          ),
      ]);
    });
  }

  Future<void> book(int memberId, int sessionId) async {
    final db = await _db;
    await db.transaction((txn) async {
      final session = (await txn.query(
        'sessions',
        where: 'id = ?',
        whereArgs: [sessionId],
      )).firstOrNull;
      if (session == null ||
          (session['starts'] as int) <= DateTime.now().millisecondsSinceEpoch) {
        throw const BookingIssue('Booking untuk sesi ini sudah ditutup.');
      }
      final attendees = await txn.query(
        'bookings',
        columns: ['member_id'],
        where: 'session_id = ? AND cancelled = 0',
        whereArgs: [sessionId],
      );
      if (attendees.any((row) => row['member_id'] == memberId)) {
        throw const BookingIssue('Kamu sudah memiliki tiket untuk sesi ini.');
      }
      if (attendees.length >= (session['capacity'] as int)) {
        throw const BookingIssue('Slot sesi ini sudah penuh.');
      }
      await txn.insert('bookings', {
        'session_id': sessionId,
        'member_id': memberId,
      });
    });
  }

  Future<void> cancel(int memberId, int bookingId) async {
    final db = await _db;
    final count = await db.update(
      'bookings',
      {'cancelled': 1},
      where: '''
      id = ? AND member_id = ? AND cancelled = 0 AND session_id IN
      (SELECT id FROM sessions WHERE starts > ?)
    ''',
      whereArgs: [bookingId, memberId, DateTime.now().millisecondsSinceEpoch],
    );
    if (count == 0) {
      throw const BookingIssue('Booking ini sudah tidak dapat dibatalkan.');
    }
  }

  static String _hash(String username, String password) => sha256
      .convert(utf8.encode('arus-demo-v1|$username|$password'))
      .toString();

  static Future<void> _create(Database db, int version) async {
    await db.execute('''
      CREATE TABLE members (
        id INTEGER PRIMARY KEY, username TEXT NOT NULL UNIQUE, name TEXT NOT NULL,
        level TEXT NOT NULL, password_hash TEXT
      )
    ''');
    await db.execute('''
      CREATE TABLE sessions (
        id INTEGER PRIMARY KEY, title TEXT NOT NULL, type TEXT NOT NULL,
        venue TEXT NOT NULL, coach TEXT NOT NULL, description TEXT NOT NULL, image TEXT NOT NULL,
        starts INTEGER NOT NULL, minutes INTEGER NOT NULL, capacity INTEGER NOT NULL CHECK(capacity > 0)
      )
    ''');
    await db.execute('''
      CREATE TABLE bookings (
        id INTEGER PRIMARY KEY AUTOINCREMENT, session_id INTEGER NOT NULL REFERENCES sessions(id),
        member_id INTEGER NOT NULL REFERENCES members(id),
        cancelled INTEGER NOT NULL DEFAULT 0 CHECK(cancelled IN (0, 1))
      )
    ''');
    await db.execute(
      'CREATE UNIQUE INDEX active_booking ON bookings (session_id, member_id) WHERE cancelled = 0',
    );
    await db.execute('''
      CREATE TABLE signed_in (
        id INTEGER PRIMARY KEY CHECK(id = 1), member_id INTEGER NOT NULL REFERENCES members(id)
      )
    ''');

    final seed = db.batch();
    const members = [
      ('raka', 'Raka Pratama', 'Pemula'),
      ('naya', 'Naya Adiningrum', 'Level 1'),
      ('lia', 'Lia Mahendra', 'Pemula'),
      ('dio', 'Dio Ramadhan', 'Level 1'),
      ('tara', 'Tara Wibawa', 'Level 1'),
    ];
    for (final (index, (username, name, level)) in members.indexed) {
      seed.insert('members', {
        'id': index + 1,
        'username': username,
        'name': name,
        'level': level,
        'password_hash': index < 2 ? _hash(username, 'arus123') : null,
      });
    }

    final today = _wib(DateTime.now());
    const slots = [
      (
        1,
        'Dasar Freedive di Kolam',
        CourseType.pool,
        'Kolam Niskala, Jakarta',
        'Kirana Putri',
        'Sesi pengenalan freediving di kolam untuk pemula. Instruktur mendampingi latihan orientasi air, teknik dasar, dan komunikasi dengan buddy.',
        'pool',
        10,
        9,
        120,
        4,
      ),
      (
        2,
        'Sesi Laut Pulau Pramuka',
        CourseType.openWater,
        'Pulau Pramuka, Kepulauan Seribu',
        'Bayu Akmal',
        'Sesi laut bersama instruktur untuk peserta yang sudah terbiasa di kolam. Registrasi peserta dilakukan di dermaga sebelum briefing.',
        'ocean',
        12,
        8,
        180,
        6,
      ),
      (
        3,
        'Penguatan Teknik di Kolam',
        CourseType.pool,
        'Kolam Niskala, Jakarta',
        'Kirana Putri',
        'Sesi evaluasi teknik gerak dan posisi tubuh di kolam. Instruktur memberi umpan balik per peserta.',
        'training',
        14,
        10,
        120,
        3,
      ),
      (
        4,
        'Lokakarya Perlengkapan',
        CourseType.dry,
        _studioVenue,
        'Mira Aditya',
        'Sesi teori di studio untuk mengenali perlengkapan freediving, cara merawatnya, dan peran buddy saat latihan.',
        'dry',
        16,
        15,
        90,
        8,
      ),
      (
        5,
        'Freedive Pesisir Sangiang',
        CourseType.openWater,
        'Pantai Sangiang, Banten',
        'Bayu Akmal',
        'Sesi pesisir untuk peserta tingkat dasar dengan pendampingan instruktur. Titik berkumpul berada di area registrasi pantai.',
        'coast',
        19,
        8,
        180,
        5,
      ),
      (
        6,
        'Orientasi Freediving',
        CourseType.pool,
        'Kolam Niskala, Jakarta',
        'Mira Aditya',
        'Sesi pengenalan lingkungan latihan dan perlengkapan freediving.',
        'depth',
        -7,
        9,
        90,
        6,
      ),
    ];
    for (final (
          id,
          title,
          type,
          venue,
          coach,
          description,
          image,
          day,
          hour,
          minutes,
          capacity,
        )
        in slots) {
      seed.insert('sessions', {
        'id': id,
        'title': title,
        'type': type.name,
        'venue': venue,
        'coach': coach,
        'description': description,
        'image': image,
        'minutes': minutes,
        'capacity': capacity,
        'starts': DateTime.utc(
          today.year,
          today.month,
          today.day + day,
          hour - 7,
        ).millisecondsSinceEpoch,
      });
    }
    for (final (sessionId, memberId) in [
      (1, 3),
      (1, 4),
      (2, 4),
      (3, 3),
      (3, 4),
      (3, 5),
      (5, 5),
      (6, 1),
    ]) {
      seed.insert('bookings', {'session_id': sessionId, 'member_id': memberId});
    }
    await seed.commit(noResult: true);
  }
}

DateTime _wib(DateTime date) => date.toUtc().add(const Duration(hours: 7));

String formatDay(DateTime date, {bool weekday = true}) {
  final local = _wib(date);
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];
  const days = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
  final prefix = weekday ? '${days[local.weekday - 1]}, ' : '';
  return '$prefix${local.day} ${months[local.month - 1]} ${local.year}';
}

String formatClock(DateTime date) {
  final local = _wib(date);
  return '${local.hour.toString().padLeft(2, '0')}.${local.minute.toString().padLeft(2, '0')}';
}
