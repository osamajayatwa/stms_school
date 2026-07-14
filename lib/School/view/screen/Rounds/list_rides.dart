// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:stms_school/School/controllers/Rounds/rides_controller.dart';
import 'package:stms_school/School/data/model/rounds.dart';
import 'package:stms_school/core/class/handilingdataview.dart';
import 'package:stms_school/core/constant/color.dart';
import 'package:stms_school/core/constant/routes.dart';

class ListRides extends StatelessWidget {
  final AdminRidesController controller = Get.put(AdminRidesController());

  ListRides({super.key});

  @override
  Widget build(BuildContext context) {
    final heightSize = MediaQuery.of(context).size.height;
    final widthSize = MediaQuery.of(context).size.width;

    return Scaffold(
      appBar: AppBar(
        iconTheme: IconThemeData(color: AppColor.backgroundcolor),
        title: Text(
          Get.arguments['roundsName'] ?? "Rounds".tr,
          style: TextStyle(
            color: AppColor.backgroundcolor,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: AppColor.primaryColor,
        centerTitle: true,
      ),
     body: GetBuilder<AdminRidesController>(
  builder: (controller) => HandilingDataView(
    statusrequest: controller.statusRequest,
    widget: RefreshIndicator(
      onRefresh: () async {
        await controller.getData(controller.id!); 
      },
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        itemCount: controller.data.length,
        itemBuilder: (context, index) {
          Roundsforschool item = controller.data[index];
          final isActive = item.isActive == 1;

          return GestureDetector(
            onTap: () {
              if (isActive) {
                Get.toNamed(
                  AppRoute.trackingdetails,
                  arguments: {
                    'roundId': item.roundId.toString(),
                    'isActive': isActive,
                    'roundname': item.roundName,
                    'drivername': item.drivername.toString(),
                    'driverphone': item.driverphone.toString(),
                    'managername': item.managername.toString(),
                    'managerphone': item.managerphone.toString(),
                    'busnumber': item.platenumber.toString(),
                  },
                );
              } else {
                controller.showAlert("Alert".tr, "Round Is Not Active".tr);
              }
            },
            child: _buildRideCard(
              numberOfAbsent: item.absentstudent.toString(),
              numberOfNotAbsent: item.notabsentstudent.toString(),
              title: item.roundName ?? "Unknown Name",
              date: item.startDateFormatted ?? "No Date",
              isActive: isActive,
              widthSize: widthSize,
              heightSize: heightSize,
            ),
          );
        },
      ),
    ),
  ),
),
    );
  }

  Widget _buildRideCard({
    required String title,
    required String date,
    required String numberOfAbsent,
    required String numberOfNotAbsent,
    required bool isActive,
    required double widthSize,
    required double heightSize,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: isActive
            ? Colors.green.withOpacity(0.15)
            : Colors.grey.withOpacity(0.2),
      ),
      child: Row(
        children: [
          Container(
            width: widthSize * 0.2,
            height: heightSize * 0.25,
            decoration: BoxDecoration(
              color: isActive
                  ? Colors.green.withOpacity(0.3)
                  : Colors.grey.withOpacity(0.2),
              borderRadius: BorderRadius.only(
                topRight: Get.locale?.languageCode == 'ar'
                    ? Radius.circular(16)
                    : Radius.zero,
                bottomRight: Get.locale?.languageCode == 'ar'
                    ? Radius.circular(16)
                    : Radius.zero,
                topLeft: Get.locale?.languageCode == 'en'
                    ? Radius.circular(16)
                    : Radius.zero,
                bottomLeft: Get.locale?.languageCode == 'en'
                    ? Radius.circular(16)
                    : Radius.zero,
              ),
            ),
            child: Icon(
              isActive ? Icons.check_circle : Icons.block,
              color: isActive ? Colors.green : Colors.grey,
              size: 36,
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: isActive ? Colors.green : Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "${'number of present\nstudents'.tr} : $numberOfNotAbsent",
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.black54,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(
                    height: 10,
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "${'number of absent\nstudents'.tr} : $numberOfAbsent",
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.black54,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(
                    height: 10,
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "${'Start Date'.tr} :",
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.black54,
                        ),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Icon(Icons.calendar_today,
                              size: 16,
                              color: isActive ? Colors.green : Colors.black54),
                          const SizedBox(width: 6),
                          Text(
                            date,
                            style: TextStyle(
                              fontSize: 14,
                              color: isActive ? Colors.green : Colors.black54,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          Container(
            margin: const EdgeInsets.only(right: 12, left: 12),
            child: Icon(
              isActive
                  ? Icons.arrow_forward_ios
                  : Icons.no_encryption_gmailerrorred_outlined,
              color: isActive ? Colors.green : Colors.grey,
              size: 20,
            ),
          ),
        ],
      ),
    );
  }
}
