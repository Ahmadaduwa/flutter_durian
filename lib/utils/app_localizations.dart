import 'package:flutter/foundation.dart';

class AppLocalizations {
  static final ValueNotifier<String> languageNotifier = ValueNotifier('en');

  static String get currentLanguage => languageNotifier.value;

  static void switchLanguage(String lang) {
    languageNotifier.value = lang;
  }

  static final Map<String, Map<String, String>> _localizedValues = {
    'en': {
      'app_name': 'Durian Leaf AI',
      'dashboard': 'Dashboard',
      'scan': 'Scan Disease',
      'history': 'History',
      'encyclopedia': 'Encyclopedia',
      'settings': 'Settings',
      'welcome': 'Welcome to Durian Leaf AI',
      'recent_activity': 'Recent Activity',
      'total_scans': 'Total Scans',
      'healthy_pct': 'Healthy %',
      'issues_found': 'Issues Found',
      'start_new_season': 'Start New Season',
      'days_since_flowering': 'days',
      'current_stage_label': 'CURRENT STAGE',
      'weather_advisory': 'Weather Advisory', // Updated Key
      'smart_advisory': 'Smart Advisory', // Added
      'weather_error': 'Weather unavailable', // Added
      'retry': 'Retry', // Added
      'local': 'Local', // Added
      'no_scans': 'No recent scans found.',
      'diagnosis_result': 'DIAGNOSIS RESULT',
      'confidence': 'Confidence',
      'HEALTHY_LEAF': 'Healthy Leaf',
      'prevention': 'Prevention:',
      'read_more': 'Read More',
      'lifecycle_calendar': 'Lifecycle Calendar',
      // Lifecycle Service Keys (Match LifecycleService.dart)
      'stage_growing': 'Growing Stage',
      'stage_egg': 'Egg Size Stage',
      'stage_milk': 'Milk Can Size Stage',
      'stage_harvest': 'Harvest Window',
      'advice_water_2_days': 'Water every 2 days for 15-20 minutes.',
      'advice_increase_water':
          'Increase water to 30-40 minutes for fruit expansion.',
      'advice_check_harvest':
          'Check for maturity (sounds loose, dry spines) before harvesting.',
      'advice_monitor': 'Monitor for pests and diseases regularly.',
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
      'prevention': 'การป้องกัน:',
      'read_more': 'อ่านเพิ่มเติม',
      'heatmap': 'การจำลอง Heatmap',
      // New Labels
      'Algal Leaf Spot': 'โรคจุดสนิม',
      'Allocaridara': 'เพลี้ยไก่แจ้',
      'Leaf Blight': 'โรคใบไหม้',
      'Phomopsis Leaf Spot': 'โรคใบจุดโฟม็อปซิส',
      'Healthy Leaf': 'ใบปกติ',
      // Lifecycle Calendar
      'lifecycle_calendar': 'ปฏิทินวัฏจักรทุเรียน',
      'days_since_flowering': 'วันหลังจากดอกบาน',
      'current_stage_label': 'ระยะปัจจุบัน',
      'advice_label': 'คำแนะนำประจำวัน',
      'start_new_season': 'เริ่มฤดูกาลใหม่',
      'new_season': 'ฤดูกาลใหม่',
      'season_name': 'ชื่อฤดูกาล (เช่น ผลผลิตปี 2567)',
      'flowering_date': 'วันที่ดอกบาน',
      'save_season': 'บันทึกข้อมูล',
      'select_date': 'เลือกวันที่',
      'stage_egg': 'ระยะขนาดไข่ไก่',
      'stage_milk': 'ระยะขนาดกระป๋องนม',
      'stage_harvest': 'ระยะเก็บเกี่ยว',
      'stage_growing': 'ระยะกำลังเจริญเติบโต',
      'advice_water_2_days': 'ให้น้ำทุก 2 วัน นาน 15-20 นาที',
      'advice_increase_water': 'เพิ่มการให้น้ำเป็น 30-40 นาที เพื่อขยายขนาดผล',
      'advice_check_harvest':
          'ตรวจสอบความแก่ (ฟังเสียงหลวม, หนามแห้ง) ก่อนเก็บเกี่ยว',
      'advice_monitor': 'หมั่นตรวจสอบศัตรูพืชและโรคอย่างสม่ำเสมอ',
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
