import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/scan_model.dart';
import '../services/database_helper.dart';
import 'scan_detail_screen.dart';
import '../utils/app_localizations.dart';
import 'widgets/history_scan_card.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  late Future<List<ScanModel>> _scansFuture;
  StreamSubscription? _dbSubscription;

  @override
  void initState() {
    super.initState();
    _refreshScans();
    _dbSubscription = DatabaseHelper().onDatabaseChanged.listen((_) {
      _refreshScans();
    });
  }

  @override
  void dispose() {
    _dbSubscription?.cancel();
    super.dispose();
  }

  void _refreshScans() {
    setState(() {
      _scansFuture = DatabaseHelper().getScans();
    });
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: AppLocalizations.languageNotifier,
      builder: (context, lang, child) {
        return Scaffold(
          backgroundColor: const Color(0xFFF5F5F5),
          appBar: AppBar(
            title: Text(
              AppLocalizations.get('history'),
              style: GoogleFonts.outfit(
                color: Colors.black,
                fontWeight: FontWeight.bold,
              ),
            ),
            backgroundColor: Colors.white,
            elevation: 0,
            iconTheme: const IconThemeData(color: Colors.black),
          ),
          body: FutureBuilder<List<ScanModel>>(
            future: _scansFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              } else if (snapshot.hasError) {
                return Center(child: Text("Error: ${snapshot.error}"));
              } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return Center(
                  child: Text(
                    AppLocalizations.get('no_scans'),
                    style: GoogleFonts.outfit(color: Colors.grey),
                  ),
                );
              }

              final scans = snapshot.data!;
              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: scans.length,
                itemBuilder: (context, index) {
                  final scan = scans[index];
                  return HistoryScanCard(
                    scan: scan,
                    lang: lang,
                    onTap: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ScanDetailScreen(scan: scan),
                        ),
                      );
                      _refreshScans();
                    },
                    onDismissed: (direction) async {
                      await DatabaseHelper().deleteScan(scan.id!);
                      _refreshScans();
                    },
                  );
                },
              );
            },
          ),
        );
      },
    );
  }
}
