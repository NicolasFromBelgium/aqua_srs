import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:aqua_srs/brand.dart';
import 'package:aqua_srs/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('launch starts dark and lands on the welcome page', (tester) async {
    final brand = await Brand.load();
    await tester.pumpWidget(BrandApp(brand: brand));
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.byKey(const Key('mark-square-0')), findsOneWidget);
    expect(find.byKey(const Key('mark-square-3')), findsOneWidget);
    expect(tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor, brand.ink);
    expect(tester.widget<Opacity>(find.byKey(const Key('welcome'))).opacity, 0);

    await tester.pump(const Duration(milliseconds: 3400));

    expect(tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor, brand.paper);
    expect(tester.widget<Opacity>(find.byKey(const Key('welcome'))).opacity, 1);
    expect(find.text(brand.welcome), findsOneWidget);
    expect(find.text(brand.wordmark), findsOneWidget);
    expect(find.text(brand.tagline), findsOneWidget);
  });
}
