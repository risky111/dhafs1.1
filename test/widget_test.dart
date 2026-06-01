import 'package:dhafs_cakees_local/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('shows login page on first launch', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final store = LocalStore(await SharedPreferences.getInstance());
    await store.ensureSeedData();

    await tester.pumpWidget(DhafsCakeesApp(store: store));

    expect(find.text('Masuk ke Dhaf\'s Cakees'), findsOneWidget);
    expect(find.text('Login'), findsOneWidget);
  });
}
