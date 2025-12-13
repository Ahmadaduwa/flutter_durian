import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:geolocator/geolocator.dart'; // Added for Location
import '../models/scan_model.dart';
import '../models/weather_model.dart'; // Added
import '../services/database_helper.dart';

import '../services/weather_repository.dart'; // Added
import 'package:intl/intl.dart';
import '../utils/app_localizations.dart';
import 'widgets/weather_card.dart'; // Added extracted widget

import 'widgets/phenology_calendar_card.dart';
import 'widgets/phenology_help_dialog.dart';

import 'widgets/stat_card.dart';
import 'activity_list_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late Future<List<ScanModel>> _statsFuture;
  // late Future<SeasonModel?> _seasonFuture; // Replaced by PhenologyProvider
  Future<WeatherModel?>? _weatherFuture;
  StreamSubscription? _dbSubscription;
  final WeatherRepository _weatherRepo = WeatherRepository();

  @override
  void initState() {
    super.initState();
    _refreshData();
    _initWeather();
    _dbSubscription = DatabaseHelper().onDatabaseChanged.listen((_) {
      _refreshData();
    });
  }

  @override
  void dispose() {
    _dbSubscription?.cancel();
    super.dispose();
  }

  Future<void> _initWeather() async {
    setState(() {
      _weatherFuture = _fetchWeatherWithLocation();
    });
  }

  Future<WeatherModel?> _fetchWeatherWithLocation() async {
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          throw Exception('Location permission denied');
        }
      }

      if (permission == LocationPermission.deniedForever) {
        throw Exception('Location permission denied forever');
      }

      // Add timeout to prevent hanging
      Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 5),
        ),
      );

      return await _weatherRepo.getWeather(
        position.latitude,
        position.longitude,
      );
    } catch (e) {
      debugPrint("Weather Error: $e");
      return null; // Return null on error so UI shows "Unavailable" instead of spinning
    }
  }

  void _refreshData() {
    if (mounted) {
      setState(() {
        _statsFuture = DatabaseHelper().getScans();
        // _seasonFuture = DatabaseHelper().getCurrentSeason();
      });
    }
  }

  Future<void> _handleRefresh() async {
    _refreshData();
    _initWeather();
    await Future.delayed(const Duration(milliseconds: 500));
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: AppLocalizations.languageNotifier,
      builder: (context, lang, child) {
        return Scaffold(
          backgroundColor: const Color(0xFFF8F9FA),
          appBar: AppBar(
            title: Text(
              AppLocalizations.get('dashboard'),
              style: GoogleFonts.outfit(
                color: Colors.black,
                fontWeight: FontWeight.bold,
              ),
            ),
            backgroundColor: Colors.white,
            elevation: 0,
            actions: [
              IconButton(
                onPressed: () {
                  showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    backgroundColor: Colors.transparent,
                    builder: (context) => const PhenologyHelpDialog(),
                  );
                },
                icon: const Icon(Icons.settings, color: Colors.blue),
              ),
              IconButton(
                onPressed: _refreshData,
                icon: const Icon(Icons.refresh, color: Colors.blue),
              ),
            ],
          ),
          body: RefreshIndicator(
            onRefresh: _handleRefresh,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              physics: const AlwaysScrollableScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Welcome Card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF2C3E50), Color(0xFF3498DB)],
                      ),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.blue.withValues(alpha: 0.3),
                          blurRadius: 10,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppLocalizations.get('welcome'),
                          style: GoogleFonts.outfit(
                            color: Colors.white70,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          AppLocalizations.get('app_name'),
                          style: GoogleFonts.outfit(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                "${AppLocalizations.get('today')}: ${DateFormat('EEE, MMM d', lang).format(DateTime.now())}",
                                style: GoogleFonts.outfit(color: Colors.white),
                              ),
                            ),
                            const Spacer(),
                            GestureDetector(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        const ActivityListScreen(),
                                  ),
                                );
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.book,
                                      size: 16,
                                      color: Color(0xFF2C3E50),
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      "GAP Logbook",
                                      style: GoogleFonts.outfit(
                                        color: const Color(0xFF2C3E50),
                                        fontWeight: FontWeight.bold,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Weather & Advisory Card
                  FutureBuilder<WeatherModel?>(
                    future: _weatherFuture,
                    builder: (context, snapshot) {
                      return WeatherCard(
                        weather: snapshot.data,
                        isLoading:
                            snapshot.connectionState == ConnectionState.waiting,
                        error: snapshot.hasError
                            ? snapshot.error.toString()
                            : null,
                        onRetry: () {
                          setState(() {
                            _initWeather();
                          });
                        },
                      );
                    },
                  ),

                  // Lifecycle Calendar Card (Replaced by Phenology)
                  Text(
                    AppLocalizations.get('lifecycle_calendar'),
                    style: GoogleFonts.outfit(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[800],
                    ),
                  ),
                  const SizedBox(height: 16),
                  const PhenologyCalendarCard(),

                  // Keeping existing season logic for backwards compatibility if needed,
                  // but Phenology Card is now the primary display.
                  // FutureBuilder<SeasonModel?>(... removed ...)
                  const SizedBox(height: 24),

                  // Stats Section
                  Text(
                    AppLocalizations.get('dashboard'),
                    style: GoogleFonts.outfit(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[800],
                    ),
                  ),
                  const SizedBox(height: 16),
                  FutureBuilder<List<ScanModel>>(
                    future: _statsFuture,
                    builder: (context, snapshot) {
                      if (!snapshot.hasData) {
                        return const SizedBox(
                          height: 100,
                          child: Center(child: CircularProgressIndicator()),
                        );
                      }

                      final scans = snapshot.data!;
                      final total = scans.length;
                      final healthy = scans
                          .where(
                            (s) => s.label.toLowerCase().contains("healthy"),
                          )
                          .length;
                      final diseased = total - healthy;
                      final healthyPct = total == 0
                          ? 0
                          : (healthy / total * 100).toInt();

                      return Column(
                        children: [
                          // Stats Grid
                          Row(
                            children: [
                              Expanded(
                                child: StatCard(
                                  title: AppLocalizations.get('total_scans'),
                                  value: "$total",
                                  color: Colors.orange,
                                  icon: Icons.history,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: StatCard(
                                  title: AppLocalizations.get('healthy_pct'),
                                  value: "$healthyPct%",
                                  color: Colors.green,
                                  icon: Icons.eco,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: StatCard(
                                  title: AppLocalizations.get('issues_found'),
                                  value: "$diseased",
                                  color: Colors.redAccent,
                                  icon: Icons.warning_amber,
                                ),
                              ),
                              const SizedBox(width: 16),
                              const Spacer(), // Placeholder for 4th card
                            ],
                          ),

                          const SizedBox(height: 32),
                          Container(
                            width: double.infinity,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              AppLocalizations.get('recent_activity'),
                              style: GoogleFonts.outfit(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.grey[800],
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Recent List
                          if (scans.isEmpty)
                            Center(
                              child: Padding(
                                padding: const EdgeInsets.all(32),
                                child: Text(
                                  AppLocalizations.get('no_scans'),
                                  style: GoogleFonts.outfit(color: Colors.grey),
                                ),
                              ),
                            )
                          else
                            ...scans
                                .take(3)
                                .map(
                                  (s) => Card(
                                    margin: const EdgeInsets.only(bottom: 12),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: ListTile(
                                      leading: CircleAvatar(
                                        backgroundColor:
                                            s.label.toLowerCase().contains(
                                              'healthy',
                                            )
                                            ? Colors.green[100]
                                            : Colors.red[100],
                                        child: Icon(
                                          s.label.toLowerCase().contains(
                                                'healthy',
                                              )
                                              ? Icons.check
                                              : Icons.warning,
                                          color:
                                              s.label.toLowerCase().contains(
                                                'healthy',
                                              )
                                              ? Colors.green
                                              : Colors.red,
                                        ),
                                      ),
                                      title: Text(
                                        AppLocalizations.get(s.label),
                                        style: GoogleFonts.outfit(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      subtitle: Text(
                                        DateFormat(
                                          'HH:mm - MMM d',
                                          lang,
                                        ).format(
                                          DateTime.fromMillisecondsSinceEpoch(
                                            s.timestamp,
                                          ),
                                        ),
                                      ),
                                      trailing: Text(
                                        "${(s.confidence * 100).toInt()}%",
                                        style: GoogleFonts.outfit(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
