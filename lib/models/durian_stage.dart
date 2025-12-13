enum DurianStage {
  leafPrep(
    id: 'LEAF_PREP',
    nameTH: 'ระยะเตรียมใบ',
    dayOffset: -90,
    description: 'ช่วงสะสมอาหารและจัดการใบชุดสุดท้าย',
  ),
  eyeStage(
    id: 'EYE_STAGE',
    nameTH: 'ระยะไข่ปลา',
    dayOffset: -60,
    description: 'เริ่มเห็นตาดอก (ไข่ปลา) ต้องการน้ำสม่ำเสมอ',
  ),
  bloom(
    id: 'BLOOM',
    nameTH: 'ระยะดอกบาน',
    dayOffset: 0,
    description: 'ดอกบานเต็มที่ งดน้ำเพื่อให้ติดผล',
  ),
  fruitSet(
    id: 'FRUIT_SET',
    nameTH: 'ระยะหางแย้ไหม้',
    dayOffset: 7,
    description: 'เริ่มติดผลเล็ก (หางแย้ไหม้)',
  ),
  youngFruit(
    id: 'YOUNG_FRUIT',
    nameTH: 'ระยะผลไข่ไก่',
    dayOffset: 40,
    description: 'ผลขนาดเท่าไข่ไก่ ต้องการปุ๋ยขยายผล',
  ),
  maturity(
    id: 'MATURITY',
    nameTH: 'ระยะแก่จัด',
    dayOffset: 120,
    description: 'พร้อมเก็บเกี่ยว (120 วันหลังดอกบาน)',
  );

  final String id;
  final String nameTH;
  final int dayOffset;
  final String description;

  const DurianStage({
    required this.id,
    required this.nameTH,
    required this.dayOffset,
    required this.description,
  });
}
