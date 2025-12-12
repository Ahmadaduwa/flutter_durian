import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../utils/app_localizations.dart';

class EncyclopediaScreen extends StatelessWidget {
  const EncyclopediaScreen({super.key});

  static const List<Map<String, String>> _diseasesEn = [
    {
      'name': 'Algal Leaf Spot',
      'symptoms':
          'Orange, rust-colored spots on leaves. Caused by Cephaleuros virescens.',
      'treatment':
          'Prune affected leaves. Improve air circulation. Apply copper-based fungicides.',
    },
    {
      'name': 'Allocaridara Attack',
      'symptoms': 'Small bumps or galls on leaves. Leaves may curl or yellow.',
      'treatment':
          'Use specific insecticides targeting psyllids. Encourage natural predators.',
    },
    {
      'name': 'Leaf Blight',
      'symptoms':
          'Large brown necrotic patches starting from leaf tips or edges.',
      'treatment':
          'Remove infected parts. Apply fungicides like mancozeb or carbendazim.',
    },
    {
      'name': 'Phomopsis Leaf Spot',
      'symptoms': 'Small dark spots with yellow halos, enlarging over time.',
      'treatment':
          'Maintain plant vigor. Fungicide application during wet seasons.',
    },
    {
      'name': 'Healthy Leaf',
      'symptoms': 'Vibrant green color, no spots or deformities.',
      'treatment':
          'Continue regular watering and fertilization. Monitor for pests.',
    },
  ];

  static const List<Map<String, String>> _diseasesTh = [
    {
      'name': 'โรคจุดสนิม',
      'symptoms':
          '(Algal Leaf Spot) จุดสีส้มคล้ายสนิมบนใบ เกิดจากสาหร่าย Cephaleuros virescens',
      'treatment':
          'ตัดแต่งใบที่เป็นโรค ปรับปรุงการระบายอากาศ ใช้สารกลุ่มคอปเปอร์',
    },
    {
      'name': 'เพลี้ยไก่แจ้',
      'symptoms': '(Allocaridara) เป็นตุ่มเล็กๆ บนใบ ใบอาจหงิกงอหรือเหลือง',
      'treatment': 'ใช้สารกำจัดแมลงศัตรูพืชสำหรับเพลี้ย หรือใช้ศัตรูธรรมชาติ',
    },
    {
      'name': 'โรคใบไหม้',
      'symptoms':
          '(Leaf Blight) แผลไหม้สีน้ำตาลขนาดใหญ่ เริ่มจากปลายใบหรือขอบใบ',
      'treatment':
          'ตัดส่วนที่เป็นโรคออก ใช้สารป้องกันกำจัดเชื้อรา เช่น แมนโคเซบ',
    },
    {
      'name': 'โรคใบจุดโฟม็อปซิส',
      'symptoms':
          '(Phomopsis Leaf Spot) จุดสีเข้มเล็กๆ มีวงสีเหลืองล้อมรอบ ขยายวงกว้างขึ้นตามเวลา',
      'treatment': 'บำรุงต้นให้แข็งแรง พ่นสารกำจัดเชื้อราในช่วงฤดูฝน',
    },
    {
      'name': 'ใบปกติ',
      'symptoms': '(Healthy Leaf) ใบสีเขียวสดใส ไม่มีจุดหรืออาการผิดปกติ',
      'treatment': 'ดูแลรดน้ำและใส่ปุ๋ยตามปกติ หมั่นสำรวจศัตรูพืช',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: AppLocalizations.languageNotifier,
      builder: (context, lang, child) {
        final diseases = lang == 'th' ? _diseasesTh : _diseasesEn;

        return Scaffold(
          backgroundColor: const Color(0xFFF5F5F5),
          appBar: AppBar(
            title: Text(
              AppLocalizations.get('encyclopedia'),
              style: GoogleFonts.outfit(
                color: Colors.black,
                fontWeight: FontWeight.bold,
              ),
            ),
            backgroundColor: Colors.white,
            elevation: 0,
            automaticallyImplyLeading: false,
          ),
          body: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: diseases.length,
            itemBuilder: (context, index) {
              final disease = diseases[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 2,
                child: ExpansionTile(
                  title: Text(
                    disease['name']!,
                    style: GoogleFonts.outfit(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.green.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.menu_book, color: Colors.green),
                  ),
                  childrenPadding: const EdgeInsets.all(16),
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppLocalizations.get('symptoms'),
                          style: GoogleFonts.outfit(
                            fontWeight: FontWeight.bold,
                            color: Colors.orange,
                          ),
                        ),
                        Text(
                          disease['symptoms']!,
                          style: GoogleFonts.outfit(color: Colors.grey[700]),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          AppLocalizations.get('treatment'),
                          style: GoogleFonts.outfit(
                            fontWeight: FontWeight.bold,
                            color: Colors.blue,
                          ),
                        ),
                        Text(
                          disease['treatment']!,
                          style: GoogleFonts.outfit(color: Colors.grey[700]),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }
}
