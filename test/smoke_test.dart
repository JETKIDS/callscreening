import 'package:flutter_test/flutter_test.dart';
import 'package:call_screening_service/main.dart';

void main() {
  testWidgets('shows the call screening setup screen', (tester) async {
    await tester.pumpWidget(const CallScreeningApp());

    expect(find.text('Call Screening Setup'), findsOneWidget);
  });
}
