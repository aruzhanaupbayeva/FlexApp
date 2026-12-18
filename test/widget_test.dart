import 'dart:convert';

import 'package:flexapp_new/main.dart';
import 'package:flexapp_new/providers/theme_provider.dart';
import 'package:flexapp_new/providers/user_provider.dart';
import 'package:flexapp_new/services/api_service.dart';
import 'package:flexapp_new/services/secure_storage_service.dart';
import 'package:flexapp_new/services/storage_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  // Fake server, so tests do not need internet.
  final fakeData = {
    'classes': [
      {'id': 1, 'name': 'Morning Yoga', 'price': 3000, 'durationMin': 45},
    ],
    'trainers': [
      {'id': 1, 'name': 'Aigerim S.', 'rating': 4.9},
    ],
    'memberships': [
      {
        'id': 1,
        'name': 'Basic',
        'price': 9990,
        'features': ['Gym'],
      },
    ],
  };

  final fakeApi = ApiService(
    client: MockClient((request) async {
      final resource = request.url.pathSegments.last;
      final body = fakeData[resource];
      if (body == null) return http.Response('[]', 404);
      return http.Response(jsonEncode(body), 200);
    }),
  );

  Future<FlexApp> buildApp(Map<String, Object> savedData) async {
    SharedPreferences.setMockInitialValues(savedData);
    final storage = await StorageService.create();
    return FlexApp(
      storage: storage,
      api: fakeApi,
      themeProvider: ThemeProvider(storage),
      userProvider: UserProvider(storage, SecureStorageService()),
    );
  }

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
  }

  testWidgets('First launch shows onboarding', (tester) async {
    await tester.pumpWidget(await buildApp({}));
    await settle(tester);

    expect(find.text('Transform Your Body'), findsOneWidget);
  });

  testWidgets('After onboarding the login screen opens', (tester) async {
    await tester.pumpWidget(await buildApp({'onboarding_seen': true}));
    await settle(tester);

    expect(find.text('Welcome Back'), findsOneWidget);
  });

  testWidgets('Saved user opens Home with classes from API', (tester) async {
    await tester.pumpWidget(
      await buildApp({
        'onboarding_seen': true,
        'user_name': 'Aruzhan',
        'user_email': 'a@mail.com',
      }),
    );
    await settle(tester);

    expect(find.text('Hello, Aruzhan!'), findsOneWidget);
    expect(find.text('Morning Yoga'), findsOneWidget);
  });
}
