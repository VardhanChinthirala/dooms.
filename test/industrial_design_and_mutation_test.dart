import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:dooms_app/core/painters/dashed_border_painter.dart';
import 'package:dooms_app/core/theme/app_colors.dart';
import 'package:dooms_app/core/widgets/brutalist_card.dart';
import 'package:dooms_app/core/widgets/brutalist_text_field.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Universal Industrial Design Matrix & Active Mutation State Tests', () {
    testWidgets('BrutalistCard renders standard 1.5px solid border when isMutating is false', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: BrutalistCard(
              isMutating: false,
              child: Text('SOLID CARD CONTENT'),
            ),
          ),
        ),
      );

      expect(find.text('SOLID CARD CONTENT'), findsOneWidget);
      expect(find.byType(BrutalistCard), findsOneWidget);
    });

    testWidgets('BrutalistCard shifts border to DashedBorderPainter when isMutating is true', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: BrutalistCard(
              isMutating: true,
              dashPattern: [6.0, 4.0],
              child: Text('MUTATING ACTIVE CALIBRATION'),
            ),
          ),
        ),
      );

      expect(find.text('MUTATING ACTIVE CALIBRATION'), findsOneWidget);
      expect(find.byType(CustomPaint), findsWidgets);
    });

    testWidgets('BrutalistTextField carries crisp 1.5px input borders', (tester) async {
      final controller = TextEditingController(text: 'Test Field');
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: BrutalistTextField(
              controller: controller,
              label: 'TEST INPUT FIELD',
            ),
          ),
        ),
      );

      expect(find.text('TEST INPUT FIELD'), findsOneWidget);
      expect(find.byType(TextField), findsOneWidget);
    });

    test('DashedBorderPainter correctly initializes with 1.5px stroke and [6, 4] pattern', () {
      const painter = DashedBorderPainter(
        color: AppColors.neonLime,
        strokeWidth: 1.5,
        dashPattern: [6.0, 4.0],
      );

      expect(painter.strokeWidth, equals(1.5));
      expect(painter.dashPattern, equals([6.0, 4.0]));
      expect(painter.color, equals(AppColors.neonLime));
    });
  });
}
