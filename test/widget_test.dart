import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:babel_gold_ads/app.dart';

void main() {
  testWidgets('App should render login screen', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: BabelGoldApp(),
      ),
    );

    // يجب أن تظهر شاشة تسجيل الدخول
    expect(find.text('تسجيل الدخول'), findsAny);
  });
}
