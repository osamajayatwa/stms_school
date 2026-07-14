// ignore_for_file: deprecated_member_use

import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:stms_school/Driver/controllers/rounds/list_student_of_the_round.dart';
import 'package:stms_school/Driver/data/model/stdfordriver.dart';
import 'package:stms_school/core/class/handilingdataview.dart';
import 'package:stms_school/core/constant/color.dart';
import 'package:stms_school/core/constant/routes.dart';

class ListStudentOfTheRounde extends StatelessWidget {
  const ListStudentOfTheRounde({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final heightSize = size.height;
    final widthSize = size.width;

    return GetBuilder<StudentController>(
      init: StudentController(),
      builder: (controller) {
        return WillPopScope(
          onWillPop: () async {
            if (!controller.rideEnded) {
              _showSnackBar(
                  context, "You cannot go back until the ride is ended.".tr);
              return false;
            }
            return true;
          },
          child: Scaffold(
            appBar: AppBar(
              title: Text(
                "Students of the Round".tr,
                style: TextStyle(
                  color: AppColor.backgroundcolor,
                  fontSize: widthSize * 0.05,
                ),
              ),
              backgroundColor: AppColor.primaryColor,
              centerTitle: true,
              elevation: 1,
              iconTheme: IconThemeData(color: AppColor.backgroundcolor),
            ),
            body: HandilingDataView(
  statusrequest: controller.statusRequest,
  widget: RefreshIndicator(
    onRefresh: () async {
      await controller.fetchStudentList();
    },
    child: Column(
      children: [
        if (controller.lastEndedChildIndex ==
                controller.students.length - 1 &&
            !controller.rideEnded)
          buildEndRideButton(
            context,
            controller,
            heightSize,
            widthSize,
            controller.roundId.toString(),
            Get.arguments?['roundName']?.toString() ?? '',
            Get.arguments?['roundType']?.toString() ?? '',
          ),
        SizedBox(height: heightSize * 0.02),
        Expanded(
          child: ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            itemCount: controller.students.length,
            itemBuilder: (context, index) {
              final child = controller.students[index];
              bool isEnabled = index == 0;
              return InkWell(
                onTap: () async {
                  if (!isEnabled) {
                    _showSnackBar(context,
                        "Please arrive to the previous student first.".tr);
                    return;
                  }
                  final result = await Get.toNamed(
                    AppRoute.tracking,
                    arguments: [
                      child.stdId.toString(),
                      index,
                      child.stdName,
                      child.roundName,
                      child.roundId,
                      Get.arguments?['roundType']?.toString() ?? '',
                    ],
                  );
                  if (result != null && result is int) {
                    controller.removeChild(result);
                  }
                },
                child: buildChildCard(
                  controller,
                  child,
                  heightSize,
                  widthSize,
                  isEnabled,
                ),
              );
            },
          ),
        ),
      ],
    ),
  ),
),
          ),
        );
      },
    );
  }

  void _showSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(fontSize: 14)),
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColor.primaryColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),
    );
  }

  Widget buildEndRideButton(
    BuildContext context,
    StudentController controller,
    double heightSize,
    double widthSize,
    String roundId,
    String roundName,
    String roundType,
  ) {
    return Padding(
      padding: EdgeInsets.all(widthSize * 0.04),
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.symmetric(
                horizontal: widthSize * 0.04, vertical: heightSize * 0.025),
            margin: EdgeInsets.only(bottom: heightSize * 0.025),
            decoration: BoxDecoration(
              color: AppColor.primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColor.primaryColor, width: 1.2),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.info_outline,
                    color: AppColor.primaryColor, size: widthSize * 0.08),
                SizedBox(width: widthSize * 0.03),
                Flexible(
                  child: Text(
                    "There are no students left in".tr + " $roundName.".tr,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColor.primaryColor,
                      fontSize: widthSize * 0.042,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          ElevatedButton(
          onPressed: () async{
  if (roundType == "1") {
    Get.toNamed(AppRoute.trackingtoschool,
        arguments: [roundId, roundType, roundName]);
  } else {
   await controller.postEndRide(isEvening: true);
    Get.offAllNamed(AppRoute.homepage, arguments: roundId , );
  }
},
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              padding: EdgeInsets.symmetric(
                horizontal: widthSize * 0.15,
                vertical: heightSize * 0.025,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(25),
              ),
              elevation: 8,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.school, color: Colors.white, size: widthSize * 0.05),
                SizedBox(width: widthSize * 0.03),
                Text(
                  roundType == "1" ?
                  "Back To School".tr:"End round".tr,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: widthSize * 0.045,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget buildChildrenListView(
      StudentController controller, double heightSize, double widthSize) {
    return Expanded(
      child: ListView.builder(
        physics: const BouncingScrollPhysics(),
        itemCount: controller.students.length,
        itemBuilder: (context, index) {
          final child = controller.students[index];
          bool isEnabled = index == 0;

          return InkWell(
            onTap: () async {
              if (!isEnabled) {
                _showSnackBar(
                    context, "Please arrive to the previous student first.".tr);
                return;
              }

              final result = await Get.toNamed(
                AppRoute.tracking,
                arguments: [
                  child.stdId.toString(),
                  index,
                  child.stdName,
                  child.roundName,
                  child.roundId,
                  Get.arguments?['roundType']?.toString() ?? '',
                ],
              );

              if (result != null && result is int) {
                controller.removeChild(result);
              }
            },
            child: buildChildCard(
                controller, child, heightSize, widthSize, isEnabled),
          );
        },
      ),
    );
  }

  Widget buildChildCard(StudentController controller, StdForDriver child,
      double heightSize, double widthSize, bool isEnabled) {
    return Padding(
      padding: EdgeInsets.symmetric(
          horizontal: widthSize * 0.03, vertical: heightSize * 0.01),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10.0, sigmaY: 10.0),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              color: isEnabled
                  ? AppColor.primaryColor.withOpacity(0.1)
                  : Colors.grey.shade200,
              border: Border.all(color: Colors.white.withOpacity(0.2)),
            ),
            padding: EdgeInsets.all(widthSize * 0.05),
            child: Row(
              children: [
                CircleAvatar(
                  radius: widthSize * 0.08,
                  backgroundColor: AppColor.primaryColor.withOpacity(0.2),
                  child: Icon(Icons.person,
                      color: isEnabled ? AppColor.primaryColor : Colors.grey,
                      size: widthSize * 0.07),
                ),
                SizedBox(width: widthSize * 0.04),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        child.stdName ?? "unknown",
                        style: TextStyle(
                          fontSize: widthSize * 0.045,
                          fontWeight: FontWeight.bold,
                          color: AppColor.primaryColor,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      SizedBox(height: heightSize * 0.005),
                      Row(
                        children: [
                          Icon(Icons.school,
                              size: widthSize * 0.04, color: Colors.grey),
                          SizedBox(width: widthSize * 0.02),
                          Text(
                            child.roundName ?? "unknown",
                            maxLines: 1,
                            style: TextStyle(
                              fontSize: widthSize * 0.03,
                              color: Colors.grey.shade700,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: heightSize * 0.005),
                      Row(
                        children: [
                          Icon(Icons.person,
                              size: widthSize * 0.04, color: Colors.grey),
                          SizedBox(width: widthSize * 0.02),
                          Text(
                            maxLines: 1,
                            "${"Age".tr}: ${child.age ?? 'N/A'}",
                            style: TextStyle(
                              fontSize: widthSize * 0.03,
                              color: Colors.grey.shade700,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                SizedBox(width: widthSize * 0.03),
                Container(
                  padding: EdgeInsets.symmetric(
                      horizontal: widthSize * 0.03,
                      vertical: heightSize * 0.01),
                  decoration: BoxDecoration(
                    color: isEnabled
                        ? Colors.green.shade100
                        : Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    "Ready".tr,
                    style: TextStyle(
                      color: isEnabled ? Colors.green : Colors.grey,
                      fontWeight: FontWeight.bold,
                      fontSize: widthSize * 0.03,
                    ),
                  ),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}
