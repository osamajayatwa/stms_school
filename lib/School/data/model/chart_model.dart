class ChartItem {
  int? roundId;
  int? roundType;
  int? busId;
  String? roundNameEn;
  String? roundNameAr;
  int? estimatedTotalRoundDistancePerTrip;
  String? dieselPricePerLiter;
  String? maintenanceCostPerRound;
  int? estimatedMonthlyRoundCost;

  ChartItem({
    this.roundId,
    this.roundType,
    this.busId,
    this.roundNameEn,
    this.roundNameAr,
    this.estimatedTotalRoundDistancePerTrip,
    this.dieselPricePerLiter,
    this.maintenanceCostPerRound,
    this.estimatedMonthlyRoundCost,
  });

  ChartItem.fromJson(Map<String, dynamic> json) {
    roundId = json['round_id'];
    roundType = json['round_type'];
    busId = json['bus_id'];
    roundNameEn = json['round_name_en'];

    roundNameAr = json['round_name_ar'];
    estimatedTotalRoundDistancePerTrip =
        json['estimated_total_round_distance_per_trip'];
    dieselPricePerLiter = json['diesel_price_per_liter'];
    maintenanceCostPerRound = json['maintenance_cost_per_round'];
    estimatedMonthlyRoundCost = json['estimated_monthly_round_cost'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['round_id'] = this.roundId;
    data['round_type'] = this.roundType;
    data['bus_id'] = this.busId;
    data['round_name_en'] = this.roundNameEn;
    data['round_name_ar'] = this.roundNameAr;
    data['estimated_total_round_distance_per_trip'] =
        this.estimatedTotalRoundDistancePerTrip;
    data['diesel_price_per_liter'] = this.dieselPricePerLiter;
    data['maintenance_cost_per_round'] = this.maintenanceCostPerRound;
    data['estimated_monthly_round_cost'] = this.estimatedMonthlyRoundCost;
    return data;
  }
}

class SummaryData {
  final int totalDistance;
  final String dieselPricePerLiter;
  final String maintenanceCostPerRound;
  final int estimatedMonthlyRoundCost;

  const SummaryData({
    required this.totalDistance,
    required this.dieselPricePerLiter,
    required this.maintenanceCostPerRound,
    required this.estimatedMonthlyRoundCost,
  });

  factory SummaryData.fromChartItems(List<ChartItem> items) {
    int totalDistance = 0;
    int totalCost = 0;

    for (var item in items) {
      totalDistance += item.estimatedTotalRoundDistancePerTrip ?? 0;
      totalCost += item.estimatedMonthlyRoundCost ?? 0;
    }

    String dieselPrice =
        items
            .firstWhere(
              (item) => item.dieselPricePerLiter != null,
              orElse: () => ChartItem(),
            )
            .dieselPricePerLiter ??
        '0';

    String maintenanceCost =
        items
            .firstWhere(
              (item) => item.maintenanceCostPerRound != null,
              orElse: () => ChartItem(),
            )
            .maintenanceCostPerRound ??
        '0';

    return SummaryData(
      totalDistance: totalDistance,
      estimatedMonthlyRoundCost: totalCost,
      dieselPricePerLiter: dieselPrice,
      maintenanceCostPerRound: maintenanceCost,
    );
  }
}
