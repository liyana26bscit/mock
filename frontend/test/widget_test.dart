import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:resolvea_frontend/app.dart';
import 'package:resolvea_frontend/models/complaint_attachment.dart';
import 'package:resolvea_frontend/models/demo_grievance_store.dart';
import 'package:resolvea_frontend/models/grievance_category.dart';
import 'package:resolvea_frontend/screens/grievance_categories_screen.dart';
import 'package:resolvea_frontend/screens/grievance_demo_screens.dart';
import 'package:resolvea_frontend/screens/grievance_eligibility_screen.dart';
import 'package:resolvea_frontend/screens/user_dashboard_screen.dart';
import 'package:resolvea_frontend/widgets/complaint_attachment_picker.dart';

void main() {
  test('complaint attachments validate size, extension, and file signature', () {
    final pdf = validateComplaintAttachment(
      fileName: 'report.pdf',
      bytes: Uint8List.fromList([0x25, 0x50, 0x44, 0x46, 0x2d]),
    );
    final jpeg = validateComplaintAttachment(
      fileName: 'photo.JPG',
      bytes: Uint8List.fromList([0xff, 0xd8, 0xff]),
    );
    final png = validateComplaintAttachment(
      fileName: 'notice.png',
      bytes: Uint8List.fromList(
        [0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a],
      ),
    );
    final mismatch = validateComplaintAttachment(
      fileName: 'spoofed.jpg',
      bytes: Uint8List.fromList(
        [0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a],
      ),
    );
    final oversized = validateComplaintAttachment(
      fileName: 'large.pdf',
      bytes: Uint8List(maxComplaintAttachmentBytes + 1),
    );

    expect(pdf.format, ComplaintAttachmentFormat.pdf);
    expect(jpeg.format, ComplaintAttachmentFormat.jpg);
    expect(png.format, ComplaintAttachmentFormat.png);
    expect(mismatch.errorMessage, isNotNull);
    expect(oversized.errorMessage, 'Each file must be 5 MB or smaller.');
  });

  testWidgets('image attachments can be previewed and removed', (tester) async {
    final attachment = ComplaintAttachment(
      id: 'preview-test',
      name: 'notice.png',
      format: ComplaintAttachmentFormat.png,
      bytes: base64Decode(
        'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+/rOQAAAAASUVORK5CYII=',
      ),
    );
    var changedAttachments = [attachment];
    tester.view.physicalSize = const Size(800, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ComplaintAttachmentPicker(
            attachments: [attachment],
            onChanged: (attachments) => changedAttachments = attachments,
          ),
        ),
      ),
    );
    await tester.tap(find.byTooltip('Preview notice.png'));
    await tester.pumpAndSettle();
    expect(find.byType(Image), findsOneWidget);

    await tester.tap(find.text('Close preview'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Remove notice.png'));
    expect(changedAttachments, isEmpty);
  });

  testWidgets(
    'tracking lookup shows status, submission date, and progress updates',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          home: TrackDemoGrievanceScreen(store: DemoGrievanceStore()),
        ),
      );
      await tester.enterText(find.byType(TextField), ' demo-1048 ');
      await tester.tap(find.text('Check demo status'));
      await tester.pumpAndSettle();

      expect(find.text('Current status'), findsOneWidget);
      expect(find.text('In review'), findsOneWidget);
      expect(find.textContaining('Submitted on'), findsOneWidget);
      expect(find.textContaining('Last updated'), findsOneWidget);
      expect(find.text('Progress updates'), findsOneWidget);
      expect(find.text('Grievance submitted'), findsOneWidget);
      expect(find.text('Status changed to In review'), findsOneWidget);
    },
  );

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
    'Dashboard redirects unauthenticated users to sign in',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(const ResolveaApp());
      await tester.tap(find.text('Dashboard'));
      await tester.pumpAndSettle();

      expect(find.text('Welcome back'), findsOneWidget);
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

  testWidgets(
    'grievance categories are searchable and open the selected category',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      GrievanceCategory? selectedCategory;
      var calculatorOpened = false;

      await tester.pumpWidget(
        MaterialApp(
          home: GrievanceCategoriesScreen(
            onCategorySelected: (category) => selectedCategory = category,
            onCalculator: () => calculatorOpened = true,
            onHistory: () {},
            onGuide: () {},
          ),
        ),
      );

      for (final category in grievanceCategories) {
        expect(find.text(category.name), findsOneWidget);
        expect(find.text(category.description), findsOneWidget);
      }

      await tester.enterText(find.byType(TextField), 'not-a-category');
      await tester.pumpAndSettle();
      expect(
        find.text('No grievance categories match your search.'),
        findsOneWidget,
      );

      await tester.enterText(find.byType(TextField), 'transport');
      await tester.pumpAndSettle();
      expect(find.text('Transport'), findsOneWidget);
      expect(find.text('Education'), findsNothing);
      expect(
        find.text('No grievance categories match your search.'),
        findsNothing,
      );

      await tester.ensureVisible(find.text('Transport'));
      await tester.tap(find.text('Transport'));
      expect(selectedCategory?.name, 'Transport');

      await tester.scrollUntilVisible(
        find.text('Rainwater calculator'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Rainwater calculator'));
      expect(calculatorOpened, isTrue);
    },
  );

  testWidgets(
    'eligibility self-check uses category-specific questions',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      const promptFragments = {
        'Education': 'school access',
        'Banking': 'bank account',
        'Electricity': 'electricity supply',
        'Transport': 'transport service',
        'Consumer grievance': 'product or consumer service',
      };
      for (final entry in promptFragments.entries) {
        final category = grievanceCategories.singleWhere(
          (item) => item.name == entry.key,
        );
        await tester.pumpWidget(
          MaterialApp(
            home: GrievanceEligibilityScreen(
              key: ValueKey(category.name),
              category: category,
              onContinueToDemo: () {},
            ),
          ),
        );
        await tester.tap(find.byKey(const ValueKey('eligibility-answer-0-yes')));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Continue'));
        await tester.pumpAndSettle();

        expect(find.textContaining(entry.value), findsOneWidget);
      }
    },
  );

  testWidgets(
    'category eligibility check guides answers before opening the demo form',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      var demoFormOpened = false;

      await tester.pumpWidget(
        MaterialApp(
          home: GrievanceEligibilityScreen(
            category: grievanceCategories.singleWhere(
              (category) => category.name == 'Transport',
            ),
            onContinueToDemo: () => demoFormOpened = true,
          ),
        ),
      );

      expect(find.text('Question 1 of 4'), findsOneWidget);
      expect(
        tester.widget<FilledButton>(
          find.widgetWithText(FilledButton, 'Continue'),
        ).onPressed,
        isNull,
      );

      const answers = ['yes', 'yes', 'no', 'yes'];
      for (var index = 0; index < answers.length; index++) {
        await tester.tap(
          find.byKey(ValueKey('eligibility-answer-$index-${answers[index]}')),
        );
        await tester.pumpAndSettle();
        await tester.tap(
          find.text(
            index == answers.length - 1 ? 'See my guidance' : 'Continue',
          ),
        );
        await tester.pumpAndSettle();
      }

      expect(find.text('Your preliminary guidance'), findsOneWidget);
      expect(
        find.textContaining('Some complaint routes ask you to do this first'),
        findsOneWidget,
      );
      expect(find.text('Document and information checklist'), findsOneWidget);
      expect(find.text('Required documents or information'), findsOneWidget);
      expect(
        find.text('0 of 2 required preparation items checked'),
        findsOneWidget,
      );
      expect(find.text('Grievance preparation guide'), findsOneWidget);
      expect(find.text('Overall journey progress: 25%'), findsOneWidget);
      expect(find.text('Save the reference and follow up'), findsOneWidget);

      final firstRequired = find.byKey(
        const ValueKey('required-document-transport-service-details'),
      );
      await tester.ensureVisible(firstRequired);
      await tester.tap(firstRequired);
      await tester.pumpAndSettle();
      expect(
        find.text('1 of 2 required preparation items checked'),
        findsOneWidget,
      );

      final secondRequired = find.byKey(
        const ValueKey('required-document-transport-issue-summary'),
      );
      await tester.ensureVisible(secondRequired);
      await tester.tap(secondRequired);
      await tester.pumpAndSettle();
      expect(
        find.text('2 of 2 required preparation items checked'),
        findsOneWidget,
      );
      expect(find.text('Overall journey progress: 50%'), findsOneWidget);

      final optionalTicket = find.byKey(
        const ValueKey('optional-document-transport-ticket'),
      );
      await tester.ensureVisible(optionalTicket);
      await tester.tap(optionalTicket);
      await tester.pumpAndSettle();
      expect(
        find.text('Optional supporting documents (1 checked)'),
        findsOneWidget,
      );
      expect(
        find.text('2 of 2 required preparation items checked'),
        findsOneWidget,
      );

      final stageThree = find.byKey(
        const ValueKey('guide-stage-3-complete'),
      );
      final stageFour = find.byKey(
        const ValueKey('guide-stage-4-complete'),
      );
      expect(
        tester.widget<CheckboxListTile>(stageFour).onChanged,
        isNull,
      );
      await tester.ensureVisible(stageThree);
      await tester.tap(stageThree);
      await tester.pumpAndSettle();
      expect(find.text('Overall journey progress: 75%'), findsOneWidget);

      await tester.ensureVisible(stageFour);
      await tester.tap(stageFour);
      await tester.pumpAndSettle();
      expect(find.text('Overall journey progress: 100%'), findsOneWidget);

      await tester.ensureVisible(find.text('Continue to demo form'));
      await tester.tap(find.text('Continue to demo form'));
      expect(demoFormOpened, isTrue);
    },
  );

  testWidgets(
    'personalized grievance dashboard shows demo stats and actions',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final store = DemoGrievanceStore();
      var submitActionOpened = false;

      await tester.pumpWidget(
        MaterialApp(
          home: UserDashboardScreen(
            userName: 'Alex Rivera',
            store: store,
            onSubmitGrievance: () => submitActionOpened = true,
            onMyGrievances: () {},
            onTrackGrievance: () {},
            onHelp: () {},
          ),
        ),
      );

      expect(find.text('Welcome back, Alex'), findsOneWidget);
      expect(find.text('Grievance overview'), findsOneWidget);
      expect(find.text('DEMO DATA: These sample records are for '
          'demonstration only. Submissions stay on this device during this '
          'session and are not sent to an agency.'), findsOneWidget);
      expect(find.text('Recent activity'), findsOneWidget);
      await tester.ensureVisible(find.text('Submit a grievance'));
      await tester.tap(find.text('Submit a grievance'));
      expect(submitActionOpened, isTrue);
    },
  );

  testWidgets(
    'complaint form validates subject description and department inputs',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(home: SubmitDemoGrievanceScreen(store: DemoGrievanceStore())),
      );
      await tester.ensureVisible(find.text('Create demo record'));
      await tester.tap(find.text('Create demo record'));
      await tester.pumpAndSettle();

      expect(
        find.text('Enter a subject with at least 3 characters.'),
        findsOneWidget,
      );
      expect(
        find.text('Enter a description with at least 10 characters.'),
        findsOneWidget,
      );
      expect(find.text('Enter a department name.'), findsOneWidget);
      expect(find.text('Select a grievance category.'), findsOneWidget);

      await tester.tap(find.byType(DropdownButtonFormField<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Education').last);
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField).at(0), ' ab ');
      await tester.enterText(
        find.byType(TextFormField).at(1),
        'A valid summary.',
      );
      await tester.enterText(find.byType(TextFormField).at(2), 'D');
      await tester.ensureVisible(find.text('Create demo record'));
      await tester.tap(find.text('Create demo record'));
      await tester.pumpAndSettle();

      expect(
        find.text('Enter a subject with at least 3 characters.'),
        findsOneWidget,
      );
      expect(
        find.text('Department name must have at least 2 characters.'),
        findsOneWidget,
      );
      expect(
        find.text('Enter a description with at least 10 characters.'),
        findsNothing,
      );
    },
  );

  testWidgets(
    'demo grievance submissions stay in the local session',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final store = DemoGrievanceStore();

      await tester.pumpWidget(
        MaterialApp(
          home: SubmitDemoGrievanceScreen(
            store: store,
            initialCategory: 'Electricity',
          ),
        ),
      );
      expect(find.text('Electricity'), findsOneWidget);
      await tester.enterText(
        find.byType(TextFormField).at(0),
        'Sample sidewalk issue',
      );
      await tester.enterText(
        find.byType(TextFormField).at(1),
        'This is a demonstration record only.',
      );
      await tester.enterText(
        find.byType(TextFormField).at(2),
        'Sample electricity department',
      );
      await tester.ensureVisible(find.text('Create demo record'));
      await tester.tap(find.text('Create demo record'));
      await tester.pumpAndSettle();

      expect(store.totalCount, 6);
      final submitted = store.findByReference('DEMO-1049');
      expect(submitted?.category, 'Electricity');
      expect(submitted?.department, 'Sample electricity department');
      expect(
        find.textContaining('was added to this session only'),
        findsOneWidget,
      );
      expect(find.textContaining('Nothing was filed or sent.'), findsOneWidget);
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
        'Dashboard',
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
