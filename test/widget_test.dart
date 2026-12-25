import 'package:dio/dio.dart';
import 'package:e_commerce/app.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_adapter.dart';

void main() {
  testWidgets('Welcome → Sign in when signed out', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final dio = Dio(BaseOptions(baseUrl: 'https://fakestoreapi.com'))
      ..httpClientAdapter = FakeAdapter((_) => (200, <Object>[]));
    await tester.pumpWidget(ECommerceApp(prefs: prefs, dio: dio));
    await tester.pumpAndSettle();
    expect(find.text('SHOPIN'), findsOneWidget);

    await tester.tap(find.text('Explore'));
    await tester.pumpAndSettle();
    expect(find.text('Sign in'), findsWidgets);
    expect(find.text('Sign up'), findsOneWidget);
  });
}
