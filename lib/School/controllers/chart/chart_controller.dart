import 'package:get/get.dart';
import 'package:stms_school/School/data/data%20source/remote/chart_data.dart';
import 'package:stms_school/School/data/model/chart_model.dart';
import 'package:stms_school/core/class/crud.dart';
import 'package:stms_school/core/class/statusrequest.dart';
import 'package:stms_school/core/functions/handilingdata.dart';
import 'package:stms_school/core/services/services.dart';

class ChartController extends GetxController {
  final Crud crud;
  final ChartData chartData = ChartData(Get.find());
  final MyServices services = Get.find();

  ChartController(this.crud);

  SummaryData? summaryData;
  StatusRequest statusRequest = StatusRequest.none;

  /// data
  RxList<ChartItem> chartItems = <ChartItem>[].obs;

  late final String school;
  late final String branch;

  @override
  void onInit() {
    super.onInit();
    school = services.sharedPreferences.getString("id_school") ?? '';
    branch = services.sharedPreferences.getString("branch_id") ?? '';
    fetchChartData();
  }

  Future<void> fetchChartData() async {
    statusRequest = StatusRequest.loading;
    update();

    try {
      final response = await chartData.getData(
        school,
        branch,
      );

      final handled = handilingData(response);
      if (handled != StatusRequest.success) {
        throw Exception('Failed to load data');
      }

      final items = response['items'];
      if (items == null || items is! List) {
        throw Exception('No data available');
      }

      chartItems.value =
          items.map((e) => ChartItem.fromJson(e)).toList().cast<ChartItem>();

      summaryData = _calculateSummaryData();
      statusRequest = StatusRequest.success;
    } catch (_) {
      statusRequest = StatusRequest.failure;
    }

    update();
  }

  SummaryData _calculateSummaryData() {
    final item = chartItems.isNotEmpty ? chartItems.first : null;
    return SummaryData(
      totalDistance: item?.estimatedTotalRoundDistancePerTrip ?? 0,
      dieselPricePerLiter: item?.dieselPricePerLiter ?? '0.00',
      maintenanceCostPerRound: item?.maintenanceCostPerRound ?? '0.00',
      estimatedMonthlyRoundCost: item?.estimatedMonthlyRoundCost ?? 0,
    );
  }

  @override
  void onClose() {
    super.onClose();
  }
}
