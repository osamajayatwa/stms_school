import 'package:flutter/material.dart';
import 'package:stms_school/core/constant/color.dart';

class CustomContactAppBar extends StatelessWidget {
  final String title;

  const CustomContactAppBar({
    super.key,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return AppBar(
      automaticallyImplyLeading: true,
      centerTitle: true,
      iconTheme: IconThemeData(color: AppColor.backgroundcolor),
      elevation: 0,
      backgroundColor: Colors.transparent,
      flexibleSpace: Container(
        decoration: BoxDecoration(color: AppColor.primaryColor),
      ),
      title: Row(
        children: [
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              fontFamily: 'Roboto', 
            ),
          ),
        ],
      ),
  
    );
  }
}
