import 'package:get/get.dart';
import 'package:stms_school/Driver/data/data%20source/remote/orders/notification_data.dart';
import 'package:stms_school/Driver/data/model/notifi_model.dart';
import 'package:stms_school/core/class/statusrequest.dart';
import 'package:stms_school/core/functions/handilingdata.dart';
import 'package:stms_school/core/services/services.dart';

class NotificationController extends GetxController {
  final NotificationData notificationData = NotificationData(Get.find());

  List<NotificationModel> data = [];
  late StatusRequest statusRequest;

  String? lang;
  String? lang2;
  String? parentname;

  final MyServices myServices = Get.find();

  Future<void> getData() async {
    statusRequest = StatusRequest.loading;
    update();

    var response = await notificationData.getData(
        "3",
        myServices.sharedPreferences.getString("id_school").toString(),
        myServices.sharedPreferences.getString("branch_id").toString());

    statusRequest = handilingData(response);

    if (statusRequest == StatusRequest.success && response['items'] != null) {
      List<dynamic> jsonData = response['items'];
      data.assignAll(
        jsonData.map((item) => NotificationModel.fromJson(item)).toList(),
      );
    } else {
      statusRequest = StatusRequest.failure;
    }

    update();
  }

  @override
  void onInit() {
    parentname = myServices.sharedPreferences.getString("name_en");
    lang = myServices.sharedPreferences.getString("lang");
    lang2 = myServices.sharedPreferences.getString("lang2");
    getData();
    super.onInit();
  }
}
