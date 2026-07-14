// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:modal_bottom_sheet/modal_bottom_sheet.dart';
import 'package:stms_school/Driver/controllers/Tracking/tracking_controller.dart';
import 'package:stms_school/core/class/handilingdataview.dart';
import 'package:stms_school/core/constant/color.dart';

class Tracking extends StatelessWidget {
  const Tracking({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(TrackingControllerImp());

    final List<dynamic> args = Get.arguments is List
        ? List<dynamic>.from(Get.arguments as List)
        : <dynamic>[];

    if (args.length < 6) {
      return Scaffold(
        body: Center(
          child: Text(
            'Invalid tracking parameters'.tr,
            style: const TextStyle(color: Colors.red),
          ),
        ),
      );
    }

    final int childIndex =
        (args.length > 1 && args[1] is int) ? args[1] as int : 0;

    final String childName = (args.length > 2 && args[2] is String)
        ? args[2] as String
        : 'Unknown Student'.tr;

    final String roundName = (args.length > 3 && args[3] is String)
        ? args[3] as String
        : 'Unknown Round'.tr;

    final String roundType =
        (args.length > 5 && args[5] is String) ? args[5] as String : '1';

    return Scaffold(
      body: Stack(
        children: [
          // ---------------- MAP ----------------
          GetBuilder<TrackingControllerImp>(
            builder: (_) => HandilingDataView(
              statusrequest: controller.statusRequest,
              widget: GoogleMap(
                mapType: MapType.normal,
                polylines: controller.polylineset,
                markers: controller.markers.toSet(),
                initialCameraPosition: controller.cameraPosition ??
                    const CameraPosition(
                      target: LatLng(0, 0),
                      zoom: 16.5,
                    ),
                onMapCreated: (gm) {
                  if (!controller.mapController.isCompleted) {
                    controller.mapController.complete(gm);
                  }
                  controller.gmc = gm;
                },
                myLocationEnabled: true,
                myLocationButtonEnabled: false,
                zoomControlsEnabled: false,
                compassEnabled: true,
              ),
            ),
          ),

          // ---------------- TOP BAR ----------------
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              child: Container(
                margin: const EdgeInsets.all(14),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: const [
                    BoxShadow(
                      blurRadius: 12,
                      color: Colors.black12,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new),
                      onPressed: () {
                        Get.delete<TrackingControllerImp>();
                        Get.back();
                      },
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        'Live Tracking'.tr,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 8),
                      decoration: BoxDecoration(
                        color: AppColor.primaryColor.withOpacity(.08),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.person,
                              size: 18, color: AppColor.primaryColor),
                          const SizedBox(width: 6),
                          SizedBox(
                            width: 140,
                            child: Text(
                              childName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: AppColor.primaryColor,
                                fontWeight: FontWeight.w700,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // ---------------- MY LOCATION BUTTON ----------------
          Positioned(
            bottom: 340,
            right: Get.locale?.languageCode == 'ar' ? null : 18,
            left: Get.locale?.languageCode == 'ar' ? 18 : null,
            child: FloatingActionButton(
              heroTag: 'my_loc',
              backgroundColor: AppColor.primaryColor,
              onPressed: controller.getCurrentLocation,
              child: const Icon(Icons.my_location, color: Colors.white),
            ),
          ),

          // ---------------- BOTTOM SHEET ----------------
          DraggableScrollableSheet(
            initialChildSize: 0.36,
            minChildSize: 0.12,
            maxChildSize: 0.55,
            snap: true,
            snapSizes: const [0.12, 0.36, 0.55],
            builder: (context, scrollController) {
              return Material(
                color: Colors.white,
                elevation: 12,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(26)),
                child: SingleChildScrollView(
                  controller: scrollController,
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
                  child: Column(
                    children: [
                      const SizedBox(height: 6),
                      Container(
                        width: 46,
                        height: 5,
                        decoration: BoxDecoration(
                          color: Colors.grey[300],
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      const SizedBox(height: 14),

                      _headerTile(
                        title: 'Student'.tr,
                        value: childName,
                        icon: Icons.person,
                      ),
                      const SizedBox(height: 10),
                      _headerTile(
                        title: 'Round'.tr,
                        value: roundName,
                        icon: Icons.school,
                      ),

                      const SizedBox(height: 10),

                      // ETA + Speed cards
                      Obx(() => _etaSpeedRow(controller)),

                      const SizedBox(height: 14),

                      // Buttons row
                      _actionButtons(context, controller, childIndex, roundType),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _headerTile({
    required String title,
    required String value,
    required IconData icon,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: AppColor.primaryColor.withOpacity(.12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: AppColor.primaryColor),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: TextStyle(color: Colors.grey[600], fontSize: 12)),
                const SizedBox(height: 2),
                Text(
                  value,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontWeight: FontWeight.w900, fontSize: 15),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _etaSpeedRow(TrackingControllerImp controller) {
    final etaValue = controller.eta.value.trim();
    final isBusy = etaValue.isEmpty ||
        etaValue.contains('Calculating'.tr) ||
        etaValue.contains('Error'.tr);

    final speed = controller.speedKmh;

    return Row(
      children: [
        Expanded(
          child: _miniStatCard(
            icon: Icons.access_time,
            title: 'ETA'.tr,
            value: isBusy ? '${'Calculating'.tr}...' : etaValue,
            sub: controller.distance.value.isNotEmpty
                ? '${controller.distance.value}  ${'remaining'.tr}'
                : null,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _miniStatCard(
            icon: Icons.speed,
            title: 'Speed'.tr,
            value: '${speed.toStringAsFixed(1)} ${'km/h'.tr}',
            sub: speed < 1 ? 'Waiting'.tr : null,
          ),
        ),
      ],
    );
  }

  Widget _miniStatCard({
    required IconData icon,
    required String title,
    required String value,
    String? sub,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColor.primaryColor.withOpacity(.12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: AppColor.primaryColor, size: 20),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: TextStyle(color: Colors.grey[600], fontSize: 12)),
                const SizedBox(height: 2),
                Text(
                  value,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontWeight: FontWeight.w900, fontSize: 13),
                ),
                if (sub != null) ...[
                  const SizedBox(height: 2),
                  Text(sub,
                      style: TextStyle(color: Colors.grey[600], fontSize: 10)),
                ],
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _actionButtons(
    BuildContext context,
    TrackingControllerImp controller,
    int childIndex,
    String roundType,
  ) {
    return Row(
      children: [
        Expanded(
          child: _actionButton(
            icon: Icons.map,
            label: 'Open Map'.tr,
            color: AppColor.primaryColor,
            onTap: controller.launchGoogleMaps,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _actionButton(
            icon: Icons.flag_circle,
            label: 'Arrived'.tr,
            color: controller.hasArrived() ? AppColor.green : AppColor.grey2,
            onTap: () {
              if (controller.hasArrived()) {
                _confirmBusHasArrived(
                    controller, context, childIndex, roundType);
              } else {
                Get.snackbar(
                  'Error'.tr,
                  'You must arrive at the destination before confirming arrival.'
                      .tr,
                  backgroundColor: AppColor.backgroundcolor,
                  colorText: AppColor.primaryColor,
                );
              }
            },
          ),
        ),
      ],
    );
  }

  Widget _actionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: color.withOpacity(.10),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: color.withOpacity(.25)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 6),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w800,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmBusHasArrived(
    TrackingControllerImp controller,
    BuildContext context,
    int childIndex,
    String roundType,
  ) {
    final String childName = (Get.arguments is List &&
            (Get.arguments as List).length > 2 &&
            (Get.arguments as List)[2] is String)
        ? (Get.arguments as List)[2] as String
        : 'Unknown Student'.tr;

    showMaterialModalBottomSheet(
      context: context,
      builder: (_) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              "${'Confirm arrival for'.tr} $childName",
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text('Cancel'.tr),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                        backgroundColor: AppColor.green),
                    onPressed: () {
                      Navigator.pop(context);
                      if (roundType == "1") {
                        controller.postStatusHasArrived();
                        _confirmStudentInTheBus(
                            controller, context, childIndex);
                      } else {
                        controller.postStatusHasArrivedHome();
                        _confirmStudentAtHome(controller, context, childIndex);
                      }
                    },
                    child: Text('Confirm'.tr,
                        style: const TextStyle(color: Colors.white)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _confirmStudentInTheBus(
      TrackingControllerImp controller, BuildContext context, int childIndex) {
    final List<dynamic> arguments = Get.arguments is List ? Get.arguments : [];

    final String childname = (arguments.length > 2 && arguments[2] is String)
        ? arguments[2]
        : 'Unknown Student'.tr;

    showMaterialModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              "${'Confirm'.tr} $childname ${'in the bus?'.tr}",
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text('Cancel'.tr),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      controller.postStatusStudentInTheBus();
                      Navigator.pop(context);
                      _goToNextStudent(context, childIndex);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColor.green,
                    ),
                    child: Text('Confirm'.tr,
                        style: const TextStyle(color: Colors.white)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _confirmStudentAtHome(
      TrackingControllerImp controller, BuildContext context, int childIndex) {
    final List<dynamic> arguments = Get.arguments is List ? Get.arguments : [];

    final String childname = (arguments.length > 2 && arguments[2] is String)
        ? arguments[2]
        : 'Unknown Student'.tr;

    showMaterialModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              "${'Confirm'.tr} $childname ${'in the home?'.tr}",
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text('Cancel'.tr),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      _goToNextStudent(context, childIndex);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColor.green,
                    ),
                    child: Text('Confirm'.tr,
                        style: const TextStyle(color: Colors.white)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _goToNextStudent(BuildContext context, int childIndex) {
    showMaterialModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Go To Next Student ?'.tr,
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text('Cancel'.tr),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      final controller = Get.find<TrackingControllerImp>();
                      if (controller.hasArrived()) {
                        Navigator.pop(context);
                        Get.back(result: childIndex);
                      } else {
                        Navigator.pop(context);
                        Get.snackbar(
                          'Error'.tr,
                          'You must arrive at the destination before proceeding.'
                              .tr,
                          backgroundColor: AppColor.backgroundcolor,
                          colorText: AppColor.primaryColor,
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColor.red,
                    ),
                    child: Text('Go Next'.tr,
                        style: const TextStyle(color: Colors.white)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
