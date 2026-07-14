import 'package:flutter/material.dart';
import 'package:stms_school/core/constant/color.dart';

class SettingsAppBar extends StatelessWidget {
  final String title;
  final Widget icon;
  const SettingsAppBar({super.key, required this.title, required this.icon});

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;

    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      toolbarHeight: screenHeight * 0.09,
      automaticallyImplyLeading: false,
      flexibleSpace: Column(
        children: [
          Container(
            height: screenHeight * 0.13,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            decoration: BoxDecoration(color: AppColor.primaryColor),
          ),
        ],
      ),
      title: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                decoration: BoxDecoration(
                  color: AppColor.backgroundcolor.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: IconButton(
                  icon: icon,
                  onPressed: () {},
                  color: AppColor.backgroundcolor,
                ),
              ),
              SizedBox(width: 20),
              Text(
                textAlign: TextAlign.center,
                title,
                style: TextStyle(
                  fontSize: screenHeight * 0.02,
                  fontWeight: FontWeight.w800,
                  color: AppColor.backgroundcolor,
                  letterSpacing: 0.8,
                  shadows: [
                    Shadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 6,
                      offset: const Offset(2, 2),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
