import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'ui/main_screen.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'utils/app_localizations.dart';
import 'package:provider/provider.dart';
import 'providers/phenology_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting();

  // Load Saved Language
  await AppLocalizations.loadLanguage();

  // Obtain a list of the available cameras on the device.
  final cameras = await availableCameras();

  // Request permissions early
  await [Permission.camera, Permission.storage].request();

  runApp(MyApp(cameras: cameras));
}

class MyApp extends StatelessWidget {
  final List<CameraDescription> cameras;

  const MyApp({super.key, required this.cameras});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [ChangeNotifierProvider(create: (_) => PhenologyProvider())],
      child: MaterialApp(
        title: 'RooJai Durian',
        theme: ThemeData(
          fontFamily: 'Roboto', // Or a Thai font if you added one
          primarySwatch: Colors.green,
          useMaterial3: true,
        ),
        home: MainScreen(cameras: cameras),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
