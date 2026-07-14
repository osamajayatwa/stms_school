import 'dart:convert';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:stms_school/Driver/data/data%20source/remote/ridesdata.dart';
import 'package:stms_school/Driver/data/model/driver_rounds.dart';
import 'package:stms_school/core/class/statusrequest.dart';
import 'package:stms_school/core/functions/handilingdata.dart';
import 'package:stms_school/core/services/services.dart';
import 'package:http/http.dart' as http;

class RidesController extends GetxController {
  RxBool isLoading = false.obs;
  late StatusRequest statusRequest;
  RidesData ridesData = RidesData(Get.find());
  MyServices myServices = Get.find();
  bool isRideEnded = false;
  String? roundType;
  List<GetRoundsForDriver> data = [];
  String? roundId;
  String? isActive;
  String? lang;
  List<bool> rideStatus = [];
  List<String> endedRides = [];
  bool rideEnded = false;
  String currentLang = Get.locale?.languageCode ?? 'en';

  @override
  void onInit() {
    lang = myServices.sharedPreferences.getString("lang");
    fetchRides();

    super.onInit();
  }

  fetchRides() async {
    statusRequest = StatusRequest.loading;
    update();

    var response = await ridesData.getData(
        myServices.sharedPreferences.getString("manager_id").toString(),
        Get.arguments[1].toString(),
        lang!);
    statusRequest = handilingData(response);
    if (statusRequest == StatusRequest.success) {
      List<dynamic> jsonData = response['items'];
      data = jsonData.map((item) => GetRoundsForDriver.fromJson(item)).toList();
    }

    update();
  }


  bool isRideActive(String? startDate) {
    if (startDate == null || startDate.isEmpty) return false;

    {
      final now = DateTime.now();
      DateTime start;

      if (startDate.contains(":")) {
        String todayDate = DateFormat("yyyy-MM-dd").format(now);
        String fullDate = "$todayDate $startDate";
        final formatter = DateFormat("yyyy-MM-dd HH:mm:ss");
        start = formatter.parse(fullDate);
      } else {
        final formatter = DateFormat("yyyy-MM-dd HH:mm:ss");
        start = formatter.parse(startDate);
      }

      final end = start.add(Duration(hours: 1));

      return now.isAfter(start) && now.isBefore(end);
    }
  }

Future<bool> postRideStatus(
  String msg,
  String roundId,
  String isActive,
  String roundType,
) async {
  try {
    final response = await ridesData.postData(msg, roundId, isActive, roundType);

    if (response is int) return response == 1;

    if (response is Map) {
      final s = response['status']?.toString().toLowerCase();
      return (s == 'successfull' || s == 'successful' || s == 'success');
    }

    if (response is String) {
      final s = response.toLowerCase().trim();
      return (s == '1' || s.contains('success'));
    }

    return false;
  } catch (_) {
    return false;
  }
}


  bool checkIfAllRidesEnded() {
    return data.every((ride) => endedRides.contains(ride.roundId));
  }

  void endRide(
    String roundId,
  ) {
    rideEnded = true;
    isRideEnded = true;

    endedRides.add(roundId);
    data.removeWhere((ride) => ride.roundId == roundId);
    update();
  }

  void startRide(int index) {
    if (index > 0 && !rideStatus[index - 1]) {
      return;
    }

    rideStatus[index] = true;
    update();
  }

  bool canStartNextRide(int index) {
    if (index > 0 && !rideStatus[index - 1]) {
      return false;
    }
    return true;
  }

  Future<List<String>> getParentTokens(String roundId) async {
    final response = await http.get(
      Uri.parse(''),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body) as List;
      return data.map((e) => e['fcm_token'].toString()).toList();
    } else {
      return [];
    }
  }
}
