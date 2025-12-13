class SeasonModel {
  final int? id;
  final String name;
  final int floweringDate;
  final bool isActive;

  SeasonModel({
    this.id,
    required this.name,
    required this.floweringDate,
    this.isActive = true,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'flowering_date': floweringDate,
      'is_active': isActive ? 1 : 0,
    };
  }

  factory SeasonModel.fromMap(Map<String, dynamic> map) {
    return SeasonModel(
      id: map['id'],
      name: map['name'],
      floweringDate: map['flowering_date'],
      isActive: map['is_active'] == 1,
    );
  }

  SeasonModel copyWith({
    int? id,
    String? name,
    int? floweringDate,
    bool? isActive,
  }) {
    return SeasonModel(
      id: id ?? this.id,
      name: name ?? this.name,
      floweringDate: floweringDate ?? this.floweringDate,
      isActive: isActive ?? this.isActive,
    );
  }
}
