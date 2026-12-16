import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:turathi/view/data.dart';
import 'package:turathi/view/home.dart';
import 'package:turathi/view/screens.dart';
import 'package:turathi/view/turathi_app.dart';
import 'package:turathi/view/widgets.dart';

Widget shell(Widget child) => MaterialApp(
  debugShowCheckedModeBanner: false,
  theme: ThemeData(fontFamily: 'Arial', useMaterial3: true),
  locale: const Locale('ar'),
  supportedLocales: const [Locale('ar'), Locale('en')],
  localizationsDelegates: GlobalMaterialLocalizations.delegates,
  home: child,
);

Future<void> loadArial() async {
  final file = File(r'C:\Windows\Fonts\arial.ttf');
  if (await file.exists()) {
    final loader = FontLoader(
      'Arial',
    )..addFont(file.readAsBytes().then((bytes) => ByteData.sublistView(bytes)));
    await loader.load();
  }
  final icons = File(
    r'C:\flutter\bin\cache\artifacts\material_fonts\MaterialIcons-Regular.otf',
  );
  if (await icons.exists()) {
    final loader = FontLoader('MaterialIcons')
      ..addFont(
        icons.readAsBytes().then((bytes) => ByteData.sublistView(bytes)),
      );
    await loader.load();
  }
}

Widget withNav(Widget child, int index) => Scaffold(
  body: child,
  bottomNavigationBar: CustomBottomNavigation(index: index, onSelect: (_) {}),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('دخول محلي والتحقق من الحقول', (tester) async {
    await tester.pumpWidget(shell(LoginScreen(state: AppState())));
    await tester.tap(find.text('تسجيل الدخول'));
    await tester.pump();
    expect(find.text('هذا الحقل مطلوب'), findsNWidgets(2));
    await tester.enterText(find.byType(TextFormField).at(0), 'مستخدم');
    await tester.enterText(find.byType(TextFormField).at(1), 'password');
    await tester.tap(find.text('تسجيل الدخول'));
    await tester.pumpAndSettle();
    expect(find.byType(GlobeHome), findsOneWidget);
  });

  testWidgets('السحب المستمر وتبديل خلفية الصورة', (tester) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    await tester.pumpWidget(shell(Scaffold(body: GlobeHome(state: AppState()))));
    await tester.pumpAndSettle();
    final before = tester.getSize(find.byKey(const Key('globe'))).width;
    final gesture = await tester.startGesture(
      tester.getCenter(find.byKey(const Key('panel_handle'))),
    );
    await gesture.moveBy(const Offset(0, -30));
    await tester.pump();
    await gesture.moveBy(const Offset(0, -110));
    await tester.pump();
    final middle = tester.getSize(find.byKey(const Key('globe'))).width;
    expect(middle, lessThan(before));
    await gesture.moveBy(const Offset(0, -360));
    await tester.pump();
    await gesture.up();
    await tester.pumpAndSettle();
    expect(find.text('أهم المناطق السياحية حول العالم'), findsOneWidget);
    expect(find.byKey(const ValueKey('image/7.jpg')), findsOneWidget);
    await tester.tap(find.byKey(const Key('أهم المناطق السياحية حول العالم_next')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('image/11.jpg')), findsOneWidget);
    await tester.tap(
      find.byKey(const Key('أهم المناطق السياحية حول العالم_previous')),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('image/7.jpg')), findsOneWidget);
    await tester.drag(
      find.byKey(const Key('panel_handle')),
      const Offset(0, 500),
    );
    await tester.pumpAndSettle();
    expect(
      tester.getSize(find.byKey(const Key('globe'))).width,
      closeTo(before, 1),
    );
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  testWidgets('الشريط السفلي يحتوي على تبويبين فقط والتنقل بين كل واجهات الخدمات', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    final state = AppState();
    await tester.pumpWidget(shell(AppShell(state: state)));
    await tester.pumpAndSettle();

    // التحقق من وجود تبويبين فقط في الشريط السفلي
    expect(find.text('الخدمات'), findsOneWidget);
    expect(find.text('الحساب'), findsOneWidget);
    expect(find.text('الرئيسية'), findsNothing);
    expect(find.text('الأقسام'), findsNothing);
    expect(find.text('إضافة'), findsNothing);

    // الانتقال إلى تبويب الخدمات (واجهة 5)
    await tester.tap(find.text('الخدمات'));
    await tester.pumpAndSettle();
    expect(find.byType(ServicesScreen), findsOneWidget);
    expect(find.text('مصورين التراث'), findsOneWidget);
    expect(find.text('طلب سياحة لمنطقة تراثية'), findsOneWidget);
    expect(find.text('خدمات الزوار'), findsOneWidget);
    expect(find.text('بودكاست تاريخي'), findsOneWidget);

    // مصورين التراث -> واجهة 6 ثم واجهة 7 بالترتيب
    await tester.tap(find.text('مصورين التراث'));
    await tester.pumpAndSettle();
    expect(find.byType(HeritagePhotographersScreen), findsOneWidget);
    expect(find.text('اضافة صورة بانوراما'), findsOneWidget);

    await tester.tap(find.byType(DropdownButtonFormField<String>).at(0));
    await tester.pumpAndSettle();
    await tester.tap(find.text('معالم أثرية').last);
    await tester.pumpAndSettle();

    await tester.tap(find.byType(DropdownButtonFormField<String>).at(1));
    await tester.pumpAndSettle();
    await tester.tap(find.text('اليمن').last);
    await tester.pumpAndSettle();

    await tester.tap(find.byType(DropdownButtonFormField<String>).at(2));
    await tester.pumpAndSettle();
    await tester.tap(find.text('صنعاء').last);
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'اسم المنطقة'),
      'باب اليمن',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'اضافة وصف'),
      'معلم تاريخي في صنعاء القديمة',
    );
    await tester.ensureVisible(find.text('التالي'));
    await tester.tap(find.text('التالي'));
    await tester.pumpAndSettle();

    expect(find.byType(PhotographerDetailsScreen), findsOneWidget);
    expect(find.text('البيانات الشخصية'), findsOneWidget);
    expect(find.text('أسم المصور'), findsOneWidget);
    expect(find.text('رقم التواصل'), findsOneWidget);
    expect(find.text('تاريخ التقاط الصورة'), findsOneWidget);
    expect(find.text('رفع'), findsOneWidget);

    // العودة إلى واجهة الخدمات (5) عبر الشريط السفلي
    await tester.tap(find.text('الخدمات').last);
    await tester.pumpAndSettle();
    expect(find.byType(ServicesScreen), findsOneWidget);

    // خدمات الزوار -> واجهة 9
    await tester.tap(find.text('خدمات الزوار'));
    await tester.pumpAndSettle();
    expect(find.byType(VisitorServicesScreen), findsOneWidget);
    expect(find.text('حجز وسيلة نقل'), findsOneWidget);
    expect(find.text('حجز إقامة'), findsOneWidget);
    expect(find.text('المرافق العامة'), findsOneWidget);
    expect(find.text('مطاعم شعبية'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();
    expect(find.byType(ServicesScreen), findsOneWidget);

    // طلب سياحة لمنطقة تراثية -> واجهة 10
    await tester.tap(find.text('طلب سياحة لمنطقة تراثية'));
    await tester.pumpAndSettle();
    expect(find.byType(TourismRequestScreen), findsOneWidget);
    expect(find.text('اختيار المنطقة التراثية'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();
    expect(find.byType(ServicesScreen), findsOneWidget);

    // بودكاست تاريخي -> واجهة 11
    await tester.tap(find.text('بودكاست تاريخي'));
    await tester.pumpAndSettle();
    expect(find.byType(PodcastScreen), findsOneWidget);
    expect(find.text('الحضارة الإغريقية'), findsOneWidget);
    expect(find.text('قصة تمثال الحرية'), findsOneWidget);
    expect(find.text('ملكة سبأ'), findsOneWidget);
    expect(find.text('حضارة مأرب'), findsOneWidget);

    // الانتقال إلى تبويب الحساب (واجهة 8)
    await tester.tap(find.text('الحساب').last);
    await tester.pumpAndSettle();
    expect(find.byType(ProfileScreen), findsOneWidget);
    expect(find.byKey(const Key('profile_avatar')), findsOneWidget);
    expect(find.text('اسم المستخدم'), findsOneWidget);
    expect(find.text('الايميل'), findsOneWidget);
    expect(find.text('اللغة'), findsOneWidget);

    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  testWidgets('تشغيل حلقة البودكاست بدون تجاوز على الشاشات الصغيرة', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    await tester.pumpWidget(
      shell(
        const PodcastEpisodeScreen(
          title: 'الحضارة الإغريقية',
          summary:
              'رحلة صوتية تستعرض إرث الفلسفة والعمارة الإغريقية وأشهر معالمها التاريخية.',
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('الحضارة الإغريقية'), findsNWidgets(2));
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  testWidgets('اختيار طلب السياحة والانتقال لملخص الطلب', (tester) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    final state = AppState()..tripDate = DateTime(2026, 5, 10);
    await tester.pumpWidget(shell(TourismRequestScreen(state: state)));
    await tester.tap(find.byType(DropdownButtonFormField<String>).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('معبد أوام - مأرب').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('عائلية'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('تأكيد الطلب'));
    await tester.tap(find.text('تأكيد الطلب'));
    await tester.pumpAndSettle();
    expect(find.textContaining('معبد أوام - مأرب'), findsOneWidget);
    expect(find.textContaining('عائلية'), findsOneWidget);
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  testWidgets('لقطات الواجهات بأحجام مختلفة', (tester) async {
    await tester.runAsync(loadArial);
    final dest = Platform.environment['TURATHI_CAPTURES'];
    final state = AppState();
    final screens = <String, Widget>{
      '01_splash': const SplashScreen(),
      '02_login': LoginScreen(state: state),
      '03_globe': withNav(GlobeHome(state: state), 0),
      '05_services': withNav(ServicesScreen(state: state), 1),
      '06_photographers': HeritagePhotographersScreen(state: state),
      '07_details': PhotographerDetailsScreen(state: state),
      '08_profile': withNav(ProfileScreen(state: state), 2),
      '09_visitors': const VisitorServicesScreen(),
      '10_tourism': TourismRequestScreen(state: state),
      '11_podcast': const PodcastScreen(),
    };
    for (final width in [360.0, 414.0]) {
      tester.view.physicalSize = Size(width, width == 360 ? 800 : 896);
      tester.view.devicePixelRatio = 1;
      for (final entry in screens.entries) {
        final boundaryKey = GlobalKey();
        await tester.pumpWidget(
          RepaintBoundary(key: boundaryKey, child: shell(entry.value)),
        );
        await tester.pump(const Duration(milliseconds: 400));
        if (dest != null) {
          final boundary =
              boundaryKey.currentContext!.findRenderObject()!
                  as RenderRepaintBoundary;
          await tester.runAsync(() async {
            final image = await boundary.toImage();
            final bytes = await image.toByteData(
              format: ui.ImageByteFormat.png,
            );
            File(
              '$dest/${entry.key}_${width.toInt()}.png',
            ).writeAsBytesSync(bytes!.buffer.asUint8List());
          });
        }
        expect(tester.takeException(), isNull, reason: '${entry.key} $width');
      }
      final key = GlobalKey();
      await tester.pumpWidget(
        RepaintBoundary(
          key: key,
          child: shell(withNav(GlobeHome(state: state), 0)),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('panel_handle')));
      await tester.pumpAndSettle();
      if (dest != null) {
        final boundary =
            key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        await tester.runAsync(() async {
          final image = await boundary.toImage();
          final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
          File(
            '$dest/04_expanded_${width.toInt()}.png',
          ).writeAsBytesSync(bytes!.buffer.asUint8List());
        });
      }
      expect(tester.takeException(), isNull);
    }
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}
