class DurianAdvisory {
  final String status; // 'RISK' or 'NORMAL'
  final String message;

  DurianAdvisory({required this.status, required this.message});

  static DurianAdvisory analyze(double temp, double humidity) {
    if (temp < 20) {
      return DurianAdvisory(
        status: 'RISK',
        message:
            "Cold Warning: Risk to fruit setting. Spray water lightly in the morning.",
      );
    } else if (temp > 35) {
      return DurianAdvisory(
        status: 'RISK',
        message:
            "Heat Warning: Risk of fruit cracking. Maintain soil moisture.",
      );
    } else if (humidity < 50) {
      return DurianAdvisory(
        status: 'RISK',
        message: "Dry Air Warning: Pollination efficiency may drop.",
      );
    } else {
      return DurianAdvisory(
        status: 'NORMAL',
        message: "Conditions are optimal for Durian growth.",
      );
    }
  }
}
