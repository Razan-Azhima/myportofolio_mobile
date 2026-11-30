import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:myportofolio_mobile/screens/achievement_list.dart';
import 'package:myportofolio_mobile/screens/experience_list.dart';
import 'package:myportofolio_mobile/screens/menu.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('home action opens the Experience list', (tester) async {
    final authState = AuthState(
      ApiClient(
        client: MockClient((request) async {
          expect(request.url.path, '/api/v1/experiences/');
          return http.Response(
            jsonEncode([
              {
                'id': 'd7c6fe53-430a-41f0-9e4a-81898f4e3d68',
                'title': 'Research Assistant',
                'description': 'Supported a research project.',
                'category': 'research',
                'thumbnail': null,
                'thumbnail_direct_url': '',
                'started_at': null,
                'ended_at': null,
                'star_count': 0,
                'is_starred': false,
              },
            ]),
            200,
          );
        }),
      ),
    );
    addTearDown(authState.dispose);

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: authState,
        child: MaterialApp(
          home: MyHomePage(),
          routes: {'/experiences': (context) => const ExperienceListPage()},
        ),
      ),
    );

    await tester.tap(find.text('Lihat Pengalaman'));
    await tester.pumpAndSettle();

    expect(find.text('Research Assistant'), findsOneWidget);
  });

  testWidgets('home action opens the Achievement list', (tester) async {
    final authState = AuthState(
      ApiClient(
        client: MockClient((request) async {
          expect(request.url.path, '/api/v1/achievements/');
          return http.Response(
            jsonEncode([
              {
                'id': 'd7c6fe53-430a-41f0-9e4a-81898f4e3d68',
                'title': 'Juara Hackathon',
                'category': 'Kompetisi',
                'year': '2025',
                'description': 'Memenangkan kompetisi.',
                'issuer': 'Universitas Indonesia',
              },
            ]),
            200,
          );
        }),
      ),
    );
    addTearDown(authState.dispose);

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: authState,
        child: MaterialApp(
          home: MyHomePage(),
          routes: {'/achievements': (context) => const AchievementListPage()},
        ),
      ),
    );

    await tester.ensureVisible(find.text('Lihat Achievements'));
    await tester.tap(find.text('Lihat Achievements'));
    await tester.pumpAndSettle();

    expect(find.text('Juara Hackathon'), findsOneWidget);
  });

  testWidgets('home action asks users to log in before adding an Achievement', (
    tester,
  ) async {
    final authState = AuthState(
      ApiClient(
        client: MockClient((request) async {
          fail('No API request should be made before login.');
        }),
      ),
    );
    addTearDown(authState.dispose);

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: authState,
        child: MaterialApp(
          home: MyHomePage(),
          routes: {
            '/login': (context) => const Scaffold(body: Text('Halaman login')),
          },
        ),
      ),
    );

    await tester.ensureVisible(find.text('Tambah Achievement'));
    await tester.tap(find.text('Tambah Achievement'));
    await tester.pumpAndSettle();

    expect(find.text('Halaman login'), findsOneWidget);
  });
}
