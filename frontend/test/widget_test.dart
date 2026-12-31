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

  testWidgets(
    'Get started redirects unauthenticated users to sign in',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(const ResolveaApp());
      await tester.tap(find.text('Get started'));
      await tester.pumpAndSettle();

      expect(find.text('Welcome back'), findsOneWidget);
      expect(
        find.text('Sign in to access your RESOLVEA tools.'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'Categories redirects unauthenticated users to sign in',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(const ResolveaApp());
      await tester.tap(find.text('Categories'));
      await tester.pumpAndSettle();

      expect(find.text('Welcome back'), findsOneWidget);
    },
  );

  testWidgets('Forgot password opens the recovery form', (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const ResolveaApp());
    await tester.tap(find.text('Login'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Forgot password?'));
    await tester.pumpAndSettle();

    expect(find.text('Reset your password'), findsOneWidget);
    expect(find.text('Send reset link'), findsOneWidget);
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
      expect(find.text('Mission and vision'), findsOneWidget);
    },
  );

  testWidgets(
    'About page explains its mission, objectives, and benefits',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(const ResolveaApp());
      await tester.tap(find.text('About'));
      await tester.pumpAndSettle();

      expect(find.text('Our mission'), findsOneWidget);
      expect(find.text('Our vision'), findsOneWidget);
      expect(find.text('Objectives'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Benefits'),
        400,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(find.text('Benefits'), findsOneWidget);
      expect(find.text('A clear starting point'), findsOneWidget);
    },
  );

  testWidgets(
    'registration validates all required fields before submitting',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(const ResolveaApp());
      await tester.tap(find.text('Register'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Create account'));
      await tester.tap(find.text('Create account'));
      await tester.pumpAndSettle();

      expect(
        find.text('Enter your name (at least 2 characters).'),
        findsOneWidget,
      );
      expect(find.text('Enter your email address.'), findsOneWidget);
      expect(find.text('Enter your phone number.'), findsOneWidget);
      expect(find.text('Enter a complete address.'), findsOneWidget);
      expect(find.text('Use at least 8 characters.'), findsOneWidget);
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

      expect(find.text('Create your account'), findsOneWidget);
      expect(find.byType(NavigationDrawer), findsNothing);
    },
  );
}
