class DiseaseModel {
  final String id;
  final String name;
  final String symptoms;
  final String treatment;
  final String prevention;
  final String imageAsset;

  const DiseaseModel({
    required this.id,
    required this.name,
    required this.symptoms,
    required this.treatment,
    required this.prevention,
    this.imageAsset = 'assets/images/placeholder_leaf.png',
  });
}
