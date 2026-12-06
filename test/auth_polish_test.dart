import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

import 'package:flutter_pharmacy_management/controllers/auth_controller.dart';
import 'package:flutter_pharmacy_management/screens/login_screen.dart';
import 'package:flutter_pharmacy_management/screens/pending_approval_screen.dart';
import 'package:flutter_pharmacy_management/screens/signup_screen.dart';
import 'package:flutter_pharmacy_management/services/supabase_service.dart';
import 'package:flutter_pharmacy_management/theme/app_theme.dart';
import 'package:flutter_pharmacy_management/widgets/app_button.dart';
import 'package:flutter_pharmacy_management/widgets/app_text_field.dart';

/// Auth polish checks: the owner's light login/signup/pending
/// screens render on the shared animated backdrop + glass card,
/// the gradient button and light fields work, and the signup role
/// cards select with a check badge.
void main() {
  late AuthController auth;

  setUp(() {
    Get.testMode = true;
    // Uninitialized service: client is null, so sign-in/out calls
    // are no-ops and the screens render from local state.
    Get.put(SupabaseService());
    auth = Get.put(AuthController());
  });

  tearDown(() {
    Get.reset();
  });

  Future<void> pumpAt(
    WidgetTester tester,
    Widget child, {
    double width = 360,
    double height = 800,
  }) async {
    tester.view.physicalSize = Size(width, height);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    await tester.pumpWidget(GetMaterialApp(home: child));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.takeException(), isNull);
  }

  testWidgets('Login renders the light auth design with no overflow',
      (tester) async {
    await pumpAt(tester, LoginScreen());
    expect(find.text('PHARMA CARE'), findsOneWidget);
    expect(find.text('Welcome Back'), findsOneWidget);
    expect(find.text('Login'), findsOneWidget);
    expect(find.text('SECURE PHARMACY MANAGEMENT'), findsOneWidget);
    // Light theme: light scaffold background, dark ink title.
    final scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
    expect(scaffold.backgroundColor, AppTheme.authLight);
    final title = tester.widget<Text>(find.text('Welcome Back'));
    expect(title.style?.color, AppTheme.ink);
  });

  testWidgets('Signup renders role cards and selects one with a check',
      (tester) async {
    await pumpAt(tester, SignUpScreen());
    expect(find.text('Create Account'), findsOneWidget);
    expect(find.text('Manager'), findsOneWidget);
    expect(find.text('Staff'), findsOneWidget);
    // 'staff' is the default role, so its card already has a check.
    expect(auth.selectedRole.value, 'staff');
    expect(find.byIcon(Icons.check), findsOneWidget);

    await tester.tap(find.text('Manager'));
    await tester.pump();
    expect(auth.selectedRole.value, 'manager');
    expect(find.byIcon(Icons.check), findsOneWidget);
  });

  testWidgets('Pending screen matches the light auth design',
      (tester) async {
    await pumpAt(tester, const PendingApprovalScreen());
    expect(find.text('Waiting for admin approval'), findsOneWidget);
    expect(find.text('Log out'), findsOneWidget);
    final scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
    expect(scaffold.backgroundColor, AppTheme.authLight);
  });

  testWidgets('Pending screen shows the rejected state', (tester) async {
    await pumpAt(tester, const PendingApprovalScreen(rejected: true));
    expect(find.text('Account not approved'), findsOneWidget);
  });

  testWidgets('Gradient AppButton renders and keeps its label',
      (tester) async {
    await pumpAt(
      tester,
      const Scaffold(
        body: Center(
          child: AppButton(
            label: 'Login',
            gradientColors: [Color(0xFF00D6A0), Color(0xFF20C9E8)],
            foregroundColor: Color(0xFF06201D),
          ),
        ),
      ),
    );
    expect(find.text('Login'), findsOneWidget);
  });

  testWidgets('Light AppTextField accepts input', (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    await pumpAt(
      tester,
      Scaffold(
        body: Center(
          child: AppTextField(
            controller: controller,
            label: 'Enter your email',
          ),
        ),
      ),
    );
    await tester.enterText(find.byType(TextFormField), 'a@b.com');
    expect(controller.text, 'a@b.com');
  });
}
