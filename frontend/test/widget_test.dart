import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:resolvea_frontend/app.dart';

void main() {
  testWidgets(
    'home landing page presents its sections and start action',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(const ResolveaApp());

      expect(find.text('Make every drop count.'), findsOneWidget);
      expect(find.text('About the project'), findsOneWidget);
      expect(find.text('Get started'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Tools and resources'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(find.text('Rainwater calculator'), findsOneWidget);
      expect(find.text('Planning guide'), findsOneWidget);
      expect(find.text('Calculation history'), findsOneWidget);

      const footerNote =
          'RESOLVEA is an independent planning prototype, not an official '
          'government service.';
      await tester.scrollUntilVisible(
        find.text(footerNote),
        400,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(find.text(footerNote), findsOneWidget);
    },
  );

  testWidgets('Get started opens the calculator', (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const ResolveaApp());
    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();

    expect(find.text('Calculator'), findsOneWidget);
  });

  testWidgets(
    'wide navigation displays all links and opens About',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(const ResolveaApp());

      for (final label in [
        'Home',
        'About',
        'Categories',
        'Login',
        'Register',
      ]) {
        expect(find.text(label), findsOneWidget);
      }

      await tester.tap(find.text('About'));
      await tester.pumpAndSettle();
      expect(find.text('About RESOLVEA'), findsOneWidget);
    },
  );

  testWidgets(
    'mobile navigation drawer opens and selects Register',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(const ResolveaApp());
      await tester.tap(find.byTooltip('Open navigation menu'));
      await tester.pumpAndSettle();

      expect(find.byType(NavigationDrawer), findsOneWidget);
      await tester.tap(find.text('Register').last);
      await tester.pumpAndSettle();

      expect(
        find.text(
          'Account registration will be available when an '
          'authentication service is connected.',
        ),
        findsOneWidget,
      );
      expect(find.byType(NavigationDrawer), findsNothing);
    },
  );
}
