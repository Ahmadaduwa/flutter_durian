import 'package:flutter_test/flutter_test.dart';
import 'package:durian_leaf_ai/main.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  setUpAll(() {
    // Initialize FFI for sqflite in tests
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  testWidgets('App loads and renders dashboard smoke test', (
    WidgetTester tester,
  ) async {
    // Initialize date formatting for localization
    await initializeDateFormatting('en', null);
    await initializeDateFormatting('th', null);

    // Build our app and trigger a frame.
    await tester.pumpWidget(const MyApp(cameras: []));

    // Wait for initial data loading without waiting for infinite animations
    await tester.pump(const Duration(seconds: 2));
    await tester.pump(const Duration(seconds: 2));

    // Verify that the dashboard title is present (checking english as default)
    // The exact text depends on AppLocalizations, assuming 'Dashboard' or 'Durian Leaf AI'
    // Based on previous file reads, 'app_name' is 'Durian Leaf AI'

    // Check for App Name or some static text that should appear
    // We saw 'Dashboard' text in the AppBar in DashboardScreen
    expect(
      find.text('Dashboard'),
      findsWidgets,
    ); // findsWidgets because it might be in title and body
  });
}
