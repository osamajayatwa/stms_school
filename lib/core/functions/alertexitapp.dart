import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:stms_school/core/constant/color.dart';

Future<bool> alertExitApp() {
  Get.defaultDialog(
      title: "Alert".tr,
      titleStyle: const TextStyle(
          color: AppColor.primaryColor, fontWeight: FontWeight.bold),
      middleText: "Do You Want To Exit The App ?".tr,
      actions: [
        ElevatedButton(
            style: ButtonStyle(
              side: WidgetStateProperty.all(
                  BorderSide(color: AppColor.primaryColor, width: 2)),
            ),
            onPressed: () {
              Get.back();
            },
            child: Text(
              "No".tr,
              style: TextStyle(color: AppColor.primaryColor),
            )),
        ElevatedButton(
            style: ButtonStyle(
                backgroundColor:
                    WidgetStateProperty.all(AppColor.primaryColor)),
            onPressed: () {
              exit(0);
            },
            child: Text(
              "Yes".tr,
              style: TextStyle(color: AppColor.backgroundcolor),
            )),
      ]);
  return Future.value(true);
}
