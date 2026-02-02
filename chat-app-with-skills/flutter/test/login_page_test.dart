import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:chat_app/features/auth/presentation/login_page.dart';
import 'package:chat_app/features/auth/presentation/login_controller.dart';
import 'package:chat_app/features/auth/presentation/otp_login_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FakeLoginController extends LoginController {
  FakeLoginController(Ref ref) : super(ref);

  @override
  Future<bool> login(String account, String password, String deviceId, String platform) async {
    return true;
  }
}

class FakeOtpLoginController extends OtpLoginController {
  FakeOtpLoginController(Ref ref) : super(ref);

  @override
  Future<void> sendOtp(String account, String type) async {}

  @override
  Future<bool> verifyOtp(String account, String code, String deviceId, String platform) async {
    return true;
  }
}

void main() {
  testWidgets('Login page renders', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          loginControllerProvider.overrideWith((ref) => FakeLoginController(ref)),
          otpLoginControllerProvider.overrideWith((ref) => FakeOtpLoginController(ref)),
        ],
        child: const MaterialApp(home: LoginPage()),
      ),
    );

    expect(find.text('登录'), findsWidgets);
    expect(find.text('使用验证码'), findsOneWidget);
    expect(find.byType(TextField), findsNWidgets(2));
  });
}
