import 'package:get/get.dart';
import 'package:stms_school/Driver/data/data%20source/remote/orders/notification_data.dart';

import 'package:stms_school/core/class/statusrequest.dart';
import 'package:stms_school/core/functions/handilingdata.dart';
import 'package:stms_school/core/services/services.dart';

class AdminNotificationController extends GetxController {
  NotificationData notificationData = NotificationData(Get.find());

  List data = [];
  String? lang;
  String? lang2;
  String? parentname;

  late StatusRequest statusrequest = Get.put(StatusRequest.loading);

  MyServices myServices = Get.find();

 getData() async {
  statusrequest = StatusRequest.loading;
  update();

  var response = await notificationData.getData(
    myServices.sharedPreferences.getString("id")!,
    myServices.sharedPreferences.getString("id")!,
    myServices.sharedPreferences.getString("id")!,
  );

  print("=============================== Controller $response ");
  statusrequest = handilingData(response);

  if (StatusRequest.success == statusrequest) {
    if (response['status'] == "success") {
      data.clear();  
      data.addAll(response['data']);
    } else {
      statusrequest = StatusRequest.failure;
    }
  }
  update();
}

  @override
  void onInit() {
    parentname = myServices.sharedPreferences.getString("name_en");

    lang = myServices.sharedPreferences.getString("lang");
    lang2 = myServices.sharedPreferences.getString("lang2");

    // getData();
    super.onInit();
  }
}
