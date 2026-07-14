import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:stms_school/core/constant/color.dart';

class STMSDriverHomeHeaderBar extends StatelessWidget {
  final String title;
  final double height;

  /// ✅ Home: Drawer / باقي الصفحات: Back
  final bool showDrawer;

  /// ✅ إذا بدك تخفي الزر نهائيًا
  final bool showButton;

  /// ✅ actions إضافية (قبل الزر)
  final List<Widget>? actions;

  /// ✅ أيقونة بجانب العنوان
  final IconData? titleIcon;

  /// ✅ لما يكون Back: شو يعمل؟ (افتراضي Get.back)
  final VoidCallback? onBack;

  const STMSDriverHomeHeaderBar({
    super.key,
    required this.title,
    required this.height,
    this.showDrawer = false,
    this.showButton = true,
    this.actions,
    this.titleIcon,
    this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.of(context).padding.top;
    final isAr = Get.locale?.languageCode == 'ar';

    return ClipPath(
      clipper: _SoftWaveClipper(),
      child: Container(
        height: height,
        decoration: const BoxDecoration(color: AppColor.primaryColor),
        child: Stack(
          children: [
            Positioned(
              top: top + 10,
              left: 16,
              right: 16,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  /// ✅ Title block
                  Expanded(
                    child: Row(
                      children: [
                        if (titleIcon != null) ...[
                          Container(
                            padding: const EdgeInsets.all(7),
                            decoration: BoxDecoration(
                              color: AppColor.backgroundcolor.withOpacity(0.2),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              titleIcon,
                              color: Colors.white,
                              size: 28, // أنعم شوي من 32
                            ),
                          ),
                          const SizedBox(width: 12),
                        ],
                        Expanded(
                          child: Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 26,
                              fontWeight: FontWeight.w900,
                            ),
                            textAlign: isAr ? TextAlign.right : TextAlign.left,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(width: 12),

                  /// ✅ Right side: actions + button
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (actions != null) ...actions!,

                      if (showButton)
                        Builder(
                          builder: (ctx) => _CircleIconButton(
                            icon: showDrawer
                                ? Iconsax.menu_1
                                : (isAr
                                    ? Iconsax.arrow_right_2
                                    : Iconsax.arrow_left_2),
                            onTap: () {
                              if (showDrawer) {
                                Scaffold.of(ctx).openEndDrawer();
                              } else {
                                (onBack ?? () => Get.back()).call();
                              }
                            },
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CircleIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _CircleIconButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withOpacity(0.18),
      ),
      child: IconButton(
        onPressed: onTap,
        icon: Icon(icon, color: Colors.white, size: 22),
      ),
    );
  }
}

class _SoftWaveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final p = Path();
    p.lineTo(0, size.height - 55);

    p.cubicTo(
      size.width * 0.25, size.height - 95,
      size.width * 0.55, size.height - 10,
      size.width * 0.75, size.height - 45,
    );

    p.cubicTo(
      size.width * 0.88, size.height - 70,
      size.width * 0.95, size.height - 65,
      size.width, size.height - 55,
    );

    p.lineTo(size.width, 0);
    p.close();
    return p;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}
