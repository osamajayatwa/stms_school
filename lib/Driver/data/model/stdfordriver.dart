

class StdForDriver {
  String? stdId;
  String? stdName;
  String? roundName;
  int? age;
  int? driverId;
  int? roundId;
  int? schoolId;
  int? managerId;

  StdForDriver(
      {this.stdId,
      this.stdName,
      this.roundName,
      this.age,
      this.driverId,
      this.roundId,
      this.schoolId,
      this.managerId});

  StdForDriver.fromJson(Map<String, dynamic> json) {
    stdId = json['std_id'].toString();
    stdName = json['std_name'] ;
    roundName = json['round_name'] ;
    age = json['age'];
    driverId = json['driver_id'];
    roundId = json['round_id'];
    schoolId = json['school_id'];
    managerId = json['manager_id'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['std_id'] = this.stdId;
    data['std_name'] = this.stdName;
    data['round_name'] = this.roundName;
    data['age'] = this.age;
    data['driver_id'] = this.driverId;
    data['round_id'] = this.roundId;
    data['school_id'] = this.schoolId;
    data['manager_id'] = this.managerId;
    return data;
  }
}
