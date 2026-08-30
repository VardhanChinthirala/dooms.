import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:dooms_app/main.dart';
import 'package:dooms_app/state/dooms_app_state.dart';
import 'package:dooms_app/services/supabase_service.dart';
import 'package:dooms_app/services/gemini_ai_service.dart';

void main() {
  testWidgets('DoomsApp initializes smoke test', (WidgetTester tester) async {
    final state = DoomsAppState(
      supabaseService: SupabaseService(),
      geminiAiService: GeminiAiService(),
    );

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<DoomsAppState>.value(value: state),
        ],
        child: const DoomsApp(),
      ),
    );

    expect(find.byType(DoomsApp), findsOneWidget);
  });
}
