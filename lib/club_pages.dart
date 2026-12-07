import 'package:flutter/material.dart';

import 'booking_controller.dart';
import 'booking_store.dart';
import 'design.dart';
import 'ticket_actions.dart';

class ClubShell extends StatefulWidget {
  const ClubShell({super.key, required this.controller});

  final BookingController controller;

  @override
  State<ClubShell> createState() => _ClubShellState();
}

class _ClubShellState extends State<ClubShell> {
  int _page = 0;

  void _select(int index) => setState(() => _page = index);

  void _details(int id) => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => SessionDetails(controller: widget.controller, id: id),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final account = widget.controller.member!;
    final data = widget.controller.snapshot!;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1060),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Brand(),
                    IconButton(
                      tooltip: 'Buka profil',
                      onPressed: () => _select(3),
                      icon: CircleAvatar(
                        backgroundColor: soft,
                        foregroundColor: forest,
                        child: Text(
                          initials(account.name),
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: IndexedStack(
                index: _page,
                sizing: StackFit.expand,
                children: [
                  _Home(
                    account,
                    data,
                    onViewAll: () => _select(1),
                    onDetails: _details,
                    onBookings: () => _select(2),
                  ),
                  _SessionList(data.upcoming.toList(), onDetails: _details),
                  _MyBookings(
                    data,
                    onExplore: () => _select(1),
                    onDetails: _details,
                  ),
                  _Profile(account, onSignOut: widget.controller.signOut),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: line)),
        ),
        child: SafeArea(
          top: false,
          child: Align(
            alignment: Alignment.topCenter,
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 670),
              child: NavigationBar(
                height: 68,
                elevation: 0,
                backgroundColor: Colors.white,
                indicatorColor: lime,
                selectedIndex: _page,
                onDestinationSelected: _select,
                destinations: const [
                  NavigationDestination(
                    icon: Icon(Icons.home_outlined),
                    selectedIcon: Icon(Icons.home_rounded),
                    label: 'Beranda',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.calendar_today_outlined),
                    selectedIcon: Icon(Icons.calendar_today_rounded),
                    label: 'Sesi',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.confirmation_number_outlined),
                    selectedIcon: Icon(Icons.confirmation_number_rounded),
                    label: 'Booking',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.person_outline_rounded),
                    selectedIcon: Icon(Icons.person_rounded),
                    label: 'Profil',
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PageBody extends StatelessWidget {
  const _PageBody({required this.storageKey, required this.children});

  final String storageKey;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    key: PageStorageKey(storageKey),
    padding: const EdgeInsets.fromLTRB(20, 12, 20, 26),
    child: Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1060),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children,
        ),
      ),
    ),
  );
}

class _Home extends StatelessWidget {
  const _Home(
    this.member,
    this.data, {
    required this.onViewAll,
    required this.onDetails,
    required this.onBookings,
  });

  final Member member;
  final BookingSnapshot data;
  final VoidCallback onViewAll;
  final ValueChanged<int> onDetails;
  final VoidCallback onBookings;

  @override
  Widget build(BuildContext context) => _PageBody(
    storageKey: 'home',
    children: [
      ClipRRect(
        borderRadius: BorderRadius.circular(25),
        child: Stack(
          children: [
            const Positioned.fill(
              child: Photo(
                'assets/photos/ocean.jpg',
                alignment: Alignment(0.60, -0.30),
              ),
            ),
            const Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Color(0xF20A2529),
                      Color(0xBF0A2529),
                      Color(0x080A2529),
                    ],
                    stops: [0, 0.46, 1],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(23, 24, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Hai, ${member.firstName}!',
                    style: const TextStyle(
                      color: lime,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Mau freedive\nkapan?',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 42,
                      height: 0.98,
                      letterSpacing: -2,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 18),
                  FilledButton.icon(
                    onPressed: onViewAll,
                    style: FilledButton.styleFrom(
                      backgroundColor: lime,
                      foregroundColor: ink,
                      minimumSize: const Size(0, 44),
                    ),
                    label: const Text('Cari sesi'),
                    icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                    iconAlignment: IconAlignment.end,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 14),
      Row(
        children: [
          Expanded(
            child: _SummaryTile(
              Icons.confirmation_number_outlined,
              data.active.length,
              'Booking aktif',
              onBookings,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _SummaryTile(
              Icons.check_circle_outline_rounded,
              data.history.where((row) => !row.cancelled).length,
              'Sesi selesai',
              onBookings,
            ),
          ),
        ],
      ),
      const SizedBox(height: 23),
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Text(
              'Sesi terdekat',
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
          TextButton(onPressed: onViewAll, child: const Text('Lihat semua')),
        ],
      ),
      const SizedBox(height: 5),
      _SessionGrid(
        sessions: data.upcoming.take(2).toList(),
        onDetails: onDetails,
      ),
    ],
  );
}

class _SummaryTile extends StatelessWidget {
  const _SummaryTile(this.icon, this.count, this.label, this.onTap);

  final IconData icon;
  final int count;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(18),
      side: const BorderSide(color: line),
    ),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Padding(
        padding: const EdgeInsets.all(13),
        child: Row(
          children: [
            CircleAvatar(
              radius: 17,
              backgroundColor: soft,
              foregroundColor: forest,
              child: Icon(icon, size: 17),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$count',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      height: 1,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    label,
                    style: const TextStyle(color: muted, fontSize: 12),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _SessionList extends StatefulWidget {
  const _SessionList(this.sessions, {required this.onDetails});

  final List<CourseSession> sessions;
  final ValueChanged<int> onDetails;

  @override
  State<_SessionList> createState() => _SessionListState();
}

class _SessionListState extends State<_SessionList> {
  CourseType? _category;
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = _search.text.trim().toLowerCase();
    final shown = widget.sessions
        .where(
          (session) =>
              (_category == null || _category == session.type) &&
              '${session.title} ${session.venue} ${session.coach}'
                  .toLowerCase()
                  .contains(query),
        )
        .toList();
    return _PageBody(
      storageKey: 'all-sessions',
      children: [
        Text('Cari sesi', style: Theme.of(context).textTheme.headlineLarge),
        const SizedBox(height: 17),
        TextField(
          controller: _search,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            labelText: 'Cari sesi, lokasi, atau instruktur',
            prefixIcon: const Icon(Icons.search_rounded),
            suffixIcon: query.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Hapus pencarian',
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () {
                      _search.clear();
                      setState(() {});
                    },
                  ),
          ),
        ),
        const SizedBox(height: 9),
        Wrap(
          spacing: 7,
          runSpacing: 2,
          children: [
            for (final category in [null, ...CourseType.values])
              ChoiceChip(
                label: Text(category?.label ?? 'Semua'),
                selected: category == _category,
                showCheckmark: false,
                labelStyle: TextStyle(
                  color: category == _category ? Colors.white : ink,
                  fontWeight: FontWeight.w700,
                ),
                onSelected: (_) => setState(() => _category = category),
              ),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          '${shown.length} sesi',
          style: const TextStyle(color: muted, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 12),
        if (shown.isEmpty)
          const EmptyPanel(
            Icons.search_off_rounded,
            'Sesi tidak ditemukan',
            'Coba kata kunci atau kategori lain.',
          )
        else
          _SessionGrid(sessions: shown, onDetails: widget.onDetails),
      ],
    );
  }
}

class _SessionGrid extends StatelessWidget {
  const _SessionGrid({required this.sessions, required this.onDetails});

  final List<CourseSession> sessions;
  final ValueChanged<int> onDetails;

  @override
  Widget build(BuildContext context) {
    if (sessions.isEmpty) {
      return const EmptyPanel(
        Icons.event_outlined,
        'Jadwal belum tersedia',
        'Sesi baru akan tampil di sini.',
      );
    }
    return LayoutBuilder(
      builder: (context, box) {
        final maxColumns = box.maxWidth >= 920
            ? 3
            : (box.maxWidth >= 560 ? 2 : 1);
        final columns = sessions.length < maxColumns
            ? sessions.length
            : maxColumns;
        final width = (box.maxWidth - (columns - 1) * 14) / columns;
        return Wrap(
          spacing: 14,
          runSpacing: 14,
          children: [
            for (final session in sessions)
              SizedBox(
                width: width,
                child: _SessionCard(session, () => onDetails(session.id)),
              ),
          ],
        );
      },
    );
  }
}

class _SessionCard extends StatelessWidget {
  const _SessionCard(this.session, this.onTap);

  final CourseSession session;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    clipBehavior: Clip.antiAlias,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(21),
      side: const BorderSide(color: line),
    ),
    child: InkWell(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 142,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Photo(session.asset),
                Positioned(
                  top: 11,
                  left: 11,
                  child: StatusPill(
                    session.type.label,
                    background: const Color(0xEDF9FCF9),
                    foreground: ink,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(15, 12, 13, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  session.title,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                IconLine(Icons.calendar_today_outlined, session.schedule),
                const SizedBox(height: 5),
                IconLine(Icons.location_on_outlined, session.venue),
                const SizedBox(height: 10),
                Row(
                  children: [
                    StatusPill(
                      session.remaining == 0
                          ? 'Slot penuh'
                          : '${session.remaining} slot tersisa',
                      icon: Icons.people_outline_rounded,
                      background: session.remaining == 0
                          ? const Color(0xFFF7EBE7)
                          : soft,
                      foreground: session.remaining == 0
                          ? const Color(0xFF814733)
                          : forest,
                    ),
                    const Spacer(),
                    const Icon(
                      Icons.arrow_outward_rounded,
                      color: forest,
                      size: 19,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class _MyBookings extends StatefulWidget {
  const _MyBookings(
    this.data, {
    required this.onExplore,
    required this.onDetails,
  });

  final BookingSnapshot data;
  final VoidCallback onExplore;
  final ValueChanged<int> onDetails;

  @override
  State<_MyBookings> createState() => _MyBookingsState();
}

class _MyBookingsState extends State<_MyBookings> {
  bool _history = false;

  @override
  Widget build(BuildContext context) {
    final items = (_history ? widget.data.history : widget.data.active)
        .toList();
    return _PageBody(
      storageKey: 'my-bookings',
      children: [
        Text('Booking saya', style: Theme.of(context).textTheme.headlineLarge),
        const SizedBox(height: 16),
        Align(
          alignment: Alignment.centerLeft,
          child: SegmentedButton<bool>(
            showSelectedIcon: false,
            style: SegmentedButton.styleFrom(
              selectedBackgroundColor: ink,
              selectedForegroundColor: Colors.white,
              backgroundColor: Colors.white,
            ),
            segments: const [
              ButtonSegment(value: false, label: Text('Akan datang')),
              ButtonSegment(value: true, label: Text('Riwayat')),
            ],
            selected: {_history},
            onSelectionChanged: (selection) =>
                setState(() => _history = selection.single),
          ),
        ),
        const SizedBox(height: 14),
        if (items.isEmpty)
          EmptyPanel(
            Icons.confirmation_number_outlined,
            _history ? 'Belum ada riwayat' : 'Belum ada booking aktif',
            _history
                ? 'Sesi selesai dan booking yang dibatalkan tampil di sini.'
                : 'Cari sesi yang kamu suka dan booking tempatmu.',
            action: _history
                ? null
                : TextButton(
                    onPressed: widget.onExplore,
                    child: const Text('Cari sesi'),
                  ),
          )
        else
          for (final booking in items) ...[
            _BookingCard(
              booking,
              onDetails: () => widget.onDetails(booking.session.id),
            ),
            const SizedBox(height: 12),
          ],
      ],
    );
  }
}

class _BookingCard extends StatelessWidget {
  const _BookingCard(this.booking, {required this.onDetails});

  final Booking booking;
  final VoidCallback onDetails;

  @override
  Widget build(BuildContext context) => Panel(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InkWell(
          onTap: onDetails,
          borderRadius: BorderRadius.circular(13),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox.square(
                dimension: 68,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(13),
                  child: Photo(booking.session.asset),
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      booking.session.title,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      booking.session.schedule,
                      style: const TextStyle(color: muted, fontSize: 13),
                    ),
                    const SizedBox(height: 7),
                    StatusPill(
                      booking.cancelled
                          ? 'Dibatalkan'
                          : (booking.isActive ? 'Terkonfirmasi' : 'Selesai'),
                      background: booking.cancelled
                          ? const Color(0xFFF7EBE7)
                          : soft,
                      foreground: booking.cancelled
                          ? const Color(0xFF814733)
                          : forest,
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: muted),
            ],
          ),
        ),
        if (booking.isActive) ...[
          const SizedBox(height: 13),
          _BookingButtons(booking),
        ],
      ],
    ),
  );
}

class _BookingButtons extends StatelessWidget {
  const _BookingButtons(this.booking);

  final Booking booking;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 9,
    runSpacing: 8,
    children: [
      FilledButton.icon(
        onPressed: () => openTicket(context, booking),
        icon: const Icon(Icons.confirmation_number_outlined),
        label: const Text('Buka tiket'),
      ),
      OutlinedButton.icon(
        onPressed: () => shareSchedule(context, booking),
        icon: const Icon(Icons.ios_share_rounded),
        label: const Text('Bagikan jadwal'),
      ),
    ],
  );
}

class SessionDetails extends StatefulWidget {
  const SessionDetails({super.key, required this.controller, required this.id});

  final BookingController controller;
  final int id;

  @override
  State<SessionDetails> createState() => _SessionDetailsState();
}

class _SessionDetailsState extends State<SessionDetails> {
  bool _busy = false;

  Future<void> _update(Future<void> Function() action, String success) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await action();
      if (mounted) _notice(success);
    } on BookingIssue catch (error) {
      if (mounted) _notice(error.message);
    } catch (error) {
      debugPrint('Booking update: $error');
      if (mounted) _notice('Perubahan belum berhasil. Coba lagi.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _notice(String message) =>
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));

  Future<void> _cancel(Booking booking) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('Batalkan booking?'),
        content: const Text(
          'Slotmu akan tersedia lagi. Booking ini masuk ke riwayat.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: const Text('Kembali'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: const Text('Batalkan booking'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      await _update(
        () => widget.controller.cancel(booking.id),
        'Booking dibatalkan.',
      );
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.controller,
    builder: (context, _) {
      final data = widget.controller.snapshot!;
      final session = data.sessions.firstWhere(
        (session) => session.id == widget.id,
      );
      final booking = data.bookingFor(widget.id);
      final isOpen = session.starts.isAfter(DateTime.now());
      final canBook = isOpen && session.remaining > 0;
      return Scaffold(
        appBar: AppBar(
          leading: IconButton(
            tooltip: 'Kembali',
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: () => Navigator.maybePop(context),
          ),
          title: const Text('Detail sesi'),
        ),
        body: _PageBody(
          storageKey: 'session-${session.id}',
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(23),
              child: SizedBox(
                height: 224,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Photo(session.asset),
                    Positioned(
                      top: 14,
                      left: 14,
                      child: StatusPill(
                        session.type.label,
                        background: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 17),
            Text(
              session.title,
              style: Theme.of(context).textTheme.headlineLarge,
            ),
            const SizedBox(height: 13),
            Panel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  IconLine(Icons.calendar_today_outlined, session.schedule),
                  const SizedBox(height: 9),
                  IconLine(Icons.location_on_outlined, session.venue),
                  const SizedBox(height: 9),
                  IconLine(
                    Icons.person_outline_rounded,
                    'Instruktur ${session.coach}',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 17),
            Text('Tentang sesi', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 5),
            Text(session.description, style: const TextStyle(color: muted)),
            const SizedBox(height: 19),
            Panel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          'Peserta',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ),
                      StatusPill(
                        session.remaining == 0
                            ? 'Slot penuh'
                            : '${session.remaining} slot tersisa',
                      ),
                    ],
                  ),
                  const SizedBox(height: 9),
                  LinearProgressIndicator(
                    value: session.attendees.length / session.capacity,
                    minHeight: 7,
                    borderRadius: BorderRadius.circular(10),
                    backgroundColor: soft,
                    semanticsLabel: 'Slot terisi',
                    semanticsValue:
                        '${session.attendees.length} dari ${session.capacity}',
                  ),
                  const SizedBox(height: 7),
                  Text(
                    '${session.attendees.length} dari ${session.capacity} slot terisi',
                    style: const TextStyle(color: muted, fontSize: 13),
                  ),
                  const SizedBox(height: 12),
                  if (session.attendees.isEmpty)
                    const Text(
                      'Belum ada peserta yang booking.',
                      style: TextStyle(color: muted),
                    ),
                  for (final attendee in session.attendees)
                    ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      leading: CircleAvatar(
                        backgroundColor: soft,
                        foregroundColor: forest,
                        child: Text(
                          initials(attendee.name),
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                      title: Text(attendee.name),
                      trailing: attendee.id == widget.controller.member!.id
                          ? const StatusPill('Kamu')
                          : null,
                    ),
                ],
              ),
            ),
            if (booking != null && isOpen) ...[
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  onPressed: _busy ? null : () => _cancel(booking),
                  style: TextButton.styleFrom(
                    foregroundColor: Theme.of(context).colorScheme.error,
                  ),
                  child: const Text('Batalkan booking'),
                ),
              ),
            ],
          ],
        ),
        bottomNavigationBar: DecoratedBox(
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(top: BorderSide(color: line)),
          ),
          child: SafeArea(
            top: false,
            minimum: const EdgeInsets.fromLTRB(20, 11, 20, 11),
            child: Align(
              heightFactor: 1,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1060),
                child: booking != null
                    ? _BookingButtons(booking)
                    : SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: canBook && !_busy
                              ? () => _update(
                                  () => widget.controller.book(session.id),
                                  'Booking berhasil! Tiketmu sudah siap.',
                                )
                              : null,
                          icon: _busy
                              ? const SizedBox.square(
                                  dimension: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.confirmation_number_outlined),
                          label: Text(
                            !isOpen
                                ? 'Booking sudah tutup'
                                : (canBook ? 'Booking sesi' : 'Slot penuh'),
                          ),
                        ),
                      ),
              ),
            ),
          ),
        ),
      );
    },
  );
}

class _Profile extends StatelessWidget {
  const _Profile(this.account, {required this.onSignOut});

  final Member account;
  final Future<void> Function() onSignOut;

  Future<void> _signOut(BuildContext context) async {
    try {
      await onSignOut();
    } catch (error) {
      debugPrint('Sign out: $error');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Belum bisa keluar. Coba lagi.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) => _PageBody(
    storageKey: 'profile',
    children: [
      Text('Profil', style: Theme.of(context).textTheme.headlineLarge),
      const SizedBox(height: 14),
      Container(
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          color: ink,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 32,
              backgroundColor: lime,
              foregroundColor: ink,
              child: Text(
                initials(account.name),
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    account.name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 23,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    '@${account.username}',
                    style: const TextStyle(color: lime),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 14),
      Panel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.person_outline_rounded),
              title: Text('Jenis akun'),
              subtitle: Text('Anggota klub'),
            ),
            const Divider(color: line),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.waves_rounded),
              title: const Text('Tingkat freediving'),
              subtitle: Text(account.level),
            ),
          ],
        ),
      ),
      const SizedBox(height: 14),
      Align(
        alignment: Alignment.centerLeft,
        child: OutlinedButton.icon(
          onPressed: () => _signOut(context),
          icon: const Icon(Icons.logout_rounded),
          label: const Text('Keluar'),
        ),
      ),
    ],
  );
}
