import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:stms_school/Driver/controllers/rounds/round_controller.dart';
import 'package:stms_school/Driver/view/widget/listridescard.dart';
import 'package:stms_school/core/class/handilingdataview.dart';
import 'package:stms_school/core/constant/color.dart';
import 'package:stms_school/core/constant/imageassests.dart';
import 'package:stms_school/core/constant/routes.dart';
import 'package:stms_school/core/services/services.dart';

class ListDriverRides extends StatelessWidget {
  ListDriverRides({super.key});

  final MyServices myServices = Get.find();
  final RidesController controller = Get.put(RidesController());
  final _responsivePadding = const EdgeInsets.symmetric(horizontal: 16.0);

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      appBar: _buildAppBar(),
      body: GetBuilder<RidesController>(
        builder: (controller) => HandilingDataView(
          statusrequest: controller.statusRequest,
          widget: Center(
            child: Column(
              children: [
                if (controller.checkIfAllRidesEnded())
                  _buildEndRoundButton(size),
               controller.data.isEmpty
  ? Expanded(
      child: RefreshIndicator(
        onRefresh: () async {
          await controller.fetchRides();
        },
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            SizedBox(
              height: 200,
              child: Center(
                child: Text("No rides available".tr),
              ),
            ),
          ],
        ),
      ),
    )
  : _buildRidesList(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  AppBar _buildAppBar() {
    return AppBar(
      iconTheme: const IconThemeData(color: AppColor.backgroundcolor),
      title: Text(
        Get.arguments[0] ?? "Round",
        style: const TextStyle(color: AppColor.backgroundcolor),
      ),
      backgroundColor: AppColor.primaryColor,
      centerTitle: true,
    );
  }

  Widget _buildRidesList() {
  return Expanded(
    child: RefreshIndicator(
      onRefresh: () async {
        await controller.fetchRides(); // جلب البيانات من جديد
      },
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(), // حتى لو القائمة فاضية
        itemCount: controller.data.length,
        itemBuilder: (context, index) {
          final item = controller.data[index];
          final isactive = item.isActive;
          return RideCard(
            countstudents: item.countstudent.toString(),
            title: item.roundName ?? 'Unknown Round'.tr,
            date: item.startDate ?? 'Unknown Date'.tr,
            isInProgress: isactive == 1,
            isactive: "active".tr,
            iconPath: ImageAssest.logo,
            onTap: isactive == 0
                ? () => _showStartRideConfirmation(
                      item.roundId.toString(),
                      item.roundType.toString(),
                      item.roundName.toString(),
                    )
                : () async {
                    final result = await Get.toNamed(
                      AppRoute.listchildrenoftheride,
                      arguments: {
                        "roundids": item.roundId!.toString(),
                        "roundssname": "",
                        "roundType": item.roundType.toString(),
                        "roundName": item.roundName.toString()
                      },
                    );
                    if (result != null && result is String) {
                      controller.endRide(result);
                    }
                  },
          );
        },
      ),
    ),
  );
}

  void _showStartRideConfirmation(
      String roundId, String roundType, String roundName) {
    Get.defaultDialog(
      title: "Alert".tr,
      titleStyle: const TextStyle(
        color: AppColor.primaryColor,
        fontWeight: FontWeight.bold,
      ),
      middleText: "Do You Want To Start The Ride ?".tr,
      actions: [
        _buildDialogButton(
          text: "Cancel".tr,
          color: AppColor.primaryColor,
          isOutline: true,
          onPressed: Get.back,
        ),
       _buildDialogButton(
  text: "Start".tr,
  color: AppColor.backgroundcolor,
  onPressed: () async {
    if (controller.isLoading.value) return; 
    controller.isLoading.value = true;

    try {
      Get.back();

      final ok = await controller.postRideStatus("1", roundId, "1", roundType);

   if(!ok){
     GetSnackBar(
        message: "All rides have ended.".tr,
        backgroundColor: AppColor.primaryColor,
        borderRadius: 20,
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 2),
      );
   }

      final result = await Get.toNamed(
        AppRoute.listchildrenoftheride,
        arguments: {
          "roundids": roundId,
          "roundssname": "",
          "roundType": roundType,
          "roundName": roundName,
        },
      );

      if (result is String && result.isNotEmpty) {
        controller.endRide(result);
      }
    } finally {
      controller.isLoading.value = false;
    }
  },
),
      ],
    );
  }

  Widget _buildDialogButton({
    required String text,
    required Color color,
    bool isOutline = false,
    required VoidCallback onPressed,
  }) {
    return ElevatedButton(
      style: ButtonStyle(
        backgroundColor: isOutline
            ? null
            : WidgetStateProperty.all<Color>(AppColor.primaryColor),
        side: WidgetStateProperty.all<BorderSide>(
          BorderSide(color: AppColor.primaryColor, width: isOutline ? 2 : 0),
        ),
      ),
      onPressed: onPressed,
      child: Text(text, style: TextStyle(color: color)),
    );
  }

  Widget _buildEndRoundButton(Size size) {
    return SizedBox(
      height: 500,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const SizedBox(height: 100),
          Text(
            "All rounds has ended".tr,
            style: TextStyle(
              color: AppColor.primaryColor,
              fontSize: size.width * 0.05,
            ),
          ),
          Container(
            margin: _responsivePadding,
            padding: const EdgeInsets.all(20.0),
            child: ElevatedButton(
              onPressed: () {
                Get.toNamed(AppRoute.homepage);
                _showRoundEndedMessage();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColor.primaryColor,
                padding: EdgeInsets.symmetric(
                  horizontal: size.width * 0.12,
                  vertical: size.height * 0.04,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
                elevation: 5,
              ),
              child: Text(
                "End Round".tr,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: size.width * 0.05,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showRoundEndedMessage() {
    Get.showSnackbar(
      GetSnackBar(
        message: "All rides have ended.".tr,
        backgroundColor: AppColor.primaryColor,
        borderRadius: 20,
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 2),
      ),
    );
  }
}
