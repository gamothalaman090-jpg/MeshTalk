import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:meshtalk/app.dart';

void main() {
  testWidgets('MeshTalk App Smoke Test', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MeshTalkApp(),
      ),
    );
    expect(find.byType(MeshTalkApp), findsOneWidget);
  });
}
