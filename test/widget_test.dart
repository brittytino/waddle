import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:p70/main.dart';

void main() {
  testWidgets('Project 70 launches cleanly', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: Project70App(),
      ),
    );
    expect(find.byType(Project70App), findsOneWidget);

    // Drift closes its query streams on a zero-length timer, so let it run.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(Duration.zero);
  });
}
