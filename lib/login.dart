import 'package:flutter/material.dart';

import 'booking_store.dart';
import 'design.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key, required this.signIn});

  final Future<void> Function(String username, String password) signIn;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _form = GlobalKey<FormState>();
  final _username = TextEditingController();
  final _password = TextEditingController();
  bool _hidden = true;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy || !(_form.currentState?.validate() ?? false)) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await widget.signIn(_username.text, _password.text);
    } on BookingIssue catch (issue) {
      if (mounted) setState(() => _error = issue.message);
    } catch (error) {
      debugPrint('Login error: $error');
      if (mounted) setState(() => _error = 'Login belum berhasil. Coba lagi.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 850;
        return SafeArea(
          top: wide,
          child: SingleChildScrollView(
            padding: wide ? const EdgeInsets.all(28) : EdgeInsets.zero,
            child: Align(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: wide ? 1060 : 600,
                  minHeight: wide
                      ? (constraints.maxHeight - 56).clamp(0, 720).toDouble()
                      : 0,
                ),
                child: wide
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(30),
                        child: ColoredBox(
                          color: Colors.white,
                          child: Row(
                            children: [
                              Expanded(
                                flex: 11,
                                child: _LoginPhoto(
                                  height: (constraints.maxHeight - 56)
                                      .clamp(620, 720)
                                      .toDouble(),
                                ),
                              ),
                              Expanded(flex: 9, child: _fields(context, wide)),
                            ],
                          ),
                        ),
                      )
                    : Column(
                        children: [
                          _LoginPhoto(
                            height: 300 + MediaQuery.paddingOf(context).top,
                          ),
                          _fields(context, wide),
                        ],
                      ),
              ),
            ),
          ),
        );
      },
    ),
  );

  Widget _fields(BuildContext context, bool wide) => Padding(
    padding: EdgeInsets.fromLTRB(
      wide ? 46 : 24,
      wide ? 34 : 28,
      wide ? 46 : 24,
      30,
    ),
    child: AutofillGroup(
      child: Form(
        key: _form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Masuk dulu, yuk',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 7),
            const Text(
              'Cari sesi dan booking tempatmu.',
              style: TextStyle(color: muted),
            ),
            const SizedBox(height: 27),
            TextFormField(
              controller: _username,
              enabled: !_busy,
              autofillHints: const [AutofillHints.username],
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Username',
                prefixIcon: Icon(Icons.person_outline_rounded),
              ),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Masukkan username.'
                  : null,
            ),
            const SizedBox(height: 13),
            TextFormField(
              controller: _password,
              enabled: !_busy,
              obscureText: _hidden,
              autofillHints: const [AutofillHints.password],
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _submit(),
              decoration: InputDecoration(
                labelText: 'Kata sandi',
                prefixIcon: const Icon(Icons.lock_outline_rounded),
                suffixIcon: IconButton(
                  tooltip: _hidden
                      ? 'Tampilkan kata sandi'
                      : 'Sembunyikan kata sandi',
                  onPressed: () => setState(() => _hidden = !_hidden),
                  icon: Icon(
                    _hidden
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                  ),
                ),
              ),
              validator: (value) => value == null || value.isEmpty
                  ? 'Masukkan kata sandi.'
                  : null,
            ),
            if (_error case final error?) ...[
              const SizedBox(height: 12),
              Semantics(
                liveRegion: true,
                child: Text(
                  error,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            ],
            const SizedBox(height: 18),
            FilledButton(
              onPressed: _busy ? null : _submit,
              child: _busy
                  ? const SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('Masuk'),
                        SizedBox(width: 9),
                        Icon(Icons.arrow_forward_rounded, size: 18),
                      ],
                    ),
            ),
            const SizedBox(height: 17),
            OutlinedButton.icon(
              onPressed: _busy
                  ? null
                  : () {
                      _username.text = 'raka';
                      _password.text = 'arus123';
                      setState(() => _error = null);
                    },
              icon: const Icon(Icons.bolt_outlined, size: 19),
              label: const Text('Isi akun demo'),
            ),
          ],
        ),
      ),
    ),
  );
}

class _LoginPhoto extends StatelessWidget {
  const _LoginPhoto({required this.height});

  final double height;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: height,
    width: double.infinity,
    child: Stack(
      fit: StackFit.expand,
      children: [
        const Photo(
          'assets/photos/hero.jpg',
          alignment: Alignment(0.25, -0.36),
        ),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0x66051E20), Color(0x00051E20), Color(0xE6052230)],
              stops: [0, 0.4, 1],
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(
            26,
            21 + (height < 420 ? MediaQuery.paddingOf(context).top : 8),
            26,
            24,
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Brand(onPhoto: true),
              Text(
                'Yuk, cari sesi\nfreedive.',
                style: TextStyle(
                  fontSize: 44,
                  height: 0.98,
                  letterSpacing: -2,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
