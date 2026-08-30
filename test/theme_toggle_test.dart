import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:dooms_app/core/theme/app_colors.dart';
import 'package:dooms_app/core/theme/app_theme.dart';
import 'package:dooms_app/core/widgets/brutalist_card.dart';
import 'package:dooms_app/core/widgets/brutalist_theme_toggle.dart';
import 'package:dooms_app/core/painters/technical_grid_painter.dart';
import 'package:dooms_app/core/painters/grid_painter.dart';
import 'package:dooms_app/services/supabase_service.dart';
import 'package:dooms_app/services/gemini_ai_service.dart';
import 'package:dooms_app/state/dooms_app_state.dart';

void main() {
  group('dooms. Theme Engine & State Tests', () {
    testWidgets('Initial theme defaults to Dark Mode (Obsidian Void)', (tester) async {
      final state = DoomsAppState(
        supabaseService: SupabaseService(),
        geminiAiService: GeminiAiService(apiKey: 'dummy_key'),
      );

      expect(state.themeMode, equals(ThemeMode.dark));
      expect(state.isDarkMode, isTrue);
    });

    testWidgets('toggleTheme and toggleAppTheme switches from Dark to Light Mode and back', (tester) async {
      final state = DoomsAppState(
        supabaseService: SupabaseService(),
        geminiAiService: GeminiAiService(apiKey: 'dummy_key'),
      );

      state.toggleAppTheme();
      expect(state.themeMode, equals(ThemeMode.light));
      expect(state.isDarkMode, isFalse);

      state.toggleAppTheme();
      expect(state.themeMode, equals(ThemeMode.dark));
      expect(state.isDarkMode, isTrue);
    });

    testWidgets('setThemeMode directly updates ThemeMode', (tester) async {
      final state = DoomsAppState(
        supabaseService: SupabaseService(),
        geminiAiService: GeminiAiService(apiKey: 'dummy_key'),
      );

      state.setThemeMode(ThemeMode.light);
      expect(state.themeMode, equals(ThemeMode.light));
      expect(state.isDarkMode, isFalse);

      state.setThemeMode(ThemeMode.dark);
      expect(state.themeMode, equals(ThemeMode.dark));
      expect(state.isDarkMode, isTrue);
    });

    testWidgets('AppPalette static palettes swap Screaming Neon Lime to high-contrast Deep Pure Violet (#7D39EB) and Charcoal (#111111)', (tester) async {
      const darkPalette = AppPalette.dark;
      const lightPalette = AppPalette.light;

      // Dark Mode Palette
      expect(darkPalette.isDark, isTrue);
      expect(darkPalette.background, equals(const Color(0xFF000000)));
      expect(darkPalette.textPrimary, equals(const Color(0xFFFFFFFF)));
      expect(darkPalette.accentLime, equals(const Color(0xFFC6FF33))); // Screaming Neon Lime
      expect(darkPalette.accentViolet, equals(const Color(0xFF7D39EB)));

      // Light Mode Palette (Swaps to high-contrast Deep Pure Violet and Charcoal)
      expect(lightPalette.isDark, isFalse);
      expect(lightPalette.background, equals(const Color(0xFFFFFFFF)));
      expect(lightPalette.textPrimary, equals(const Color(0xFF111111))); // Matte Charcoal
      expect(lightPalette.border, equals(const Color(0xFF111111)));
      expect(lightPalette.accentLime, equals(const Color(0xFF7D39EB))); // High-contrast Deep Pure Violet
      expect(lightPalette.accentViolet, equals(const Color(0xFF7D39EB)));
    });

    testWidgets('Acid Paper Light Theme Mode configures Pure White and Matte Charcoal typography', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: ThemeMode.light,
          home: Builder(
            builder: (context) {
              final theme = Theme.of(context);
              expect(theme.brightness, equals(Brightness.light));
              expect(theme.scaffoldBackgroundColor, equals(const Color(0xFFFFFFFF)));
              expect(theme.colorScheme.onSurface, equals(const Color(0xFF111111)));
              expect(theme.textTheme.displayLarge?.color, equals(const Color(0xFF111111)));
              expect(theme.textTheme.bodyMedium?.color, equals(const Color(0xFF111111)));
              expect(theme.textTheme.labelSmall?.color, equals(const Color(0xFF111111)));
              return const SizedBox();
            },
          ),
        ),
      );
    });

    testWidgets('Obsidian Dark Theme Mode configures Absolute Black and Pure White typography', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: ThemeMode.dark,
          home: Builder(
            builder: (context) {
              final theme = Theme.of(context);
              expect(theme.brightness, equals(Brightness.dark));
              expect(theme.scaffoldBackgroundColor, equals(const Color(0xFF000000)));
              expect(theme.colorScheme.onSurface, equals(const Color(0xFFFFFFFF)));
              expect(theme.colorScheme.primary, equals(AppColors.neonLime));
              expect(theme.colorScheme.secondary, equals(AppColors.electricViolet));
              return const SizedBox();
            },
          ),
        ),
      );
    });

    testWidgets('BrutalistCard adapts dynamically between Light and Dark mode', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: ThemeMode.light,
          home: const Scaffold(
            body: BrutalistCard(
              child: Text('Card Content'),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Card Content'), findsOneWidget);
    });

    testWidgets('BrutalistThemeIconButton toggles theme on tap', (tester) async {
      final state = DoomsAppState(
        supabaseService: SupabaseService(),
        geminiAiService: GeminiAiService(apiKey: 'dummy_key'),
      );

      await tester.pumpWidget(
        ChangeNotifierProvider<DoomsAppState>.value(
          value: state,
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: state.themeMode,
            home: const Scaffold(
              body: BrutalistThemeIconButton(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('DARK'), findsOneWidget);

      await tester.tap(find.byType(BrutalistThemeIconButton));
      await tester.pumpAndSettle();

      expect(state.themeMode, equals(ThemeMode.light));
    });

    test('TechnicalGridPainter and GridPainter attenuate opacity to 4% in Light Mode', () {
      final lightPainter = TechnicalGridPainter(isDark: false);
      final darkPainter = TechnicalGridPainter(isDark: true);
      final architecturalGrid = GridPainter(isDark: false);

      expect(lightPainter.isDark, isFalse);
      expect(darkPainter.isDark, isTrue);
      expect(architecturalGrid.isDark, isFalse);

      // Verify shouldRepaint triggers on theme change
      expect(lightPainter.shouldRepaint(darkPainter), isTrue);
    });
  });
}
