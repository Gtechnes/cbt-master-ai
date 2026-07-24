import 'package:cbt_master_ai_mobile/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('renders the application shell', (tester) async {
    await tester.pumpWidget(const CbtMasterAiApp());

    expect(find.text('CBT Master AI mobile application shell'), findsOneWidget);
  });
}
