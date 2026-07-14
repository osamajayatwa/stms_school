import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:stms_school/Driver/controllers/Home/home_controller.dart';
import 'package:stms_school/Driver/view/widget/home/ridescarddriver.dart';
import 'package:stms_school/core/constant/routes.dart';
import 'package:stms_school/core/functions/ridesalert.dart';

class ListDriverRidesHome extends GetView<HomeControllerImp> {
  const ListDriverRidesHome({super.key});

  @override
  Widget build(BuildContext context) {
    final bool isMorningClickable = isWithinTimeRange();
    final bool isEveningClickable = isWithinTimeRange2();

    return Column(
      children: [
        RideCardDriver(
          titleKey: "Morning Rounds".tr,
          timeKey: "Time".tr,
          timeRange: "6.00-8.00",
          isClickable: isMorningClickable,
          onTap: () {
            if (isMorningClickable) {
              Get.toNamed(
                AppRoute.driverrides,
                arguments: ["Morning Rounds".tr, 1],
              );
            } else {
              showAlertDialog(context);
            }
          },
        ),
        SizedBox(height: MediaQuery.of(context).size.height * 0.01),
        RideCardDriver(
          titleKey: "Evening Rounds".tr,
          timeKey: "Time".tr,
          timeRange: "1.00-2.00",
          isClickable: isEveningClickable,
          onTap: () {
            if (isEveningClickable) {
              Get.toNamed(
                AppRoute.driverrides,
                arguments: ["Evening Rounds".tr, 2],
              );
            } else {
              showAlertDialog2(context);
            }
          },
        ),
      ],
    );
  }
}
