import 'package:flutter/material.dart';
import 'package:stms_school/core/constant/color.dart';

class Custom extends StatelessWidget {
  final String textbottun;
  final void Function()? onPressed;

  const Custom({super.key, required this.textbottun, this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColor.primaryColor,
          foregroundColor: Colors.black,
          fixedSize: const Size(120, 50), // Set width and height here
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          elevation: 4,
        ),
        onPressed: onPressed,
        child: Text(
          textAlign: TextAlign.center,
          textbottun,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
