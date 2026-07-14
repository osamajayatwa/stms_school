

class GetRoundsForDriver {
  String? roundId;
  String? roundName;
  String? startDate;
  int? countstudent;

  int? roundType;
  int? driverId;
  int? isActive;
  int? busManagerId;

  GetRoundsForDriver(
      {this.roundId,
      this.roundName,
      this.startDate,
      this.roundType,
      this.driverId,
      this.isActive,
      this.countstudent,
      this.busManagerId});

  GetRoundsForDriver.fromJson(Map<String, dynamic> json) {
    roundId = json['round_id'].toString();
    roundName = json['round_name'] ;
    startDate = json['start_date'];
    countstudent = json['count_student'];
    roundType = json['round_type'];
    driverId = json['driver_id'];
    isActive = json['is_active'];
    busManagerId = json['bus_manager_id'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['round_id'] = roundId;
    data['count_student'] = countstudent;
    data['round_name'] = roundName;
    data['start_date'] = startDate;
    data['round_type'] = roundType;
    data['driver_id'] = driverId;
    data['is_active'] = isActive;
    data['bus_manager_id'] = busManagerId;
    return data;
  }
}
