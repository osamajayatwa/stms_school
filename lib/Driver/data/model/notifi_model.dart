import 'dart:convert';

class NotificationModel {
  int? id;
  String? title;
  String? body;
  int? branchId;
  int? schoolId;
  int? typeOfUsers;
  String? sendDate;

  NotificationModel({
    this.id,
    this.title,
    this.body,
    this.branchId,
    this.schoolId,
    this.typeOfUsers,
    this.sendDate,
  });

  NotificationModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    title = _tryDecode(json['title']);
    body = _tryDecode(json['body']);
    branchId = json['branch_id'];
    schoolId = json['school_id'];
    typeOfUsers = json['type_of_users'];
    sendDate = json['send_date'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['title'] = title;
    data['body'] = body;
    data['branch_id'] = branchId;
    data['school_id'] = schoolId;
    data['type_of_users'] = typeOfUsers;
    data['send_date'] = sendDate;
    return data;
  }

  /// Helper function to decode Arabic or English text safely
  String? _tryDecode(dynamic value) {
    if (value == null) return null;

    try {
      if (value is String) {
        // Decode any malformed UTF-8 characters
        return utf8.decode(value.runes.toList(), allowMalformed: true);
      }
      return value.toString();
    } catch (e) {
      return value.toString();
    }
  }
}
