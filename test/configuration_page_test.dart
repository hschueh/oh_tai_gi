import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oh_tai_gi/destination.dart';
import 'package:oh_tai_gi/ui/page/configuration_page.dart';

void main() {
  const channel = MethodChannel('plugins.flutter.io/url_launcher');

  Future<List<String>> openPolicy(WidgetTester tester,
      {required bool browserOpens}) async {
    final launched = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel,
        (call) async {
      if (call.method != 'launch') return null;
      launched.add((call.arguments as Map)['url'] as String);
      return browserOpens;
    });
    addTearDown(() => tester.binding.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null));

    await tester.pumpWidget(const MaterialApp(
        home: ConfigurationPage(
            destination: Destination(5, '設定', Icons.settings, Colors.grey))));
    expect(find.text('隱私權政策'), findsOneWidget);
    await tester.tap(find.text('查看'));
    await tester.pumpAndSettle();
    return launched;
  }

  testWidgets('opens the privacy policy', (tester) async {
    final launched = await openPolicy(tester, browserOpens: true);
    expect(launched, ['https://hi.itshoso.com/privacy/#oh-tai-gi']);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('shows the address when no browser opens', (tester) async {
    await openPolicy(tester, browserOpens: false);
    expect(find.textContaining('hi.itshoso.com/privacy'), findsOneWidget);
  });
}
