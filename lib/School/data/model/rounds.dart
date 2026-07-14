class Roundsforschool {
  int? roundId;
  String? roundName;
  String? startDateFormatted;
  int? roundType;
  int? isActive;
  String? managername;
  String? drivername;
  String? managerphone;
  String? driverphone;
  String? platenumber;
  int? notabsentstudent;
  int? absentstudent;

  Roundsforschool({
    this.roundId,
    this.roundName,
    this.startDateFormatted,
    this.roundType,
    this.isActive,
    this.managername,
    this.managerphone,
    this.drivername,
    this.driverphone,
    this.notabsentstudent,
    this.absentstudent,
    this.platenumber,
  });

  factory Roundsforschool.fromJson(Map<String, dynamic> json) {
    return Roundsforschool(
      roundId: json['round_id'],
      roundName: json['round_name'],
      startDateFormatted: json['start_date_formatted'],
      roundType: json['round_type'],
      isActive: json['is_active'],
      managername: json['manager_name'],
      drivername: json['driver_name'],
      managerphone: json['manager_phone']?.toString(),
      driverphone: json['driver_phone']?.toString(),
      platenumber: json['plate_number'],
      notabsentstudent: json['not_absent_student'],
      absentstudent: json['absent_student'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'round_id': roundId,
      'round_name': roundName,
      'start_date_formatted': startDateFormatted,
      'round_type': roundType,
      'is_active': isActive,
      'manager_name': managername,
      'driver_name': drivername,
      'manager_phone': managerphone,
      'driver_phone': driverphone,
      'plate_number': platenumber,
      'not_absent_student': notabsentstudent,
      'absent_student': absentstudent,
    };
  }
}
