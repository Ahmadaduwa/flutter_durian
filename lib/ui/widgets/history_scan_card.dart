import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../models/scan_model.dart';
import '../../utils/app_localizations.dart';

class HistoryScanCard extends StatelessWidget {
  final ScanModel scan;
  final VoidCallback onTap;
  final Function(DismissDirection) onDismissed;
  final String lang;

  const HistoryScanCard({
    super.key,
    required this.scan,
    required this.onTap,
    required this.onDismissed,
    required this.lang,
  });

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: Key(scan.id.toString()),
      direction: DismissDirection.endToStart,
      background: Container(
        color: Colors.red,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      onDismissed: onDismissed,
      child: Card(
        margin: const EdgeInsets.only(bottom: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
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
                DateFormat(
                  'MMM dd, yyyy - HH:mm',
                  lang,
                ).format(DateTime.fromMillisecondsSinceEpoch(scan.timestamp)),
                style: GoogleFonts.outfit(fontSize: 12, color: Colors.grey),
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
          onTap: onTap,
        ),
      ),
    );
  }
}
