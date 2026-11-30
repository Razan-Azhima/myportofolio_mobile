import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:myportofolio_mobile/screens/experience_list.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('shows experiences loaded from the API', (tester) async {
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
                'started_at': '2025-01-10T09:00:00Z',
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
        child: const MaterialApp(home: ExperienceListPage()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Pengalaman'), findsOneWidget);
    expect(find.text('Research Assistant'), findsOneWidget);
    expect(find.text('research · 10/01/2025 - Sekarang'), findsOneWidget);
    expect(find.text('Supported a research project.'), findsOneWidget);
  });
}
