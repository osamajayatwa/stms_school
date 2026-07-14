import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:stms_school/School/data/data%20source/remote/rides_data.dart';
import 'package:stms_school/School/data/model/rounds.dart';
import 'package:stms_school/core/class/statusrequest.dart';
import 'package:stms_school/core/constant/color.dart';
import 'package:stms_school/core/services/services.dart';

class AdminRidesController extends GetxController {
  List<Roundsforschool> data = [];
  String? id;
  MyServices myServices = Get.find();
  late StatusRequest statusRequest;
  AdminRidesData adminRidesData = AdminRidesData(Get.find());
  String? lang;
  @override
  void onInit() {
    initialData();
    super.onInit();
  }

  void initialData() {
    lang = myServices.sharedPreferences.getString("lang");

    id = myServices.sharedPreferences.getString("id_school");
    getData(id!);
  }

  Future<void> getData(String idSchool) async {
    statusRequest = StatusRequest.loading;
    update();
    String? branchid = myServices.sharedPreferences.getString("branch_id");

    try {
      var response = await adminRidesData.getData(
          Get.arguments['status'], idSchool, branchid!, lang!);
      print("API Response: $response");

      if (response is Map<String, dynamic> && response.containsKey('items')) {
        if (response['items'] is List) {
          List<dynamic> jsonData = response['items'];
          data =
              jsonData.map((item) => Roundsforschool.fromJson(item)).toList();
          print("Data loaded successfully.");
          statusRequest = StatusRequest.success;
        } else {
          print("Invalid 'items' structure: ${response['items']}");
          Get.snackbar(
              'Error', 'Unexpected data structure received from the server.');
          statusRequest = StatusRequest.failure;
        }
      } else {
        print("Invalid API response: $response");
        if (response is String && response.contains("Service Unavailable")) {
          Get.snackbar('Service Unavailable',
              'The server is currently unavailable. Please try again later.');
        } else {
          Get.snackbar(
              'Error', 'An unexpected error occurred while fetching data.');
        }
        statusRequest = StatusRequest.failure;
      }
    } catch (e) {
      print("Error fetching data: $e");
      Get.snackbar(
          'Error', 'Failed to load data. Please check your connection.');
      statusRequest = StatusRequest.failure;
    }

    update();
  }

  showAlert(String title, String content) {
    Get.dialog(
      AlertDialog(
        shadowColor: AppColor.primaryColor,
        surfaceTintColor: AppColor.primaryColor,
        title: Text(
          title,
          textAlign: TextAlign.center,
          style: const TextStyle(color: AppColor.primaryColor, fontSize: 25),
        ),
        content: Text(
          content,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 16, color: AppColor.grey2),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text(
              "close".tr,
              style: TextStyle(color: AppColor.primaryColor),
            ),
          ),
        ],
      ),
    );
  }
}
