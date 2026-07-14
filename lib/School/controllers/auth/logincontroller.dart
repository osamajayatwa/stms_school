import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:stms_school/School/data/data%20source/remote/auth/logindata.dart';
import 'package:stms_school/core/class/statusrequest.dart';
import 'package:stms_school/core/constant/routes.dart';
import 'package:stms_school/core/functions/handilingdata.dart';
import 'package:stms_school/core/services/services.dart';

abstract class AdminLoginController extends GetxController {
  login();
  goToSignUp();
  goToForgetPassword();
}

class AdminLoginControllerImp extends AdminLoginController {
  AdminLoginData loginData = AdminLoginData(Get.find());

  GlobalKey<FormState> formstate = GlobalKey<FormState>();

  late TextEditingController username;
  late TextEditingController password;

  bool isshowpassword = true;
  List data = [];

  MyServices myServices = Get.find();

  StatusRequest statusRequest = StatusRequest.none;

  showPassword() {
    isshowpassword = isshowpassword == true ? false : true;
    update();
  }

  @override
  login() async {
    if (formstate.currentState!.validate()) {
      statusRequest = StatusRequest.loading;
      update();

      try {
        var response = await loginData.loginpostdata(
          username.text,
          password.text,
        );
        print("Controller Response: $response");

        statusRequest = handilingData(response);

        if (statusRequest == StatusRequest.success) {
          if (response['Status'] == 'Successfull') {
            final prefs = myServices.sharedPreferences;

            Future.wait([
              prefs.setString("id_school", response['SCHOOLS_ID'].toString()),
              prefs.setString(
                "BRANCH_NAME_EN",
                response['BRANCH_NAME_EN'].toString(),
              ),
              prefs.setString(
                "SCHOOL_NAME_EN",
                response['SCHOOL_NAME_EN'].toString(),
              ),
              prefs.setString("id_user", response['USER_ID'].toString()),
              prefs.setString("branch_id", response['branch_id'].toString()),
              prefs.setString(
                "nameschool",
                response['FULL_NAME_EN'].toString(),
              ),
              prefs.setString("admin_name", username.text),
            ]);

            String fullNameAr = response['FULL_NAME_AR'].toString();

            prefs.setString("nameschoolar", fullNameAr);
            String branchAr = response['BRANCH_NAME_AR'].toString();

            prefs.setString("BRANCH_NAME_AR", branchAr);
            String schoolNameAr = response['SCHOOL_NAME_AR'].toString();

            prefs.setString("SCHOOL_NAME_AR", schoolNameAr);

            prefs.setString("step", "3");

            Get.offAllNamed(AppRoute.adminhomepage);
          } else {
            Get.defaultDialog(
              title: "Warning",
              middleText: "Email or Password not correct",
            );
          }
        } else {
          throw Exception("Invalid response status");
        }
      } catch (e) {
        print("Login error: $e");
        Get.defaultDialog(
          title: "Error",
          middleText: "An error occurred during login",
        );
        statusRequest = StatusRequest.failure;
      } finally {
        update();
      }
    }
  }

  @override
  goToSignUp() {
    Get.offNamed(AppRoute.adminsignup);
  }

  @override
  void onInit() {
    FirebaseMessaging.instance.getToken().then((value) {
      print(value);
    });
    username = TextEditingController();
    password = TextEditingController();
    super.onInit();
  }

  @override
  void dispose() {
    username.dispose();
    password.dispose();
    super.dispose();
  }

  @override
  goToForgetPassword() {
    Get.toNamed(AppRoute.adminforgetpass);
    update();
  }

  goToPageHome() {
    Get.offNamed(AppRoute.adminhomepage);
    update();
  }
}
