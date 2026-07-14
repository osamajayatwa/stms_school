import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shimmer/shimmer.dart';
import 'package:syncfusion_flutter_charts/charts.dart';

import 'package:stms_school/School/controllers/chart/chart_controller.dart';
import 'package:stms_school/School/data/model/chart_model.dart';
import 'package:stms_school/School/view/screen/customappbar.dart';
import 'package:stms_school/core/class/statusrequest.dart';
import 'package:stms_school/core/constant/color.dart';
import 'package:stms_school/core/constant/imageassests.dart';
import 'package:stms_school/core/functions/translatefatabase.dart';

class ChartView extends StatelessWidget {
  const ChartView({super.key});

  @override
  Widget build(BuildContext context) {
    final heightSize = MediaQuery.of(context).size.height;

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(heightSize * 0.22),
        child: STMSHomeHeaderBar(
          title: 'Transport Cost Analysis'.tr,
          height: heightSize * 0.22,
          showDrawer: false,
          showButton: false,
          titleIcon: Icons.bar_chart,
          onBack: () => Get.back(),
        ),
      ),
      body: GetBuilder<ChartController>(
        init: ChartController(Get.find()),
        builder: (controller) {
          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: _buildContent(controller),
          );
        },
      ),
    );
  }

  Widget _buildContent(ChartController controller) {
    if (controller.statusRequest == StatusRequest.loading) {
      return _buildSkeletonLoader();
    }

    if (controller.statusRequest == StatusRequest.failure) {
      return _buildErrorWidget(controller);
    }

    if (controller.summaryData == null) {
      return _buildErrorWidget(controller);
    }

    return ListView(
      children: [
        _buildSummaryCard(controller.summaryData!),
        const SizedBox(height: 20),
        _buildChart(controller.chartItems),
      ],
    );
  }

  Widget _buildChart(RxList<ChartItem> items) {
    final Map<String, List<ChartItem>> groupedItems = {};

    for (final item in items) {
      final roundName = translateDatabase(item.roundNameAr, item.roundNameEn) ?? '';
      groupedItems.putIfAbsent(roundName, () => []);
      groupedItems[roundName]!.add(item);
    }

    return Column(
      children: groupedItems.entries.map((entry) {
        final roundName = entry.key;
        final roundItems = entry.value;

        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 8.0),
          child: NeumorphicChartContainer(
            child: ExpansionTile(
              tilePadding: const EdgeInsets.symmetric(horizontal: 20),
              title: Text(
                roundName,
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColor.primaryColor,
                ),
              ),
              iconColor: AppColor.primaryColor,
              children: [
                SizedBox(
                  height: 400,
                  child: RepaintBoundary(
                    child: SfCartesianChart(
                      // ✅ مهم جداً ضد الكراش مع ExpansionTile
                      enableAxisAnimation: false,
                      plotAreaBorderWidth: 0,
                      isTransposed: true,
                      primaryXAxis: CategoryAxis(
                        labelStyle: GoogleFonts.poppins(
                          color: AppColor.primaryColor,
                        ),
                      ),
                      primaryYAxis: NumericAxis(
                        labelStyle: GoogleFonts.poppins(
                          color: AppColor.primaryColor,
                        ),
                        numberFormat: NumberFormat.simpleCurrency(decimalDigits: 0),
                      ),
                      series: <BarSeries<ChartItem, String>>[
                        BarSeries<ChartItem, String>(
                          // ✅ مهم جداً ضد الكراش
                          animationDuration: 0,
                          dataSource: roundItems,

                          // ✅ لا تكرر نفس X (كان سبب رسم غريب)
                          xValueMapper: (ChartItem item, int index) =>
                              '${'Trip'.tr} ${index + 1}',

                          yValueMapper: (ChartItem item, _) =>
                              item.estimatedMonthlyRoundCost ?? 0,

                          color: AppColor.primaryColor,
                          width: 0.4,
                          dataLabelSettings: DataLabelSettings(
                            isVisible: true,
                            textStyle: GoogleFonts.poppins(fontSize: 14),
                          ),
                          gradient: LinearGradient(
                            colors: [AppColor.primaryColor, AppColor.seconedcolor],
                            stops: const [0.1, 0.9],
                          ),
                        ),
                      ],
                      tooltipBehavior: TooltipBehavior(
                        enable: true,
                        format: 'point.x : point.y JOD',
                        color: AppColor.primaryColor,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildSummaryCard(SummaryData summaryData) {
    final summaryItems = [
      _SummaryItem(
        label: 'Diesel Price'.tr,
        value: '${summaryData.dieselPricePerLiter}/L',
        icon: Icons.local_gas_station,
      ),
      _SummaryItem(
        label: 'Maintenance'.tr,
        value: '${summaryData.maintenanceCostPerRound}',
        icon: Icons.build,
      ),
    ];

    final ScrollController scrollController = ScrollController();

    return SizedBox(
      height: 120,
      child: ListView.separated(
        controller: scrollController,
        scrollDirection: Axis.horizontal,
        itemCount: summaryItems.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (context, index) => _buildSummaryItem(
          summaryItems[index],
          index: index,
          itemCount: summaryItems.length,
          scrollController: scrollController,
        ),
      ),
    );
  }

  Widget _buildSummaryItem(
    _SummaryItem item, {
    required int index,
    required int itemCount,
    required ScrollController scrollController,
  }) {
    return Container(
      width: 350,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      decoration: BoxDecoration(
        color: AppColor.primaryColor,
        borderRadius: BorderRadius.circular(25),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(item.icon, color: Colors.white, size: 34),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.label.toUpperCase(),
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: Colors.white.withOpacity(0.9),
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  item.value,
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    shadows: [
                      Shadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 4,
                        offset: const Offset(1, 1),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: () {
              final nextIndex = index + 1;
              if (nextIndex < itemCount) {
                final offset = nextIndex * 360.0;
                scrollController.animateTo(
                  offset,
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                );
              }
            },
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.navigate_next_rounded,
                size: 30,
                color: AppColor.backgroundcolor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSkeletonLoader() {
    return ListView(
      children: [
        Shimmer.fromColors(
          baseColor: Colors.grey.shade300,
          highlightColor: Colors.grey.shade100,
          child: Container(
            height: 100,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
          ),
        ),
        const SizedBox(height: 20),
        Shimmer.fromColors(
          baseColor: Colors.grey.shade300,
          highlightColor: Colors.grey.shade100,
          child: Container(
            height: 400,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildErrorWidget(ChartController controller) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(ImageAssest.loginlogo, height: 150),
            const SizedBox(height: 20),
            Text(
              "Error Loading Data".tr,
              style: GoogleFonts.poppins(
                color: Colors.red.shade700,
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              icon: const Icon(Icons.refresh),
              label: Text(
                'Try Again'.tr,
                style: GoogleFonts.poppins(fontWeight: FontWeight.w500),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColor.primaryColor,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
              ),
              onPressed: controller.fetchChartData,
            ),
          ],
        ),
      ),
    );
  }
}

class NeumorphicChartContainer extends StatelessWidget {
  final Widget child;
  const NeumorphicChartContainer({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColor.primaryColor.withOpacity(0.3),
        borderRadius: BorderRadius.circular(25),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(25),
        child: child,
      ),
    );
  }
}

class _SummaryItem {
  final String label;
  final String value;
  final IconData icon;

  const _SummaryItem({
    required this.label,
    required this.value,
    required this.icon,
  });
}
