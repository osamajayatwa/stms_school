// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:stms_school/School/controllers/Home/home_controller.dart';
import 'package:stms_school/School/view/screen/customappbar.dart';
import 'package:stms_school/core/constant/color.dart';
import 'package:stms_school/core/constant/imageassests.dart';
import 'package:stms_school/core/constant/routes.dart';
import 'package:stms_school/core/functions/translatefatabase.dart';
import 'package:stms_school/core/localization/changelocal.dart';

class AdminSettingsPage extends StatelessWidget {
  const AdminSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final AdminHomeControllerImp homeController =
        Get.put(AdminHomeControllerImp());
    final LocaleController localeController = Get.find<LocaleController>();
    final heightSize = MediaQuery.of(context).size.height;
    final widthSize = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: AppColor.backgroundcolor,
   appBar: PreferredSize(
  preferredSize: Size.fromHeight(heightSize * 0.22), // جرّب 0.15 - 0.18
  child: STMSHomeHeaderBar(
    title: 'Settings'.tr,
    height: heightSize * 0.22,
    showDrawer: false, // ✅ هنا Back
    showButton: false,
    titleIcon: Iconsax.setting_2,
    onBack: () => Get.back(), // اختياري
    actions: [
      // إذا بدك actions قبل زر الرجوع
      // IconButton(
      //   onPressed: () {},
      //   icon: const Icon(Iconsax.notification, color: Colors.white),
      // ),
    ],
  ),
),
      body: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.all(20),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                _buildProfileSection(homeController, context),
                const SizedBox(height: 28),
                _buildSectionHeader("Account Settings".tr),
                _buildSettingItem(
                  context,
                  icon: Icons.person_outline_rounded,
                  title: "View Profile".tr,
                  onTap: () => Get.toNamed(AppRoute.adminprofile),
                ),
                const SizedBox(height: 24),

                _buildSectionHeader("App Preferences".tr),
                _buildSettingItem(
                  context,
                  icon: Icons.language_rounded,
                  title: "Change Language".tr,
                  onTap: () => _showLanguageDialog(localeController),
                ),
                // _buildThemeSwitchItem(context, localeController),
                const SizedBox(height: 24),
                _buildSectionHeader("Help & Support".tr),
                _buildSettingItem(
                  context,
                  icon: Icons.description_rounded,
                  title: "Terms Of Services".tr,
                  onTap: () => Get.toNamed(AppRoute.adminterm),
                ),
                const SizedBox(height: 20),

                _buildSettingItem(
                  context,
                  icon: Icons.info_rounded,
                  title: "About Us".tr,
                  onTap: () => Get.toNamed(AppRoute.adminaboutus),
                  showDivider: false,
                ),
                const SizedBox(height: 20),
                 _buildSettingItem(
                  context,
                      icon: Icons.logout,
                  title: "Logout".tr,
                  onTap: () => homeController.logout(),
                ),
               
                 Padding(
              padding: EdgeInsets.all(widthSize * 0.05),
              child: Column(
                children: [
                  SizedBox(height: heightSize * 0.015),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Iconsax.code, size: 14, color: Colors.grey),
                      SizedBox(width: widthSize * 0.02),
                      Text(
                        "${"App Version".tr} 1.0.0",
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 12,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  // Widget _buildThemeSwitchItem(
  //   BuildContext context,
  //   LocaleController localeController,
  // ) {
  //   final theme = Theme.of(context);
  //   final isDark = theme.brightness == Brightness.dark;

  //   return Column(
  //     children: [
  //       Container(
  //         decoration: BoxDecoration(
  //           color: isDark
  //               ? Colors.grey.shade800.withOpacity(0.3)
  //               : Colors.grey.shade50,
  //           borderRadius: BorderRadius.circular(12),
  //         ),
  //         child: Material(
  //           color: Colors.transparent,
  //           child: Padding(
  //             padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
  //             child: Row(
  //               children: [
  //                 Container(
  //                   padding: const EdgeInsets.all(6),
  //                   decoration: BoxDecoration(
  //                     color: AppColor.primaryColor.withOpacity(0.1),
  //                     shape: BoxShape.circle,
  //                   ),
  //                   child: Icon(
  //                     Icons.brightness_4_rounded,
  //                     size: 22,
  //                     color: AppColor.primaryColor,
  //                   ),
  //                 ),
  //                 const SizedBox(width: 16),
  //                 Expanded(
  //                   child: Text(
  //                     "Theme".tr,
  //                     style: theme.textTheme.bodyMedium?.copyWith(
  //                       fontWeight: FontWeight.w500,
  //                     ),
  //                   ),
  //                 ),
  //                 GetBuilder<LocaleController>(
  //                   builder: (controller) {
  //                     return DropdownButton<ThemeMode>(
  //                       value: controller.themeMode,
  //                       underline: const SizedBox(),
  //                       icon: const Icon(Icons.chevron_right_rounded),
  //                       style: theme.textTheme.bodyMedium,
  //                       dropdownColor:
  //                           isDark ? Colors.grey.shade800 : Colors.grey.shade50,
  //                       borderRadius: BorderRadius.circular(12),
  //                       onChanged: (ThemeMode? newValue) {
  //                         if (newValue != null) {
  //                           controller.changeTheme(newValue);
  //                         }
  //                       },
  //                       items: [
  //                         DropdownMenuItem(
  //                           value: ThemeMode.system,
  //                           child: Text("System Default".tr),
  //                         ),
  //                         DropdownMenuItem(
  //                           value: ThemeMode.light,
  //                           child: Text("Light".tr),
  //                         ),
  //                         DropdownMenuItem(
  //                           value: ThemeMode.dark,
  //                           child: Text("Dark".tr),
  //                         ),
  //                       ],
  //                     );
  //                   },
  //                 ),
  //               ],
  //             ),
  //           ),
  //         ),
  //       ),
  //       const SizedBox(height: 8),
  //       Divider(
  //         height: 1,
  //         thickness: 1,
  //         color: theme.dividerColor.withOpacity(0.1),
  //       ),
  //     ],
  //   );
  // }

  Widget _buildProfileSection(
    AdminHomeControllerImp controller,
    BuildContext context,
  ) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: isDark
            ? Colors.grey.shade800.withOpacity(0.4)
            : AppColor.primaryColor.withOpacity(0.08),
        borderRadius: BorderRadius.circular(16),
      ),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: AppColor.primaryColor.withOpacity(0.3),
                width: 2,
              ),
            ),
            child: CircleAvatar(
              radius: 32,
              backgroundColor: AppColor.backgroundcolor,
              backgroundImage: const AssetImage(ImageAssest.avatar),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  translateDatabase(
                        controller.schoolnamear,
                        controller.schoolname,
                      ) ??
                      "Guest".tr,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  "Personal Account".tr,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.textTheme.bodySmall?.color?.withOpacity(0.7),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12, left: 4),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: AppColor.primaryColor.withOpacity(0.9),
        ),
      ),
    );
  }

  Widget _buildSettingItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    bool showDivider = true,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Column(
      children: [
        Container(
          decoration: BoxDecoration(
            color: isDark
                ? Colors.grey.shade800.withOpacity(0.3)
                : AppColor.primaryColor.withOpacity(0.08),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: AppColor.primaryColor.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(icon, size: 22, color: AppColor.primaryColor),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Text(
                        title,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    Icon(
                      Icons.chevron_right_rounded,
                      color: theme.disabledColor,
                      size: 22,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _showLanguageDialog(LocaleController localeController) {
    Get.dialog(
      Dialog(
        backgroundColor: Theme.of(Get.context!).cardColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "Select Language".tr,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 20),
              _buildLanguageOption(
                "English",
                "en",
                localeController,
                Icons.language_rounded,
              ),
              const SizedBox(height: 12),
              _buildLanguageOption(
                "العربية",
                "ar",
                localeController,
                Icons.language_rounded,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLanguageOption(
    String language,
    String langCode,
    LocaleController localeController,
    IconData icon,
  ) {
    final theme = Theme.of(Get.context!);
    final isSelected =
        localeController.myServices.sharedPreferences.getString("lang") ==
            langCode;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          localeController.changeLang(langCode);
          localeController.myServices.sharedPreferences.remove("lang");
          localeController.myServices.sharedPreferences.setString(
            "lang",
            langCode,
          );
          Get.back();
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: isSelected
                ? AppColor.primaryColor.withOpacity(0.1)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            border: isSelected
                ? Border.all(
                    color: AppColor.primaryColor.withOpacity(0.3),
                    width: 1,
                  )
                : null,
          ),
          child: Row(
            children: [
              Icon(
                icon,
                size: 24,
                color: isSelected
                    ? AppColor.primaryColor
                    : theme.textTheme.bodyMedium?.color,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  language,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight:
                        isSelected ? FontWeight.w600 : FontWeight.normal,
                    color: isSelected
                        ? AppColor.primaryColor
                        : theme.textTheme.bodyMedium?.color,
                  ),
                ),
              ),
              if (isSelected)
                Icon(
                  Icons.check_circle_rounded,
                  color: AppColor.primaryColor,
                  size: 22,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
