// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import 'package:glassmorphism_ui/glassmorphism_ui.dart';
import 'package:stms_school/core/constant/color.dart';
import 'package:stms_school/core/constant/routes.dart';
import 'package:stms_school/core/localization/changelocal.dart';
import 'package:stms_school/core/services/services.dart';

class Language extends GetView<LocaleController> {
  const Language({super.key});

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;
    final isPortrait =
        MediaQuery.orientationOf(context) == Orientation.portrait;

    return Scaffold(
      body: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColor.primaryColor,
                  AppColor.primaryColor,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
          Center(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return GlassContainer(
                  height: isPortrait ? screenHeight * 0.7 : screenHeight * 0.9,
                  width: screenWidth * 0.9,
                  blur: 10,
                  color: Colors.white.withOpacity(0.15),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppColor.seconedcolor,
                      AppColor.seconedcolor,
                      AppColor.primaryColor.withOpacity(0.1),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(30),
                  shadowStrength: 8,
                  shadowColor: Colors.white.withOpacity(0.2),
                  child: SingleChildScrollView(
                    padding: EdgeInsets.all(screenWidth * 0.05),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(height: screenHeight * 0.04),
                        _buildTitle(context, screenWidth),
                        SizedBox(height: screenHeight * 0.04),
                        _buildLanguageOptions(context, screenWidth),
                        SizedBox(height: screenHeight * 0.03),
                        _buildContinueButton(context, screenWidth),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTitle(BuildContext context, double screenWidth) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.translate_rounded,
            color: Colors.white, size: screenWidth * 0.08),
        SizedBox(width: screenWidth * 0.04),
        Flexible(
          child: Text(
            "Choose Language".tr,
            style: TextStyle(
              fontSize: screenWidth * 0.06,
              fontWeight: FontWeight.w700,
              color: Colors.white,
              letterSpacing: 1.1,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ],
    ).animate().fadeIn(delay: 100.ms).slideY(begin: -0.1);
  }

  Widget _buildLanguageOptions(BuildContext context, double screenWidth) {
    return Column(
      children: [
        _buildLanguageOption(
          context,
          langCode: "en",
          label: "English",
          flag: "🇬🇧",
          description: "International English",
        ).animate().fadeIn(delay: 200.ms).slideX(begin: 0.2),
        SizedBox(height: screenWidth * 0.05),
        _buildLanguageOption(
          context,
          langCode: "ar",
          label: "العربية",
          flag: "🇸🇦",
          description: "اللغة العربية",
          isRTL: true,
        ).animate().fadeIn(delay: 300.ms).slideX(begin: -0.2),
      ],
    );
  }

  Widget _buildContinueButton(BuildContext context, double screenWidth) {
    MyServices myServices = Get.find();
    final screenHeight = MediaQuery.of(context).size.height;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: ElevatedButton(
        onPressed: () {
          Get.toNamed(AppRoute.splash);
          myServices.sharedPreferences
              .setString("lang", controller.activeLang.value);
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColor.seconedcolor.withOpacity(0.8),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(color: Colors.white.withOpacity(0.1)),
          ),
          padding: EdgeInsets.symmetric(
            horizontal: screenWidth * 0.11,
            vertical: screenHeight * 0.02,
          ),
        ),
        child: Text(
          "Continue".tr,
          style: TextStyle(
            color: AppColor.primaryColor,
            fontSize: screenWidth * 0.04,
            fontWeight: FontWeight.w600,
          ),
        ),
      ).animate().fadeIn(delay: 400.ms),
    );
  }

  Widget _buildLanguageOption(
    BuildContext context, {
    required String langCode,
    required String label,
    required String flag,
    required String description,
    bool isRTL = false,
  }) {
    final textScale = MediaQuery.textScaleFactorOf(context);
    final screenWidth = MediaQuery.of(context).size.width;

    return Obx(() => AnimatedContainer(
          duration: NumDurationExtensions(300).milliseconds,
          curve: Curves.easeInOut,
          decoration: BoxDecoration(
            color: controller.activeLang == langCode
                ? Colors.white.withOpacity(0.15)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: controller.activeLang == langCode
                  ? Colors.white.withOpacity(0.4)
                  : Colors.transparent,
              width: 1.5,
            ),
          ),
          child: ListTile(
            onTap: () => controller.changeLang(langCode),
            leading: Text(flag, style: TextStyle(fontSize: screenWidth * 0.08)),
            title: Text(label,
                style: TextStyle(
                  fontSize: 16 * textScale,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
                textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr),
            subtitle: Text(description,
                style: TextStyle(
                  color: Colors.white.withOpacity(0.8),
                  fontSize: 14 * textScale,
                ),
                textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr),
            trailing: controller.activeLang == langCode
                ? Icon(Icons.check_circle_rounded,
                    color: Colors.white.withOpacity(0.8))
                : null,
            contentPadding: EdgeInsets.symmetric(
              horizontal: screenWidth * 0.04,
              vertical: screenWidth * 0.02,
            ),
            minVerticalPadding: 0,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            tileColor: Colors.transparent,
          ),
        ));
  }
}
