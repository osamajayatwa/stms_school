class Rounds {
  String? jsonOutput;
  String? status;

  Rounds(find, {this.jsonOutput, this.status});

  Rounds.fromJson(Map<String, dynamic> json) {
    jsonOutput = json['json_output'];
    status = json['status'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['json_output'] = this.jsonOutput;
    data['status'] = this.status;
    return data;
  }
}
