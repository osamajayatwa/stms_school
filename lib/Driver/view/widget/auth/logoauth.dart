import 'package:flutter/material.dart';
import 'package:stms_school/core/constant/imageassests.dart';

class LogoAuth extends StatelessWidget {
  const LogoAuth({super.key});

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      ImageAssest.loginlogo,
      height: 225,
    );
  }
}
