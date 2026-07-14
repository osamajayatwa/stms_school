// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:modal_bottom_sheet/modal_bottom_sheet.dart';
import 'package:stms_school/Driver/controllers/Tracking/tracking_to_school_controller.dart';
import 'package:stms_school/Driver/controllers/rounds/list_student_of_the_round.dart';
import 'package:stms_school/core/class/handilingdataview.dart';
import 'package:stms_school/core/constant/color.dart';
import 'package:stms_school/core/constant/routes.dart';

class TrackingToSchool extends StatelessWidget {
  const TrackingToSchool({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Get.put(TrackingToSchoolControllerImp());

    final List<dynamic> args = Get.arguments is List
        ? List<dynamic>.from(Get.arguments as List)
        : <dynamic>[];

    final String schoolName = (args.length > 2 && args[2] is String)
        ? args[2] as String
        : 'School'.tr;

    return Scaffold(
      body: Stack(
        children: [
          // ---------------- MAP ----------------
          GetBuilder<TrackingToSchoolControllerImp>(
            builder: (_) => HandilingDataView(
              statusrequest: c.statusRequest,
              widget: GoogleMap(
                mapType: MapType.normal,
                polylines: c.polylineset,
                markers: c.markers, // ✅ Set<Marker>
                initialCameraPosition: c.cameraPosition ??
                    const CameraPosition(target: LatLng(31.9544, 35.9106), zoom: 16.0),
                onMapCreated: (gm) {
                  if (!c.mapController.isCompleted) {
                    c.mapController.complete(gm); // ✅ prevent double complete
                  }
                  c.gmc = gm;
                },
                myLocationEnabled: true, // إذا بدك تخفي النقطة الزرقاء خليه false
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
                        Get.delete<TrackingToSchoolControllerImp>(); // ✅ stop stream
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
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                      decoration: BoxDecoration(
                        color: AppColor.primaryColor.withOpacity(.08),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.school, size: 18, color: AppColor.primaryColor),
                          const SizedBox(width: 6),
                          Text(
                            schoolName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppColor.primaryColor,
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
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
              onPressed: () => c.getCurrentLocation(),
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
                borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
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
                        title: 'School'.tr,
                        value: schoolName,
                        icon: Icons.school,
                      ),

                      const SizedBox(height: 10),

                      // ETA + Speed cards
                      Obx(() => _etaSpeedRow(c)),

                      const SizedBox(height: 14),

                      // Buttons row
                      GetBuilder<TrackingToSchoolControllerImp>(
                        builder: (_) => _actionButtons(context, c),
                      ),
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

  // ---------------- UI HELPERS ----------------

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
                Text(title, style: TextStyle(color: Colors.grey[600], fontSize: 12)),
                const SizedBox(height: 2),
                Text(
                  value,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _etaSpeedRow(TrackingToSchoolControllerImp c) {
    final etaValue = c.eta.value.trim();
    final isBusy = etaValue.isEmpty ||
        etaValue.contains('Calculating'.tr) ||
        etaValue.contains('Error'.tr);

    final speed = c.speedKmh;

    return Row(
      children: [
        Expanded(
          child: _miniStatCard(
            icon: Icons.access_time,
            title: 'ETA'.tr,
            value: isBusy ? '${'Calculating'.tr}...' : etaValue,
            sub: c.distance.value.isNotEmpty
                ? '${c.distance.value}  ${'remaining'.tr}'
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
                Text(title, style: TextStyle(color: Colors.grey[600], fontSize: 12)),
                const SizedBox(height: 2),
                Text(
                  value,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13),
                ),
                if (sub != null) ...[
                  const SizedBox(height: 2),
                  Text(sub, style: TextStyle(color: Colors.grey[600], fontSize: 10)),
                ],
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _actionButtons(BuildContext context, TrackingToSchoolControllerImp c) {
    final arrived = !c.hasArrived();

    return Row(
      children: [
        Expanded(
          child: _actionButton(
            icon: Icons.map,
            label: 'Open Map'.tr,
            color: AppColor.primaryColor,
            onTap: c.launchGoogleMaps,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _actionButton(
            icon: Icons.flag_circle,
            label: 'Arrived'.tr,
            color: arrived ? AppColor.green : AppColor.grey2,
            onTap: () {
              if (!arrived) {
                Get.snackbar(
                  'Error'.tr,
                  'You must arrive at the destination before confirming arrival.'.tr,
                  backgroundColor: AppColor.backgroundcolor,
                  colorText: AppColor.primaryColor,
                );
                return;
              }
              _goToNextRound(context, Get.arguments[0]?.toString() ?? '');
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

  void _goToNextRound(BuildContext context, String roundId) {
    final roundType = Get.arguments[1].toString();

    showMaterialModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Go To Next Round ?'.tr, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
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
                    style: ElevatedButton.styleFrom(backgroundColor: AppColor.red),
                    onPressed: () {
                      Navigator.pop(context);

                      final studentController = Get.find<StudentController>();
                      final c = Get.find<TrackingToSchoolControllerImp>();

                      if (c.hasArrived()) {
                        Get.snackbar(
                          'Error'.tr,
                          'You must arrive at the destination before proceeding.'.tr,
                          backgroundColor: AppColor.backgroundcolor,
                          colorText: AppColor.primaryColor,
                        );
                        return;
                      }

                      Get.defaultDialog(
                        title: "Alert".tr,
                        titleStyle: const TextStyle(
                          color: AppColor.primaryColor,
                          fontWeight: FontWeight.bold,
                        ),
                        middleText: roundType == "1"
                            ? "All the students in the school?".tr
                            : "All the students in there home?".tr,
                        actions: [
                          OutlinedButton(
                            onPressed: Get.back,
                            child: Text("Cancel".tr),
                          ),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(backgroundColor: AppColor.primaryColor),
                            onPressed: () {
                              if (roundType == "1") {
                                studentController.endRide(isEvening: false);
                              } else {
                                studentController.endRide(isEvening: true);
                              }
                              Get.offAllNamed(AppRoute.homepage, arguments: roundId);
                            },
                            child: Text("Yes".tr, style: const TextStyle(color: Colors.white)),
                          ),
                        ],
                      );
                    },
                    child: Text('Go Next'.tr, style: const TextStyle(color: Colors.white)),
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
