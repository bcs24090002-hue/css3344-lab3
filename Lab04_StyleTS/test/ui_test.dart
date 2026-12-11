import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:style_ts/main.dart';
import 'package:style_ts/models.dart';

void main() {
  for (final viewport in <(String, Size)>[
    ('phone', const Size(393, 852)),
    ('desktop', const Size(1280, 800)),
  ]) {
    final (label, size) = viewport;
    group('$label layout', () {
      Future<void> showSelector(
        WidgetTester tester, {
        VoidCallback? onBack,
        VoidCallback? onLogout,
        ValueChanged<String>? onSave,
      }) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = size;
        addTearDown(tester.view.resetPhysicalSize);
        await tester.pumpWidget(
          MaterialApp(
            home: AestheticScreen(
              user: User(1, 'demo@example.com', null),
              onSave: onSave ?? (_) {},
              onLogout: onLogout ?? () {},
              onBack: onBack,
            ),
          ),
        );
        await tester.pumpAndSettle();
      }

      testWidgets('renders aesthetic selector on this screen size', (
        tester,
      ) async {
        await showSelector(tester);
        expect(find.text('Choose your aesthetic'), findsOneWidget);
        expect(find.text('Grunge'), findsOneWidget);
      });

      testWidgets('selection enables save and returns selected style', (
        tester,
      ) async {
        String? saved;
        await showSelector(tester, onSave: (value) => saved = value);
        expect(
          tester
              .widget<FilledButton>(
                find.widgetWithText(FilledButton, 'Save my aesthetic'),
              )
              .onPressed,
          isNull,
        );
        await tester.tap(find.text('Grunge'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Save my aesthetic'));
        expect(saved, 'grunge');
      });

      testWidgets('logout action can be invoked', (tester) async {
        var loggedOut = false;
        await showSelector(tester, onLogout: () => loggedOut = true);
        await tester.tap(find.byIcon(Icons.logout));
        expect(loggedOut, isTrue);
      });

      testWidgets('back action can be invoked', (tester) async {
        var wentBack = false;
        await showSelector(tester, onBack: () => wentBack = true);
        await tester.tap(find.byIcon(Icons.arrow_back));
        expect(wentBack, isTrue);
      });
    });
  }
}
