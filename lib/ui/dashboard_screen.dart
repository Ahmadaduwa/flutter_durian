import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:geolocator/geolocator.dart'; // Added for Location
import '../models/scan_model.dart';
import '../models/season_model.dart';
import '../models/weather_model.dart'; // Added
import '../services/database_helper.dart';
import '../services/lifecycle_service.dart';
import '../services/weather_repository.dart'; // Added
import 'package:intl/intl.dart';
import '../utils/app_localizations.dart';
import 'season_input_screen.dart';
import 'activity_list_screen.dart';
import 'widgets/weather_card.dart'; // Added extracted widget

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late Future<List<ScanModel>> _statsFuture;
  late Future<SeasonModel?> _seasonFuture;
  Future<WeatherModel?>? _weatherFuture; // Added
  StreamSubscription? _dbSubscription;
  final WeatherRepository _weatherRepo = WeatherRepository(); // Added

  @override
  void initState() {
    super.initState();
    _refreshData();
    _initWeather(); // Start weather fetch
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
    // 1. Check Permissions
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

    // 2. Get Location & Fetch Weather
    // Note: using getCurrentPosition might be slow, so we do it inside the future
    Position position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.medium,
    );

    return _weatherRepo.getWeather(position.latitude, position.longitude);
  }

  void _refreshData() {
    if (mounted) {
      setState(() {
        _statsFuture = DatabaseHelper().getScans();
        _seasonFuture = DatabaseHelper().getCurrentSeason();
        // We don't refresh weather here automatically on every DB change to avoid spamming API,
        // but user can pull-to-refresh.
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
                          color: Colors.blue.withOpacity(0.3),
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
                                color: Colors.white.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                "${AppLocalizations.get('today')}: ${DateFormat('EEE, MMM d', lang).format(DateTime.now())}",
                                style: GoogleFonts.outfit(color: Colors.white),
                              ),
                            ),
                            const Spacer(),
                            // GAP Logbook Button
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

                  // Lifecycle Calendar Card
                  Text(
                    AppLocalizations.get('lifecycle_calendar'),
                    style: GoogleFonts.outfit(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[800],
                    ),
                  ),
                  const SizedBox(height: 16),
                  FutureBuilder<SeasonModel?>(
                    future: _seasonFuture,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      final season = snapshot.data;
                      if (season == null) {
                        return _buildStartSeasonCard();
                      }

                      return _buildLifecycleCard(season);
                    },
                  ),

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
                                child: _buildStatCard(
                                  AppLocalizations.get('total_scans'),
                                  "$total",
                                  Colors.orange,
                                  Icons.history,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: _buildStatCard(
                                  AppLocalizations.get('healthy_pct'),
                                  "$healthyPct%",
                                  Colors.green,
                                  Icons.eco,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: _buildStatCard(
                                  AppLocalizations.get('issues_found'),
                                  "$diseased",
                                  Colors.redAccent,
                                  Icons.warning_amber,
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
                                )
                                .toList(),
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

  Widget _buildStartSeasonCard() {
    return GestureDetector(
      onTap: () async {
        final result = await Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const SeasonInputScreen()),
        );
        if (result == true) {
          _refreshData();
        }
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.green.shade50,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.green.shade200),
        ),
        child: Column(
          children: [
            const Icon(Icons.add_circle_outline, size: 48, color: Colors.green),
            const SizedBox(height: 12),
            Text(
              AppLocalizations.get('start_new_season'),
              style: GoogleFonts.outfit(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.green.shade800,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLifecycleCard(SeasonModel season) {
    final days = LifecycleService.calculateDaysSinceFlowering(
      season.floweringDate,
    );
    final stageKey = LifecycleService.getStageKey(days);
    final adviceKey = LifecycleService.getAdviceKey(days);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(color: Colors.orange.shade100),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    season.name,
                    style: GoogleFonts.outfit(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),
                  Text(
                    "$days ${AppLocalizations.get('days_since_flowering')}",
                    style: GoogleFonts.outfit(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.orange.shade800,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.orange.shade50,
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.wb_sunny, color: Colors.orange),
              ),
            ],
          ),

          const Divider(height: 32),

          Text(
            AppLocalizations.get('current_stage_label'),
            style: GoogleFonts.outfit(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Colors.grey[500],
              letterSpacing: 1.1,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            AppLocalizations.get(stageKey),
            style: GoogleFonts.outfit(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),

          const SizedBox(height: 16),

          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.blue.shade50,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.tips_and_updates,
                  color: Colors.blue,
                  size: 20,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    AppLocalizations.get(adviceKey),
                    style: GoogleFonts.outfit(
                      fontSize: 14,
                      color: Colors.blue.shade900,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(
    String title,
    String value,
    Color color,
    IconData icon,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 10),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(height: 16),
          Text(
            value,
            style: GoogleFonts.outfit(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: GoogleFonts.outfit(color: Colors.grey[600], fontSize: 13),
          ),
        ],
      ),
    );
  }
}
