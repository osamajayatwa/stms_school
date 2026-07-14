import 'package:get/get.dart';
import 'package:stms_school/Driver/data/data%20source/remote/childdata.dart';
import 'package:stms_school/Driver/data/model/stdfordriver.dart';
import 'package:stms_school/core/class/statusrequest.dart';
import 'package:stms_school/core/functions/handilingdata.dart';
import 'package:stms_school/core/services/services.dart';

class StudentController extends GetxController {
  final ChildsData _childData = ChildsData(Get.find());
  final MyServices _myServices = Get.find();

  StatusRequest statusRequest = StatusRequest.loading;

  List<StdForDriver> students = [];
  String? roundId;
  String? lang;

  int lastEndedChildIndex = -1;
  bool rideEnded = false;

  @override
  Future<void> onInit() async {
    super.onInit();

    // Load saved index and language
    lastEndedChildIndex =
        _myServices.sharedPreferences.getInt('lastEndedIndex') ?? -1;
    lang = _myServices.sharedPreferences.getString("lang");

    // Get round ID from arguments
    roundId = Get.arguments['roundids'];

    // Load initial data
    await fetchStudentList();
  }

  /// Fetch the student list from API
  Future<void> fetchStudentList() async {
    if (roundId == null || lang == null) return;

    statusRequest = StatusRequest.loading;
    update();

    try {
      final managerId =
          _myServices.sharedPreferences.getString("manager_id") ?? "";
      final response = await _childData.getData(managerId, roundId!, lang!);

      if (handilingData(response) == StatusRequest.success) {
        List<dynamic> jsonData = response['items'];
        students = jsonData.map((e) => StdForDriver.fromJson(e)).toList();

        // Remove already ended students
        if (lastEndedChildIndex >= 0 && lastEndedChildIndex < students.length) {
          students = students.sublist(lastEndedChildIndex + 1);
        }

        statusRequest = StatusRequest.success;
      } else {
        statusRequest = StatusRequest.failure;
      }
    } catch (e) {
      statusRequest = StatusRequest.failure;
    }

    update();
  }

  Future<void> endRide({required bool isEvening}) async {
    rideEnded = true;

    for (int i = lastEndedChildIndex + 1; i < students.length; i++) {
      await Future.delayed(const Duration(seconds: 1));
      lastEndedChildIndex = i;

      _myServices.sharedPreferences
          .setInt('lastEndedIndex', lastEndedChildIndex);
    }

    await postEndRide(isEvening: isEvening);
    update();
  }

  Future<void> postEndRide({required bool isEvening}) async {
    if (roundId == null) return;

    try {
      final response = await _childData.postData(
        "2",
        roundId!,
        "0",
        isEvening ? "2" : "1",
      
      );

      if (response['status'] != "Successfull") {
        print("Failed to end ride");
      }
    } catch (e) {
      print("Exception while ending ride: $e");
    }
  }

  /// Remove student at index and persist
  void removeChild(int index) {
    if (index < 0 || index >= students.length) return;

    students.removeAt(index);
    lastEndedChildIndex = index - 1;

    _myServices.sharedPreferences.setInt('lastEndedIndex', lastEndedChildIndex);
    update();
  }

  /// Refresh UI after manual update
  Future<void> refreshChildren() async {
     await fetchStudentList();
    await Future.delayed(const Duration(seconds: 1));
    update();
  }
}
