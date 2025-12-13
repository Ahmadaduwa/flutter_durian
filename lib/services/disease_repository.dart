import '../models/disease_model.dart';

class DiseaseRepository {
  static List<DiseaseModel> getDiseases(String languageCode) {
    if (languageCode == 'th') {
      return _diseasesTh;
    }
    return _diseasesEn;
  }

  static const List<DiseaseModel> _diseasesEn = [
    DiseaseModel(
      id: 'algal_leaf_spot',
      name: 'Algal Leaf Spot',
      symptoms:
          'Orange, rust-colored spots on leaves. Caused by Cephaleuros virescens.',
      treatment:
          'Prune affected leaves. Improve air circulation. Apply copper-based fungicides.',
      prevention: 'Ensure proper spacing between trees. Avoid waterlogging.',
    ),
    DiseaseModel(
      id: 'allocaridara',
      name: 'Allocaridara Attack',
      symptoms: 'Small bumps or galls on leaves. Leaves may curl or yellow.',
      treatment:
          'Use specific insecticides targeting psyllids. Encourage natural predators.',
      prevention: 'Monitor new shoots regularly. Use yellow sticky traps.',
    ),
    DiseaseModel(
      id: 'leaf_blight',
      name: 'Leaf Blight',
      symptoms:
          'Large brown necrotic patches starting from leaf tips or edges.',
      treatment:
          'Remove infected parts. Apply fungicides like mancozeb or carbendazim.',
      prevention: 'Avoid overhead irrigation. Apply Trichoderma to soil.',
    ),
    DiseaseModel(
      id: 'phomopsis',
      name: 'Phomopsis Leaf Spot',
      symptoms: 'Small dark spots with yellow halos, enlarging over time.',
      treatment:
          'Maintain plant vigor. Fungicide application during wet seasons.',
      prevention: 'Prune dead wood. Balanced fertilization.',
    ),
    DiseaseModel(
      id: 'healthy',
      name: 'Healthy Leaf',
      symptoms: 'Vibrant green color, no spots or deformities.',
      treatment:
          'Continue regular watering and fertilization. Monitor for pests.',
      prevention: 'Maintain good agricultural practices (GAP).',
    ),
  ];

  static const List<DiseaseModel> _diseasesTh = [
    DiseaseModel(
      id: 'algal_leaf_spot',
      name: 'โรคจุดสนิม (Algal Leaf Spot)',
      symptoms: 'จุดสีส้มคล้ายสนิมบนใบ เกิดจากสาหร่าย Cephaleuros virescens',
      treatment:
          'ตัดแต่งใบที่เป็นโรค ปรับปรุงการระบายอากาศ ใช้สารกลุ่มคอปเปอร์',
      prevention: 'เว้นระยะห่างระหว่างต้นให้เหมาะสม หลีกเลี่ยงน้ำท่วมขัง',
    ),
    DiseaseModel(
      id: 'allocaridara',
      name: 'เพลี้ยไก่แจ้ (Allocaridara)',
      symptoms: 'เป็นตุ่มเล็กๆ บนใบ ใบอาจหงิกงอหรือเหลือง',
      treatment: 'ใช้สารกำจัดแมลงศัตรูพืชสำหรับเพลี้ย หรือใช้ศัตรูธรรมชาติ',
      prevention: 'หมั่นสำรวจยอดอ่อน ใช้กาวดักแมลงสีเหลือง',
    ),
    DiseaseModel(
      id: 'leaf_blight',
      name: 'โรคใบไหม้ (Leaf Blight)',
      symptoms: 'แผลไหม้สีน้ำตาลขนาดใหญ่ เริ่มจากปลายใบหรือขอบใบ',
      treatment: 'ตัดส่วนที่เป็นโรคออก ใช้สารป้องกันกำจัดเชื้อรา เช่น แมนโคเซบ',
      prevention: 'หลีกเลี่ยงการให้น้ำฝอยลงใบ ใช้เชื้อราไตรโคเดอร์มาทางดิน',
    ),
    DiseaseModel(
      id: 'phomopsis',
      name: 'โรคใบจุดโฟม็อปซิส (Phomopsis)',
      symptoms: 'จุดสีเข้มเล็กๆ มีวงสีเหลืองล้อมรอบ ขยายวงกว้างขึ้นตามเวลา',
      treatment: 'บำรุงต้นให้แข็งแรง พ่นสารกำจัดเชื้อราในช่วงฤดูฝน',
      prevention: 'ตัดแต่งกิ่งแห้ง ใส่ปุ๋ยบำรุงตามสูตร',
    ),
    DiseaseModel(
      id: 'healthy',
      name: 'ใบปกติ (Healthy Leaf)',
      symptoms: 'ใบสีเขียวสดใส ไม่มีจุดหรืออาการผิดปกติ',
      treatment: 'ดูแลรดน้ำและใส่ปุ๋ยตามปกติ หมั่นสำรวจศัตรูพืช',
      prevention: 'จัดการสวนตามมาตรฐาน GAP',
    ),
  ];
}
