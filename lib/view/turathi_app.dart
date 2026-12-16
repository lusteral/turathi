import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'data.dart';
import 'widgets.dart';
import 'home.dart';
import 'screens.dart';

class TurathiApp extends StatelessWidget {
  const TurathiApp({super.key});
  @override
  Widget build(BuildContext context) => ValueListenableBuilder<Locale>(
    valueListenable: appLocale,
    builder: (_, locale, _) => MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'تراثي',
      locale: locale,
      supportedLocales: const [Locale('ar'), Locale('en')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: gold),
        scaffoldBackgroundColor: Colors.white,
        fontFamily: 'Cairo',
      ),
      home: const SplashScreen(),
    ),
  );
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Timer? timer;
  @override
  void initState() {
    super.initState();
    timer = Timer(const Duration(seconds: 2), () {
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => LoginScreen(state: AppState())),
        );
      }
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xffc88829), Color(0xffe8b258), Color(0xfff8efd9)],
          stops: [0, .48, 1],
        ),
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset('image/1.png', width: 230),
            const Text('اكتشف أبرز المناطق', style: TextStyle(color: brown)),
            const SizedBox(height: 12),
            const Text('━━━━  ◆  ━━━━', style: TextStyle(color: brown, fontSize: 10)),
          ],
        ),
      ),
    ),
  );
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, required this.state});
  final AppState state;
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final form = GlobalKey<FormState>();
  bool hidden = true;
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xfff8eed6),
    body: SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(28),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Form(
              key: form,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Image.asset('image/1.png', height: 160),
                  const SizedBox(height: 28),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(34)),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  const Text('البريد الإلكتروني', textAlign: TextAlign.start, style: TextStyle(color: brown)),
                  CustomTextField(
                    label: 'اسم المستخدم أو البريد الإلكتروني',
                    initialValue: widget.state.username,
                    onChanged: (v) => widget.state.username = v,
                    validator: requiredValue,
                  ),
                  const SizedBox(height: 12),
                  const Text('كلمة السر', textAlign: TextAlign.start, style: TextStyle(color: brown)),
                  CustomTextField(
                    label: 'كلمة المرور',
                    initialValue: widget.state.password,
                    onChanged: (v) => widget.state.password = v,
                    obscureText: hidden,
                    validator: requiredValue,
                    suffixIcon: IconButton(
                      onPressed: () => setState(() => hidden = !hidden),
                      icon: Icon(
                        hidden ? Icons.visibility_off : Icons.visibility,
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),
                  CustomButton(
                    'تسجيل الدخول',
                    onPressed: () {
                      if (form.currentState!.validate()) {
                        if (widget.state.username.contains('@')) {
                          widget.state.email = widget.state.username;
                        }
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (_) => AppShell(state: widget.state),
                          ),
                        );
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () => showInfo(
                      context,
                      'تسجيل الدخول عبر Google',
                      'يحتاج تسجيل Google إلى إعداد مشروع المصادقة وربطه بالتطبيق.',
                    ),
                    icon: const Icon(Icons.g_mobiledata, size: 32),
                    label: const Text('تسجيل الدخول عبر Google'),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'الدخول المحلي للمعاينة فقط، دون مصادقة خادم.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 11, color: brown),
                  ),
                    ]),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.state});
  final AppState state;
  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int index = 0;
  late final List<Widget> pages;
  @override
  void initState() {
    super.initState();
    appTab.value = 0;
    appTab.addListener(_syncTab);
    pages = [
      GlobeHome(state: widget.state, onProfile: () => select(2)),
      ServicesScreen(
        state: widget.state,
        onBack: () => select(0),
        onProfileTap: () => select(2),
      ),
      ProfileScreen(state: widget.state, onBack: () => select(0)),
    ];
  }

  void _syncTab() {
    if (mounted) setState(() => index = appTab.value);
  }

  void select(int i) {
    appTab.value = i;
  }

  @override
  void dispose() {
    appTab.removeListener(_syncTab);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: index == 0,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop && index != 0) select(0);
    },
    child: Scaffold(
      body: IndexedStack(index: index, children: pages),
      bottomNavigationBar: CustomBottomNavigation(
        index: index,
        onSelect: select,
      ),
    ),
  );
}
