import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../models/activity_model.dart';
import '../services/database_helper.dart';
import '../services/export_service.dart';
import '../utils/app_localizations.dart';
import 'add_activity_screen.dart';

class ActivityListScreen extends StatefulWidget {
  const ActivityListScreen({super.key});

  @override
  State<ActivityListScreen> createState() => _ActivityListScreenState();
}

class _ActivityListScreenState extends State<ActivityListScreen> {
  Future<List<ActivityModel>>? _activitiesFuture;

  @override
  void initState() {
    super.initState();
    _refreshList();
  }

  void _refreshList() {
    setState(() {
      _activitiesFuture = DatabaseHelper().getActivities();
    });
  }

  Future<void> _handleExport() async {
    // Show loading indicator
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    try {
      final logs = await DatabaseHelper().getActivities();
      final path = await ExportService.generateCSV(logs);

      if (mounted) {
        Navigator.pop(context); // Close loading

        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text("Export Successful"),
            content: Text("File saved at:\n$path"),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("OK"),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        Navigator.pop(context); // Close loading
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Export failed: $e")));
      }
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
              AppLocalizations.get('gap_logbook'),
              style: GoogleFonts.outfit(
                color: Colors.black,
                fontWeight: FontWeight.bold,
              ),
            ),
            backgroundColor: Colors.white,
            elevation: 0,
            iconTheme: const IconThemeData(color: Colors.black),
            actions: [
              IconButton(
                icon: const Icon(Icons.download),
                tooltip: AppLocalizations.get('export_csv'),
                onPressed: _handleExport,
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton(
            onPressed: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const AddActivityScreen(),
                ),
              );
              if (result == true) {
                _refreshList();
              }
            },
            backgroundColor: Colors.green,
            child: const Icon(Icons.add),
          ),
          body: FutureBuilder<List<ActivityModel>>(
            future: _activitiesFuture,
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }

              final logs = snapshot.data!;
              if (logs.isEmpty) {
                return Center(
                  child: Text(
                    AppLocalizations.get('tap_to_add'),
                    style: GoogleFonts.outfit(color: Colors.grey),
                  ),
                );
              }

              return ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: logs.length,
                separatorBuilder: (context, index) =>
                    const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final log = logs[index];
                  final date = DateTime.fromMillisecondsSinceEpoch(
                    log.timestamp,
                  );

                  // Helper to map DB value to localized key
                  String localizedActivity = _getLocalizedActivity(
                    log.activityType,
                  );

                  return Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withValues(alpha: 0.05),
                          blurRadius: 5,
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.green.shade50,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            _getIconForActivity(log.activityType),
                            color: Colors.green,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                localizedActivity,
                                style: GoogleFonts.outfit(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                "${log.inputName} • ${log.quantity} ${log.unit}",
                                style: GoogleFonts.outfit(
                                  color: Colors.grey[600],
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              DateFormat('MMM d').format(date),
                              style: GoogleFonts.outfit(
                                fontWeight: FontWeight.bold,
                                color: Colors.grey[800],
                              ),
                            ),
                            Text(
                              DateFormat('yyyy').format(date),
                              style: GoogleFonts.outfit(
                                fontSize: 12,
                                color: Colors.grey[500],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          ),
        );
      },
    );
  }

  String _getLocalizedActivity(String type) {
    switch (type) {
      case 'Fertilizing':
        return AppLocalizations.get('act_fertilizing');
      case 'Spraying Chemicals':
        return AppLocalizations.get('act_spraying');
      case 'Watering':
        return AppLocalizations.get('act_watering');
      case 'Disease Checking':
        return AppLocalizations.get('act_disease_check');
      case 'Harvesting':
        return AppLocalizations.get('act_harvesting');
      case 'Pruning':
        return AppLocalizations.get('act_pruning');
      default:
        return type;
    }
  }

  IconData _getIconForActivity(String type) {
    switch (type) {
      case 'Fertilizing':
        return Icons.eco;
      case 'Spraying Chemicals':
        return Icons.science;
      case 'Watering':
        return Icons.water_drop;
      case 'Harvesting':
        return Icons.shopping_basket;
      case 'Disease Checking':
        return Icons.search;
      default:
        return Icons.agriculture;
    }
  }
}
