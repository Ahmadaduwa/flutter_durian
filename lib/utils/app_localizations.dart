import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppLocalizations {
  static final ValueNotifier<String> languageNotifier = ValueNotifier('en');
  static const String _kLanguageKey = 'selected_language';

  static String get currentLanguage => languageNotifier.value;

  static Future<void> loadLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    final savedLang = prefs.getString(_kLanguageKey);
    if (savedLang != null) {
      languageNotifier.value = savedLang;
    }
  }

  static Future<void> switchLanguage(String lang) async {
    languageNotifier.value = lang;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kLanguageKey, lang);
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
      // GAP Logbook Keys
      'gap_logbook': 'GAP Logbook',
      'export_csv': 'Export CSV',
      'log_activity': 'Log Activity',
      'save_log': 'Save Log',
      'date': 'Date',
      'activity_type': 'Activity Type',
      'input_name': 'Input Name',
      'quantity': 'Quantity',
      'unit': 'Unit',
      'notes': 'Notes',
      'optional_details': 'Optional details...',
      'select_standard_formula': 'Select Standard Formula',
      'or_type_custom': 'Or type custom name...',
      'export_success': 'Export Successful',
      'file_saved_at': 'File saved at:',
      'export_failed': 'Export failed:',
      'tap_to_add': 'No logs yet. Tap + to add.',
      'act_fertilizing': 'Fertilizing',
      'act_spraying': 'Spraying Chemicals',
      'act_watering': 'Watering',
      'act_disease_check': 'Disease Checking',
      'act_harvesting': 'Harvesting',
      'act_pruning': 'Pruning',
      'heatmap': 'Heatmap',
      'heatmap_unavailable': 'Heatmap data unavailable',
      'heatmap_title': 'Heatmap Overlay',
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
      // GAP Logbook Keys
      'gap_logbook': 'บันทึก GAP',
      'export_csv': 'ส่งออก CSV',
      'log_activity': 'บันทึกกิจกรรม',
      'save_log': 'บันทึก',
      'date': 'วันที่',
      'activity_type': 'ประเภทกิจกรรม',
      'input_name': 'ชื่อปัจจัยการผลิต',
      'quantity': 'ปริมาณ',
      'unit': 'หน่วย',
      'notes': 'หมายเหตุ',
      'optional_details': 'รายละเอียดเพิ่มเติม...',
      'select_standard_formula': 'เลือกสูตรมาตรฐาน',
      'or_type_custom': 'หรือพิมพ์ชื่อเอง...',
      'export_success': 'ส่งออกสำเร็จ',
      'file_saved_at': 'บันทึกไฟล์ที่:',
      'export_failed': 'ส่งออกล้มเหลว:',
      'tap_to_add': 'ยังไม่มีบันทึก แตะ + เพื่อเพิ่ม',
      'act_fertilizing': 'การใส่ปุ๋ย',
      'act_spraying': 'การพ่นสารเคมี',
      'act_watering': 'การให้น้ำ',
      'act_disease_check': 'การตรวจโรค',
      'act_harvesting': 'การเก็บเกี่ยว',
      'act_pruning': 'การตัดแต่งกิ่ง',
      'heatmap': 'Heatmap',
      'heatmap_unavailable': 'ไม่พบข้อมูล Heatmap',
      'heatmap_title': 'แสดง Heatmap',
    },
  };

  static String get(String key) {
    return _localizedValues[currentLanguage]?[key] ?? key;
  }
}
