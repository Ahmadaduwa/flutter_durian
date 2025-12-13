import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../models/durian_stage.dart';
import '../../providers/phenology_provider.dart';

class PhenologyCalendarCard extends StatelessWidget {
  const PhenologyCalendarCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<PhenologyProvider>(
      builder: (context, provider, child) {
        final plan = provider.currentPlan!;
        // Format dates
        final dateFormat = DateFormat('dd MMM yyyy', 'th');

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.green.withValues(alpha: 0.1),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
            border: Border.all(color: Colors.green.shade100),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header & Stage Selector
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      'ปฏิทินทุเรียน (Phenology)',
                      style: GoogleFonts.outfit(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.green.shade50,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.green.shade200),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<DurianStage>(
                        value: provider.selectedStage,
                        isDense: true,
                        icon: const Icon(
                          Icons.arrow_drop_down,
                          color: Colors.green,
                        ),
                        style: GoogleFonts.outfit(
                          color: Colors.green.shade800,
                          fontWeight: FontWeight.bold,
                        ),
                        items: DurianStage.values.map((stage) {
                          return DropdownMenuItem(
                            value: stage,
                            child: Text(stage.nameTH),
                          );
                        }).toList(),
                        onChanged: (newValue) {
                          if (newValue != null) {
                            provider.updateStage(newValue);
                          }
                        },
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // Date Selection (Optional: could be a button to change date)
              GestureDetector(
                onTap: () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate: provider.selectedDate,
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2030),
                  );
                  if (date != null) {
                    provider.updateDate(date);
                  }
                },
                child: Row(
                  children: [
                    Icon(
                      Icons.calendar_today,
                      size: 16,
                      color: Colors.grey[600],
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'วันที่สังเกต: ${dateFormat.format(provider.selectedDate)}',
                      style: GoogleFonts.outfit(color: Colors.grey[700]),
                    ),
                    const SizedBox(width: 4),
                    Icon(Icons.edit, size: 14, color: Colors.green[400]),
                  ],
                ),
              ),

              const Divider(height: 32),

              // Results: Bloom & Harvest
              Row(
                children: [
                  Expanded(
                    child: _buildDateInfo(
                      'วันดอกบาน',
                      '(Bloom Date)',
                      dateFormat.format(plan.bloomDate),
                      Colors.orange,
                      Icons.local_florist,
                    ),
                  ),
                  Container(
                    width: 1,
                    height: 40,
                    color: Colors.grey[300],
                    margin: const EdgeInsets.symmetric(horizontal: 16),
                  ),
                  Expanded(
                    child: _buildDateInfo(
                      'วันเก็บเกี่ยว',
                      '(Harvest)',
                      dateFormat.format(plan.harvestDate),
                      Colors.green,
                      Icons.agriculture,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // Stage Description
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  provider.selectedStage.description,
                  style: GoogleFonts.outfit(
                    color: Colors.blue.shade900,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDateInfo(
    String labelTH,
    String labelEN,
    String dateStr,
    Color color,
    IconData icon,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 4),
            Text(
              labelTH,
              style: GoogleFonts.outfit(
                fontSize: 12,
                color: Colors.grey[600],
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        Text(
          labelEN,
          style: GoogleFonts.outfit(fontSize: 10, color: Colors.grey[400]),
        ),
        const SizedBox(height: 4),
        Text(
          dateStr,
          style: GoogleFonts.outfit(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
      ],
    );
  }
}
