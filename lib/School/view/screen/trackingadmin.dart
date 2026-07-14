// lib/School/views/admin_tracking.dart
// ignore_for_file: deprecated_member_use

import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:stms_school/School/controllers/trackingadmincontroller.dart';
import 'package:stms_school/core/class/statusrequest.dart';
import 'package:stms_school/core/constant/color.dart';
import 'package:stms_school/core/constant/imageassests.dart';
import 'package:url_launcher/url_launcher.dart';

class AdminTracking extends StatelessWidget {
  const AdminTracking({super.key});

  @override
  Widget build(BuildContext context) {
    Get.put(AdminTrackingController());

    return Scaffold(
      body: GetBuilder<AdminTrackingController>(
        builder: (controller) {
          if (controller.statusRequest == StatusRequest.failure) {
            return _ErrorView(onRetry: controller.retry);
          }

          return SizedBox.expand(
            child: Stack(
              children: [
                _buildMap(controller),
                _buildAppBar(controller),
                _buildBottomSheet(context),
                _buildMapControls(context),
                if (controller.statusRequest == StatusRequest.loading)
                  _buildLoadingOverlay(),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildLoadingOverlay() {
    return Positioned.fill(
      child: Container(
        color: Colors.black54,
        child: const Center(
          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3),
        ),
      ),
    );
  }

  Widget _buildMap(AdminTrackingController controller) {
    return GoogleMap(
      mapType: controller.currentMapType,
      initialCameraPosition:
          controller.currentCameraPosition ??
          const CameraPosition(
            target: AdminTrackingController.defaultLocation,
            zoom: AdminTrackingController.defaultZoom,
          ),
      markers: controller.markers,
      onMapCreated: (mapCtrl) {
        controller.onMapCreated(mapCtrl);
      },
      zoomControlsEnabled: false,
      myLocationButtonEnabled: false,
      compassEnabled: true,
    );
  }

  Widget _buildAppBar(AdminTrackingController controller) {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: SafeArea(
        child: Container(
          margin: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(25),
          ),
          child: Row(
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () {
                  Get.delete<AdminTrackingController>();
                  Get.back();
                },
              ),
              Expanded(
                child: Text(
                  'Live Bus Tracking'.tr,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              _ConnectionStatusWidget(controller: controller),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomSheet(BuildContext context) {
    return GetBuilder<AdminTrackingController>(
      builder: (ctrl) {
        return DraggableScrollableSheet(
          initialChildSize: 0.25,
          minChildSize: 0.1,
          maxChildSize: 0.6,
          snap: true,
          snapSizes: const [0.1, 0.37, 0.6],
          builder: (context, scrollController) {
            return Material(
              color: Colors.white,
              elevation: 8,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(30),
              ),
              child: SingleChildScrollView(
                controller: scrollController,
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 10,
                ),
                child: Column(
                  children: [
                    const SizedBox(height: 10),
                    Container(
                      width: 40,
                      height: 5,
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                    const SizedBox(height: 20),
                    _buildInfoRow(
                      Icons.school,
                      'Round Name'.tr,
                      ctrl.roundName ?? "",
                    ),
                    const Divider(thickness: 1.2, height: 30),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _StatItem(
                          icon: Icons.speed,
                          label: 'Speed'.tr,
                          value:
                              '${ctrl.currentSpeed.toStringAsFixed(1)} ${'km/h'.tr}',
                        ),
                        _StatItem(
                          icon: Icons.access_time,
                          label: 'Last Update\n from the bus'.tr,
                          value: ctrl.lastUpdateTime,
                        ),
                        _StatItem(
                          icon: Icons.speed,
                          label: 'eta'.tr,
                          value: ctrl.eta.toString(),
                        ),
                      ],
                    ),
                    const SizedBox(height: 25),
                    ElevatedButton.icon(
                      onPressed: ctrl.retry,
                      icon: const Icon(Icons.refresh, color: Colors.white),
                      label: Text(
                        'Refresh'.tr,
                        style: const TextStyle(color: Colors.white),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColor.primaryColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 30,
                          vertical: 14,
                        ),
                        elevation: 3,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildInfoRow(IconData icon, String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Row(
        children: [
          Icon(icon, color: AppColor.primaryColor, size: 22),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(color: Colors.grey[600], fontSize: 12),
              ),
              Text(
                value,
                style: const TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMapControls(BuildContext context) {
    return GetBuilder<AdminTrackingController>(
      builder: (ctl) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        return Positioned(
          bottom: 20,
          left: Get.locale?.languageCode == 'ar' ? 20 : null,
          right: Get.locale?.languageCode == 'ar' ? null : 20,
          child: Column(
            children: [
              FloatingActionButton(
                heroTag: '',
                mini: true,
                tooltip: 'Bus Info'.tr,
                backgroundColor: isDark ? Colors.grey[800] : Colors.white,
                child: Icon(
                  Icons.info,
                  color: isDark ? Colors.white : Colors.black,
                ),
                onPressed: () => busInfo(),
              ),
              const SizedBox(height: 12),
              FloatingActionButton(
                heroTag: 'mapType',
                mini: true,
                tooltip: 'Toggle Map Type'.tr,
                backgroundColor: isDark ? Colors.grey[800] : Colors.white,
                child: Icon(
                  Icons.map,
                  color: isDark ? Colors.white : Colors.black,
                ),
                onPressed: () => ctl.toggleMapType(),
              ),
              const SizedBox(height: 12),
              FloatingActionButton(
                heroTag: 'btn_zoom_in',
                mini: true,
                backgroundColor: AppColor.primaryColor,
                onPressed: () => ctl.zoomIn(),
                child: const Icon(Icons.add, color: AppColor.backgroundcolor),
              ),
              const SizedBox(height: 12),
              FloatingActionButton(
                heroTag: 'btn_zoom_out',
                mini: true,
                backgroundColor: AppColor.primaryColor,
                onPressed: () => ctl.zoomOut(),
                child: const Icon(
                  Icons.remove,
                  color: AppColor.backgroundcolor,
                ),
              ),
              const SizedBox(height: 12),
              FloatingActionButton(
                heroTag: 'btn_center',
                mini: true,
                backgroundColor: AppColor.primaryColor,
                onPressed: () => ctl.centerMap(),
                child: const Icon(
                  Icons.gps_fixed,
                  color: AppColor.backgroundcolor,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ConnectionStatusWidget extends StatelessWidget {
  final AdminTrackingController controller;
  const _ConnectionStatusWidget({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
      decoration: BoxDecoration(
        color: controller.statusRequest == StatusRequest.success
            ? Colors.green.withOpacity(0.1)
            : Colors.red.withOpacity(0.1),
        borderRadius: BorderRadius.horizontal(
          left: Get.locale?.languageCode == 'ar'
              ? const Radius.circular(25)
              : Radius.zero,
          right: Get.locale?.languageCode == 'en'
              ? const Radius.circular(25)
              : Radius.zero,
        ),
      ),
      child: Row(
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              color: controller.statusRequest == StatusRequest.success
                  ? Colors.green
                  : Colors.red,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            controller.statusRequest == StatusRequest.success
                ? 'Connected'.tr
                : 'Disconnected'.tr,
            style: TextStyle(
              color: controller.statusRequest == StatusRequest.success
                  ? Colors.green
                  : Colors.red,
            ),
          ),
        ],
      ),
    );
  }
}

// make sure this file contains AppColor

Future<void> busInfo() async {
  final driverName = Get.arguments['drivername'] ?? 'N/A';
  final driverPhone = Get.arguments['driverphone'] ?? 'N/A';
  final managerName = Get.arguments['managername'] ?? 'N/A';
  final managerPhone = Get.arguments['managerphone'] ?? 'N/A';
  final busNumber = Get.arguments['busnumber'] ?? 'N/A';

  AwesomeDialog(
    context: Get.context!,
    dialogType: DialogType.noHeader,
    animType: AnimType.scale,
    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
    body: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Center(
          child: Text(
            "Bus Details".tr,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: AppColor.primaryColor,
            ),
          ),
        ),
        const SizedBox(height: 20),
        _infoRow("Driver Name".tr, driverName, Icons.person),
        _infoRow("Driver Phone".tr, driverPhone, Icons.phone),
        _infoRow("Manager Name".tr, managerName, Icons.manage_accounts),
        _infoRow("Manager Phone".tr, managerPhone, Icons.phone_android),
        _infoRow("Bus Number".tr, busNumber, Icons.directions_bus),
        const SizedBox(height: 16),
      ],
    ),
    btnOk: ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColor.primaryColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 12),
      ),
      onPressed: () => Get.back(),
      child: Text(
        'Close'.tr,
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
    ),
    btnOkColor: AppColor.primaryColor,
    dialogBorderRadius: BorderRadius.circular(20),
    width: Get.width * 0.85,
  ).show();
}

Future<void> _makePhoneCall(String phoneNumber) async {
  final Uri url = Uri(scheme: 'tel', path: phoneNumber);
  if (await canLaunchUrl(url)) {
    await launchUrl(url);
  } else {
    Get.snackbar(
      'Error'.tr,
      'Could not launch phone dialer.'.tr,
      backgroundColor: AppColor.red,
      colorText: Colors.white,
    );
  }
}

Widget _infoRow(String title, String value, IconData icon) {
  final isPhone = value.startsWith('0') || value.startsWith('+');
  return Container(
    margin: const EdgeInsets.only(bottom: 12),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: AppColor.primaryColor, size: 20),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 14,
                  color: AppColor.primaryColor,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 2),
              GestureDetector(
                onTap: isPhone ? () => _makePhoneCall(value) : null,
                child: Text(
                  value,
                  style: TextStyle(
                    fontSize: 12,
                    color: isPhone
                        ? Colors.blue
                        : AppColor.primaryColor.withOpacity(0.7),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              SizedBox(height: 5),
              Divider(height: 12, thickness: 1.5),
            ],
          ),
        ),
      ],
    ),
  );
}

class _ErrorView extends StatelessWidget {
  final VoidCallback onRetry;
  const _ErrorView({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset(ImageAssest.loginlogo, height: 150),
          const SizedBox(height: 20),
          Text(
            'connection_error'.tr,
            style: const TextStyle(fontSize: 18, color: Colors.grey),
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            icon: const Icon(Icons.refresh),
            label: Text("reconnect".tr),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
            onPressed: onRetry,
          ),
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final IconData icon;
  final String label, value;
  const _StatItem({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Icon(icon, size: 20, color: AppColor.primaryColor),
      const SizedBox(height: 4),
      Text(
        value,
        textAlign: TextAlign.center,
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
      Text(
        label,
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 12, color: Colors.grey),
      ),
    ],
  );
}
