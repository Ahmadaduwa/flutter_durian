import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/disease_model.dart';
import '../utils/app_localizations.dart';

class EncyclopediaDetailScreen extends StatelessWidget {
  final DiseaseModel disease;

  const EncyclopediaDetailScreen({super.key, required this.disease});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 200.0,
            floating: false,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                disease.name,
                style: GoogleFonts.outfit(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  shadows: [
                    const Shadow(
                      offset: Offset(0, 1),
                      blurRadius: 3.0,
                      color: Colors.black45,
                    ),
                  ],
                ),
              ),
              background: Container(
                color: Colors.green.shade700,
                child: Center(
                  child: Icon(
                    Icons.spa,
                    size: 80,
                    color: Colors.white.withValues(alpha: 0.5),
                  ),
                ),
                // Note: Use Image.asset(disease.imageAsset, fit: BoxFit.cover) here when assets are ready
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSection(
                    context,
                    AppLocalizations.get('symptoms'),
                    disease.symptoms,
                    Icons.warning_amber_rounded,
                    Colors.orange,
                  ),
                  const SizedBox(height: 16),
                  _buildSection(
                    context,
                    AppLocalizations.get('treatment'),
                    disease.treatment,
                    Icons.medical_services_outlined,
                    Colors.blue,
                  ),
                  const SizedBox(height: 16),
                  _buildSection(
                    context,
                    AppLocalizations.get('prevention'),
                    disease.prevention,
                    Icons.shield_outlined,
                    Colors.green,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection(
    BuildContext context,
    String title,
    String content,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(width: 8),
              Text(
                title,
                style: GoogleFonts.outfit(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: color.withAlpha(200), // Slightly darker than primary
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            content,
            style: GoogleFonts.outfit(
              fontSize: 15,
              height: 1.5,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }
}
