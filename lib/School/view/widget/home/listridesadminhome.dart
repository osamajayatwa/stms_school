import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:stms_school/School/controllers/Home/home_controller.dart';
import 'package:stms_school/School/view/widget/rounds/ridecard.dart';
import 'package:stms_school/core/functions/ridesalert.dart';

class ListAdminRidesHome extends GetView<AdminHomeControllerImp> {
  const ListAdminRidesHome({super.key});

  @override
  Widget build(BuildContext context) {
    final bool isMorningClickable = isWithinTimeRange();
    final bool isEveningClickable = isWithinTimeRange2();

    return Column(
      children: [
        RideCard(
          titleKey: "Morning Rounds".tr,
          timeKey: "Time".tr,
          timeRange: "6.00-8.00",
          isClickable: isMorningClickable,
          onTap: () {
            if (isMorningClickable) {
              controller.goToRidesMorning();
            } else {
              showAlertDialog(context);
            }
          },
        ),
        SizedBox(height: MediaQuery.of(context).size.height * 0.01),
        RideCard(
          titleKey: "Evening Rounds".tr,
          timeKey: "Time".tr,
          timeRange: "1.00-3.00",
          isClickable: isEveningClickable,
          onTap: () {
            if (isEveningClickable) {
              controller.goToRidesEvining();
            } else {
              showAlertDialog2(context);
            }
          },
        ),
      ],
    );
  }
}
