import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:package_info_plus/package_info_plus.dart';
import '../services/database_helper.dart';
import '../utils/app_localizations.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: AppLocalizations.languageNotifier,
      builder: (context, lang, child) {
        return Scaffold(
          backgroundColor: const Color(0xFFF5F5F5),
          appBar: AppBar(
            title: Text(
              AppLocalizations.get('settings'),
              style: GoogleFonts.outfit(
                color: Colors.black,
                fontWeight: FontWeight.bold,
              ),
            ),
            backgroundColor: Colors.white,
            elevation: 0,
            automaticallyImplyLeading: false,
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _buildSectionHeader(
                "General",
              ), // You might want to localize this too if rigorous
              Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(
                        Icons.delete_outline,
                        color: Colors.red,
                      ),
                      title: Text(
                        AppLocalizations.get('clear_all'),
                        style: GoogleFonts.outfit(fontWeight: FontWeight.w500),
                      ),
                      onTap: _showClearHistoryConfirmation,
                    ),
                    const Divider(),
                    ListTile(
                      leading: const Icon(Icons.language, color: Colors.blue),
                      title: Text(
                        AppLocalizations.get('language'),
                        style: GoogleFonts.outfit(fontWeight: FontWeight.w500),
                      ),
                      trailing: DropdownButton<String>(
                        value: lang,
                        underline: Container(),
                        items: const [
                          DropdownMenuItem(value: 'en', child: Text("English")),
                          DropdownMenuItem(value: 'th', child: Text("ไทย")),
                        ],
                        onChanged: (String? newValue) {
                          if (newValue != null) {
                            AppLocalizations.switchLanguage(newValue);
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              _buildSectionHeader(
                AppLocalizations.get('app_name'),
              ), // Reuse app name as section header or add new key
              Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(
                        Icons.info_outline,
                        color: Colors.grey,
                      ),
                      title: Text(
                        AppLocalizations.get('version'),
                        style: GoogleFonts.outfit(fontWeight: FontWeight.w500),
                      ),
                      trailing: FutureBuilder<PackageInfo>(
                        future: PackageInfo.fromPlatform(),
                        builder: (context, snapshot) {
                          return Text(
                            snapshot.data?.version ?? "1.0.0",
                            style: GoogleFonts.outfit(color: Colors.grey),
                          );
                        },
                      ),
                    ),
                    const Divider(),
                    ListTile(
                      leading: const Icon(
                        Icons.person_outline,
                        color: Colors.grey,
                      ),
                      title: Text(
                        AppLocalizations.get('developer'),
                        style: GoogleFonts.outfit(fontWeight: FontWeight.w500),
                      ),
                      trailing: Text(
                        "Durian AI Team",
                        style: GoogleFonts.outfit(color: Colors.grey),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showClearHistoryConfirmation() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppLocalizations.get('confirm_delete')),
        content: Text(AppLocalizations.get('confirm_delete_msg')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              AppLocalizations.get('cancel'),
              style: const TextStyle(color: Colors.grey),
            ),
          ),
          TextButton(
            onPressed: () async {
              // Capture the navigator and scaffold messenger before the async gap
              final navigator = Navigator.of(context);
              final messenger = ScaffoldMessenger.of(context);

              await DatabaseHelper().deleteAllScans();

              // Check if the widget is still in the tree
              if (context.mounted) {
                navigator.pop();
                messenger.showSnackBar(
                  SnackBar(
                    content: Text(AppLocalizations.get('success_cleared')),
                    backgroundColor: Colors.green,
                  ),
                );
              }
            },
            child: Text(
              AppLocalizations.get('delete'),
              style: const TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 8, bottom: 8),
      child: Text(
        title.toUpperCase(),
        style: GoogleFonts.outfit(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Colors.grey[600],
        ),
      ),
    );
  }
}
