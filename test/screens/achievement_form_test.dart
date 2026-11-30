import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:myportofolio_mobile/screens/achievement_form.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('submits a validated Achievement to the backend', (tester) async {
    final requests = <http.Request>[];
    final authState = AuthState(
      ApiClient(
        client: MockClient((request) async {
          requests.add(request);
          if (request.url.path == '/api/v1/auth/token/') {
            return http.Response('{"token":"test-token"}', 200);
          }
          return http.Response(
            jsonEncode({
              'id': 'd7c6fe53-430a-41f0-9e4a-81898f4e3d68',
              'title': 'Juara Hackathon',
              'category': 'Kompetisi',
              'year': '2025',
              'description': 'Memenangkan kompetisi.',
              'issuer': 'Universitas Indonesia',
            }),
            201,
          );
        }),
      ),
    );
    addTearDown(authState.dispose);
    await authState.login('owner', 'secret');

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: authState,
        child: const MaterialApp(home: AchievementFormPage()),
      ),
    );

    await tester.enterText(find.byType(TextFormField).at(0), 'Juara Hackathon');
    await tester.enterText(find.byType(TextFormField).at(1), 'Kompetisi');
    await tester.enterText(find.byType(TextFormField).at(2), '2025');
    await tester.enterText(
      find.byType(TextFormField).at(3),
      'Memenangkan kompetisi.',
    );
    await tester.enterText(
      find.byType(TextFormField).at(4),
      'Universitas Indonesia',
    );
    await tester.tap(find.text('Simpan achievement'));
    await tester.pumpAndSettle();

    expect(find.text('Achievement berhasil ditambahkan'), findsOneWidget);
    expect(requests.last.url.path, '/api/v1/achievements/');
    expect(requests.last.headers['authorization'], 'Token test-token');
    expect(jsonDecode(requests.last.body), {
      'title': 'Juara Hackathon',
      'category': 'Kompetisi',
      'year': '2025',
      'description': 'Memenangkan kompetisi.',
      'issuer': 'Universitas Indonesia',
    });
  });
}
