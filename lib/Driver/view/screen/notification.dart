// ignore_for_file: unused_import

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:stms_school/Driver/controllers/notification_controller.dart';
import 'package:stms_school/Driver/data/model/notifi_model.dart';
import 'package:stms_school/Driver/view/widget/customappbar.dart';
import 'package:stms_school/core/class/handilingdataview.dart';
import 'package:stms_school/core/constant/color.dart';


class NotificationView extends StatelessWidget {
  const NotificationView({super.key});

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.of(context).size.height;
   MediaQuery.of(context).padding.top;

    Get.put(NotificationController());

    return GetBuilder<NotificationController>(
      builder: (controller) => Scaffold(
        backgroundColor: AppColor.backgroundcolor,
        body: Column(
          children: [
            // ✅ الهيدر الجديد (Back)
            STMSDriverHomeHeaderBar(
              title: "Notifications".tr,
              height: height*0.21, // ✅ مهم عشان ما ينقص
              showDrawer: false, 
              showButton: false,// ✅ هنا Back
              titleIcon: Iconsax.notification,
              onBack: () => Get.back(),
            ),

            // ✅ المحتوى
            Expanded(
              child: RefreshIndicator(
                onRefresh: () async {
                  await controller.getData();
                },
                child: controller.data.isNotEmpty
                    ? ListView.builder(
                        padding: const EdgeInsets.all(20),
                        itemCount: controller.data.length,
                        itemBuilder: (context, index) {
                          final item = controller.data[index];
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 15),
                            child: _buildNotificationCard(item),
                          );
                        },
                      )
                    : HandilingDataView(
                        statusrequest: controller.statusRequest,
                        widget: _buildEmptyState(height),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(double height) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Iconsax.notification_bing,
            size: 80,
            color: AppColor.primaryColor.withOpacity(0.3),
          ),
          const SizedBox(height: 20),
          Text(
            "All Caught Up!".tr,
            style: TextStyle(
              fontSize: 24,
              color: AppColor.primaryColor,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            "You don't have any notifications right now".tr,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16, color: AppColor.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationCard(NotificationModel item) {
    return Container(
      decoration: BoxDecoration(
        color: AppColor.backgroundcolor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColor.grey.withOpacity(0.2),
            spreadRadius: 1,
            blurRadius: 4,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(vertical: 5, horizontal: 20),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppColor.primaryColor.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(Iconsax.notification, color: AppColor.primaryColor),
        ),
        title: Text(
          item.title ?? '',
          style: TextStyle(
            fontFamily: 'Cairo',
            fontWeight: FontWeight.w600,
            color: AppColor.black,
            fontSize: 16,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 5),
            Text(
              item.body ?? '',
              style: TextStyle(
                fontFamily: 'Cairo',
                color: AppColor.grey,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              item.sendDate ?? '',
              style: TextStyle(
                fontFamily: 'Cairo',
                color: AppColor.grey.withOpacity(0.7),
                fontSize: 12,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
