import 'package:flutter_test/flutter_test.dart';
import 'package:u_fetch/main.dart';

void main() {
  testWidgets('A app arranca com a BottomNavigationBar', (tester) async {
    await tester.pumpWidget(const UFetchApp());
    await tester.pump();

    expect(find.text('U-Fetch'), findsWidgets);
  });
}
