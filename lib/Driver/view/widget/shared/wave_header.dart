// lib/features/auth/login/widgets/wave_header.dart
import 'package:flutter/material.dart';
import 'package:stms_school/core/constant/color.dart';
import 'package:stms_school/core/constant/imageassests.dart';



class WaveHeader extends StatelessWidget {
  const WaveHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return ClipPath(
      clipper: WaveClipper(),
      child: Container(
        width: double.infinity,
        height: size.height * 0.40,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
          AppColor.primaryColor,
    Color(0xFF6FA8DC),
    AppColor.borderColor,
            ],
          ),
        ),
        child: Center(
          child: Image.asset(
            ImageAssest.logo,
            width: size.width * 0.65,
            height: size.width * 0.65,
            fit: BoxFit.fill,
          ),
        ),
      ),
    );
  }
}

class WaveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.lineTo(0, size.height - 50);
    path.quadraticBezierTo(
      size.width / 4, size.height, size.width / 2, size.height - 40);
    path.quadraticBezierTo(
      size.width * 3 / 4, size.height - 90, size.width, size.height - 20);
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}
