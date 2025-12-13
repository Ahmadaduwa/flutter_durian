import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:durian_leaf_ai/ui/dashboard_screen.dart';
import 'package:durian_leaf_ai/providers/phenology_provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:durian_leaf_ai/utils/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() async {
    // Mock SharedPreferences (Must be done before accessing it)
    SharedPreferences.setMockInitialValues({});

    // Initialize FFI for SQLite in tests
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;

    // Initialize locale data
    await initializeDateFormatting();

    // Load default language for localization keys
    await AppLocalizations.loadLanguage();
  });

  testWidgets('DashboardScreen has PhenologyCalendarCard', (
    WidgetTester tester,
  ) async {
    // Build the widget tree
    await tester.pumpWidget(
      MultiProvider(
        providers: [ChangeNotifierProvider(create: (_) => PhenologyProvider())],
        child: MaterialApp(home: const DashboardScreen()),
      ),
    );

    // Pump once to allow frames to build, but don't wait for independent Futures (Geolocator) to complete.
    await tester.pump(const Duration(milliseconds: 500));

    // Verify PhenologyCalendarCard key or text exists
    expect(find.text('ปฏิทินทุเรียน (Phenology)'), findsOneWidget);
  });
}
