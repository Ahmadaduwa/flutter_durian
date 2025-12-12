import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../models/scan_model.dart';
import '../services/database_helper.dart';
import 'scan_detail_screen.dart';
import '../utils/app_localizations.dart';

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
                  return Dismissible(
                    key: Key(scan.id.toString()),
                    direction: DismissDirection.endToStart,
                    background: Container(
                      color: Colors.red,
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.only(right: 20),
                      child: const Icon(Icons.delete, color: Colors.white),
                    ),
                    onDismissed: (direction) async {
                      await DatabaseHelper().deleteScan(scan.id!);
                      // _refreshScans() is now called automatically via stream,
                      // but we might want to suppress it here to avoid double refresh
                      // or just let it be.
                      // Actually, if we delete, the stream fires.
                      // But Dismissible expects the item to be removed from the tree?
                      // Wait. FutureBuilder rebuilds the entire list.
                      // If stream fires, setState triggers, and FutureBuilder runs again.
                      // That works.
                    },
                    child: Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 2,
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(12),
                        leading: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.file(
                            File(scan.imagePath),
                            width: 60,
                            height: 60,
                            fit: BoxFit.cover,
                            errorBuilder: (c, o, s) => Container(
                              width: 60,
                              height: 60,
                              color: Colors.grey,
                              child: const Icon(Icons.broken_image),
                            ),
                          ),
                        ),
                        title: Text(
                          AppLocalizations.get(scan.label),
                          style: GoogleFonts.outfit(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              DateFormat('MMM dd, yyyy - HH:mm', lang).format(
                                DateTime.fromMillisecondsSinceEpoch(
                                  scan.timestamp,
                                ),
                              ),
                              style: GoogleFonts.outfit(
                                fontSize: 12,
                                color: Colors.grey,
                              ),
                            ),
                            if (scan.note != null && scan.note!.isNotEmpty)
                              Text(
                                "Note: ${scan.note}",
                                style: GoogleFonts.outfit(
                                  fontSize: 12,
                                  color: Colors.blueGrey,
                                  fontStyle: FontStyle.italic,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                          ],
                        ),
                        trailing: const Icon(
                          Icons.arrow_forward_ios,
                          size: 16,
                          color: Colors.grey,
                        ),
                        onTap: () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  ScanDetailScreen(scan: scan),
                            ),
                          );
                          _refreshScans();
                        },
                      ),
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
}
