import 'package:flutter/material.dart';
import 'package:stms_school/core/constant/color.dart';

class AdminCustomTitleHome extends StatelessWidget {
  final String title;
  const AdminCustomTitleHome({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 15),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 20,
          color: AppColor.primaryColor,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
