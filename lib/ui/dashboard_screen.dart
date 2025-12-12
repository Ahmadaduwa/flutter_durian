import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/database_helper.dart';
import '../models/scan_model.dart';
import 'package:intl/intl.dart';
import '../utils/app_localizations.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  Future<List<ScanModel>>? _statsFuture;
  StreamSubscription? _dbSubscription;

  @override
  void initState() {
    super.initState();
    _refreshStats();
    _dbSubscription = DatabaseHelper().onDatabaseChanged.listen((_) {
      _refreshStats();
    });
  }

  @override
  void dispose() {
    _dbSubscription?.cancel();
    super.dispose();
  }

  void _refreshStats() {
    if (mounted) {
      setState(() {
        _statsFuture = DatabaseHelper().getScans();
      });
    }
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
                onPressed: _refreshStats,
                icon: const Icon(Icons.refresh, color: Colors.blue),
              ),
            ],
          ),
          body: FutureBuilder<List<ScanModel>>(
            future: _statsFuture,
            builder: (context, snapshot) {
              if (!snapshot.hasData)
                return const Center(child: CircularProgressIndicator());

              final scans = snapshot.data!;
              final total = scans.length;
              final healthy = scans
                  .where((s) => s.label.toLowerCase().contains("healthy"))
                  .length;
              final diseased = total - healthy;
              final healthyPct = total == 0
                  ? 0
                  : (healthy / total * 100).toInt();

              return SingleChildScrollView(
                padding: const EdgeInsets.all(16),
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
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),
                    Text(
                      AppLocalizations.get('dashboard'),
                      style: GoogleFonts.outfit(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey[800],
                      ),
                    ),
                    const SizedBox(height: 16),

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
                    Text(
                      AppLocalizations.get('recent_activity'),
                      style: GoogleFonts.outfit(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey[800],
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
                                      s.label.toLowerCase().contains('healthy')
                                      ? Colors.green[100]
                                      : Colors.red[100],
                                  child: Icon(
                                    s.label.toLowerCase().contains('healthy')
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
                                  DateFormat('HH:mm - MMM d', lang).format(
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
                ),
              );
            },
          ),
        );
      },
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
