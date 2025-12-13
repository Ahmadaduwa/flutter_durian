class ActivityModel {
  final int? id;
  final String activityType; // e.g., Fertilizing, Spraying
  final String inputName; // e.g., NPK 15-15-15
  final double quantity;
  final String unit; // e.g., kg, liters
  final int timestamp;
  final String? notes;

  ActivityModel({
    this.id,
    required this.activityType,
    required this.inputName,
    required this.quantity,
    required this.unit,
    required this.timestamp,
    this.notes,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'activity_type': activityType,
      'input_name': inputName,
      'quantity': quantity,
      'unit': unit,
      'timestamp': timestamp,
      'notes': notes,
    };
  }

  factory ActivityModel.fromMap(Map<String, dynamic> map) {
    return ActivityModel(
      id: map['id'],
      activityType: map['activity_type'],
      inputName: map['input_name'],
      quantity: map['quantity'],
      unit: map['unit'],
      timestamp: map['timestamp'],
      notes: map['notes'],
    );
  }
}
