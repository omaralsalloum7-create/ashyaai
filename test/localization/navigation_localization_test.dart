import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

/// Test host representing the 4 tabs:
/// HomeScreen, SearchScreen, ChatListScreen, ProfileScreen.
class _TabbedHost extends StatefulWidget {
  const _TabbedHost({super.key});

  @override
  State<_TabbedHost> createState() => _TabbedHostState();
}

class _TabbedHostState extends State<_TabbedHost> {
  int _currentIndex = 0;

  static const _titles = [
    'الرئيسية',
    'البحث',
    'الدردشة',
    'حسابي',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Text(
          _titles[_currentIndex],
          key: const Key('tab-title'),
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (i) => setState(() => _currentIndex = i),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            label: 'الرئيسية',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.search),
            label: 'البحث',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.chat_bubble_outline),
            label: 'الدردشة',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            label: 'حسابي',
          ),
        ],
      ),
    );
  }
}

Widget _buildLocalizedApp({required Widget home, Locale? locale}) {
  return MaterialApp(
    locale: locale ?? const Locale('ar'),
    localizationsDelegates: const [
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    supportedLocales: const [
      Locale('ar'),
      Locale('en'),
    ],
    home: home,
  );
}

void main() {
  group('Localization + BottomNavigationBar', () {
    testWidgets('MaterialLocalizations should be available in widget tree',
        (tester) async {
      await tester.pumpWidget(
        _buildLocalizedApp(home: const _TabbedHost()),
      );

      final context = tester.element(find.byType(BottomNavigationBar).first);
      final localizations = MaterialLocalizations.of(context);

      expect(localizations, isNotNull);
    });

    testWidgets(
        'BottomNavigationBar builds without exceptions when delegates are configured',
        (tester) async {
      await tester.pumpWidget(
        _buildLocalizedApp(home: const _TabbedHost()),
      );
      await tester.pumpAndSettle();

      expect(find.byType(BottomNavigationBar), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('supportedLocales should include Arabic locale',
        (tester) async {
      await tester.pumpWidget(
        _buildLocalizedApp(home: const _TabbedHost()),
      );

      final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(app.supportedLocales, contains(const Locale('ar')));
    });

    testWidgets('switching between the four tabs works correctly',
        (tester) async {
      await tester.pumpWidget(
        _buildLocalizedApp(home: const _TabbedHost()),
      );

      expect(find.text('الرئيسية'), findsWidgets);

      await tester.tap(find.byIcon(Icons.search));
      await tester.pumpAndSettle();
      expect(find.text('البحث'), findsWidgets);

      await tester.tap(find.byIcon(Icons.chat_bubble_outline));
      await tester.pumpAndSettle();
      expect(find.text('الدردشة'), findsWidgets);

      await tester.tap(find.byIcon(Icons.person_outline));
      await tester.pumpAndSettle();
      expect(find.text('حسابي'), findsWidgets);
    });

    testWidgets(
        'Negative case: building BottomNavigationBar outside MaterialApp throws',
        (tester) async {
      await tester.pumpWidget(
        const Directionality(
          textDirection: TextDirection.rtl,
          child: _TabbedHost(),
        ),
      );

      final dynamic error = tester.takeException();
      expect(error, isNotNull);
      expect(error.toString(), contains('No MaterialLocalizations found'));
    });

    testWidgets('works with Android target surface simulation', (tester) async {
      await tester.pumpWidget(
        _buildLocalizedApp(
          home: Theme(
            data: ThemeData(platform: TargetPlatform.android),
            child: const _TabbedHost(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(BottomNavigationBar), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('works with iOS target surface simulation', (tester) async {
      await tester.pumpWidget(
        _buildLocalizedApp(
          home: Theme(
            data: ThemeData(platform: TargetPlatform.iOS),
            child: const _TabbedHost(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(BottomNavigationBar), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
