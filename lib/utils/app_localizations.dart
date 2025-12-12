import 'package:flutter/foundation.dart';

class AppLocalizations {
  static final ValueNotifier<String> languageNotifier = ValueNotifier('en');

  static String get currentLanguage => languageNotifier.value;

  static void switchLanguage(String lang) {
    languageNotifier.value = lang;
  }

  static const Map<String, Map<String, String>> _localizedValues = {
    'en': {
      'app_name': 'Durian Leaf AI',
      'dashboard': 'Dashboard',
      'scan': 'Scan',
      'history': 'History',
      'learn': 'Learn',
      'settings': 'Settings',
      'total_scans': 'Total Scans',
      'healthy_pct': 'Healthy %',
      'issues_found': 'Issues Found',
      'welcome': 'Welcome Back,',
      'today': 'Today',
      'recent_activity': 'Recent Activity',
      'no_scans': 'No scans yet. Start working!',
      'clear_all': 'Clear All History',
      'language': 'Language',
      'version': 'Version',
      'developer': 'Developer',
      'confirm_delete': 'Confirm Delete',
      'confirm_delete_msg':
          'Are you sure you want to delete all history? This action cannot be undone.',
      'cancel': 'Cancel',
      'delete': 'Delete',
      'success_cleared': 'History cleared!',
      'feature_soon': 'Feature coming soon!',
      'show_result': 'Show Result',
      'new_scan': 'New Scan',
      'visualize_heatmap': 'Visualize Heatmap',
      'diagnosis_result': 'DIAGNOSIS RESULT',
      'confidence': 'Confidence',
      'analyzing': 'Analyzing Leaf...',
      'encyclopedia': 'Encyclopedia',
      'symptoms': 'Symptoms:',
      'treatment': 'Treatment:',
      'heatmap': 'Grad-CAM Simulation',
      // New Labels
      'Algal Leaf Spot': 'Algal Leaf Spot',
      'Allocaridara': 'Allocaridara',
      'Leaf Blight': 'Leaf Blight',
      'Phomopsis Leaf Spot': 'Phomopsis Leaf Spot',
      'Healthy Leaf': 'Healthy Leaf',
      // Legacy Labels (for old history)
      'ALGAL_LEAF_SPOT': 'Algal Leaf Spot',
      'ALLOCARIDARA_ATTACK': 'Allocaridara',
      'LEAF_BLIGHT': 'Leaf Blight',
      'PHOMOPSIS_LEAF_SPOT': 'Phomopsis Leaf Spot',
      'HEALTHY_LEAF': 'Healthy Leaf',
    },
    'th': {
      'app_name': 'ทุเรียน AI',
      'dashboard': 'หน้าหลัก',
      'scan': 'สแกน',
      'history': 'ประวัติ',
      'learn': 'ความรู้',
      'settings': 'ตั้งค่า',
      'total_scans': 'สแกนทั้งหมด',
      'healthy_pct': 'สุขภาพดี %',
      'issues_found': 'พบปัญหา',
      'welcome': 'ยินดีต้อนรับ,',
      'today': 'วันนี้',
      'recent_activity': 'กิจกรรมล่าสุด',
      'no_scans': 'ยังไม่มีการสแกน เริ่มใช้งานเลย!',
      'clear_all': 'ลบประวัติทั้งหมด',
      'language': 'ภาษา',
      'version': 'เวอร์ชัน',
      'developer': 'ผู้พัฒนา',
      'confirm_delete': 'ยืนยันการลบ',
      'confirm_delete_msg':
          'คุณแน่ใจหรือไม่ที่จะลบประวัติทั้งหมด? การกระทำนี้ไม่สามารถยกเลิกได้',
      'cancel': 'ยกเลิก',
      'delete': 'ลบ',
      'success_cleared': 'ลบประวัติเรียบร้อย!',
      'feature_soon': 'เร็วๆ นี้!',
      'show_result': 'ดูผลลัพธ์',
      'new_scan': 'สแกนใหม่',
      'visualize_heatmap': 'ดู Heatmap',
      'diagnosis_result': 'ผลการวินิจฉัย',
      'confidence': 'ความมั่นใจ',
      'analyzing': 'กำลังวิเคราะห์...',
      'encyclopedia': 'สารานุกรมโรค',
      'symptoms': 'อาการ:',
      'treatment': 'การรักษา:',
      'heatmap': 'การจำลอง Heatmap',
      // New Labels
      'Algal Leaf Spot': 'โรคจุดสนิม',
      'Allocaridara': 'เพลี้ยไก่แจ้',
      'Leaf Blight': 'โรคใบไหม้',
      'Phomopsis Leaf Spot': 'โรคใบจุดโฟม็อปซิส',
      'Healthy Leaf': 'ใบปกติ',
      // Legacy Labels
      'ALGAL_LEAF_SPOT': 'โรคจุดสนิม',
      'ALLOCARIDARA_ATTACK': 'เพลี้ยไก่แจ้',
      'LEAF_BLIGHT': 'โรคใบไหม้',
      'PHOMOPSIS_LEAF_SPOT': 'โรคใบจุดโฟม็อปซิส',
      'HEALTHY_LEAF': 'ใบปกติ',
    },
  };

  static String get(String key) {
    return _localizedValues[currentLanguage]?[key] ?? key;
  }
}
