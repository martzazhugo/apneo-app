import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

import 'booking_controller.dart';
import 'booking_store.dart';
import 'club_pages.dart';
import 'design.dart';
import 'login.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final factory = kIsWeb ? databaseFactoryFfiWeb : databaseFactory;
  runApp(ArusApp(store: BookingStore(factory)));
}

class ArusApp extends StatefulWidget {
  const ArusApp({super.key, required this.store});

  final BookingStore store;

  @override
  State<ArusApp> createState() => _ArusAppState();
}

class _ArusAppState extends State<ArusApp> {
  late final _controller = BookingController(widget.store);
  late Future<void> _loading = _controller.restore();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'APNEO',
    debugShowCheckedModeBanner: false,
    theme: arusTheme(),
    home: FutureBuilder<void>(
      future: _loading,
      builder: (context, boot) {
        if (boot.connectionState != ConnectionState.done) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (boot.hasError) {
          debugPrint('Database startup: ${boot.error}');
          return Scaffold(
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: EmptyPanel(
                  Icons.storage_outlined,
                  'Data belum bisa dibuka',
                  'Coba buka lagi, ya.',
                  action: FilledButton(
                    onPressed: () =>
                        setState(() => _loading = _controller.restore()),
                    child: const Text('Coba lagi'),
                  ),
                ),
              ),
            ),
          );
        }
        return ListenableBuilder(
          listenable: _controller,
          builder: (context, _) {
            if (_controller.member == null) {
              return LoginPage(signIn: _controller.signIn);
            }
            return ClubShell(controller: _controller);
          },
        );
      },
    ),
  );
}
