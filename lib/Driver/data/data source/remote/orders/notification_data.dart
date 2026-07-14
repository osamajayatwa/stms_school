import 'package:stms_school/core/class/crud.dart';
import 'package:stms_school/linkapi.dart';

class NotificationData {
  Crud crud;
  NotificationData(this.crud);
  getData(String type, String id, String branch) async {
    var response = await crud.getData(
        AppLink.notification, {"type": type, "school": id, "branch": branch});
    return response.fold((l) => l, (r) => r);
  }
}
