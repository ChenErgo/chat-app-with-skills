import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:chat_app/features/settings/presentation/settings_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('Settings page toggles render', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: SettingsPage()),
      ),
    );

    await tester.pumpAndSettle();
    expect(find.text('设置'), findsOneWidget);
    expect(find.text('通知'), findsOneWidget);
    expect(find.text('消息声音'), findsOneWidget);
  });
}
