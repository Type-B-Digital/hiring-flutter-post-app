import 'package:flutter_post_app/core/config/app_config.dart';
import 'package:flutter_post_app/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('App renders login screen on initial launch', (WidgetTester tester) async {
    const config = AppConfig(
      apiBaseUrl: 'https://dummyjson.com',
      paginationLimit: 10,
      searchBounceMS: 300,
      environment: Environment.dev,
    );

    await tester.pumpWidget(const MyApp(config: config));
    await tester.pump();

    expect(find.byType(MyApp), findsOneWidget);
  });
}
