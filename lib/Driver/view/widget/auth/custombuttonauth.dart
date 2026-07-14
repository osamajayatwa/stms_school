import 'package:flutter/material.dart';
import 'package:stms_school/core/constant/color.dart';

class CustomBottunAuth extends StatelessWidget {
  final String text;
  final void Function()? onPressed;
  const CustomBottunAuth({super.key, required this.text, this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 35, left: 8, right: 8),
      child: MaterialButton(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
        padding: const EdgeInsets.symmetric(vertical: 15),
        onPressed: onPressed,
        color: AppColor.primaryColor,
        textColor: Colors.white,
        child: Text(text),
      ),
    );
  }
}
