// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:stms_school/Driver/view/widget/shared/wave_header.dart';
import 'package:stms_school/School/controllers/auth/logincontroller.dart';
import 'package:stms_school/core/class/handilingdataview.dart';
import 'package:stms_school/core/class/statusrequest.dart';
import 'package:stms_school/core/constant/color.dart';
import 'package:stms_school/core/functions/alertexitapp.dart';
import 'package:stms_school/core/functions/validinput.dart';

class AdminLogin extends StatelessWidget {
  const AdminLogin({super.key});

  @override
  Widget build(BuildContext context) {
    Get.put(AdminLoginControllerImp());

    return Scaffold(
      body: GetBuilder<AdminLoginControllerImp>(
        builder: (controller) => HandilingDataRequest(
          statusrequest: controller.statusRequest,
          widget: PopScope(
            canPop: false,
            onPopInvoked: (bool didpop) => alertExitApp(),
            child: SingleChildScrollView(
              child: Column(
                children: [
                  const WaveHeader(), 

                  Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                         const AuthHeader(),

                        const SizedBox(height: 20),
                        LoginForm(controller: controller),
                        const SizedBox(height: 30),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class AuthHeader extends StatelessWidget {
  const AuthHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          'Welcome !'.tr,
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w800,
            color: AppColor.primaryColor,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'Sign in to continue your journey'.tr,
          style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
        ),
      ],
    );
  }
}

class LoginForm extends StatefulWidget {
  final AdminLoginControllerImp controller;

  const LoginForm({super.key, required this.controller});

  @override
  _LoginFormState createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm> {
  final ScrollController _scrollController = ScrollController();
  final FocusNode _usernameFocus = FocusNode();
  final FocusNode _passwordFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    _setupFocusListeners();
  }

  void _setupFocusListeners() {
    _usernameFocus.addListener(() => _scrollToField(200));
    _passwordFocus.addListener(() => _scrollToField(200));
  }

  void _scrollToField(double offset) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollController.animateTo(
        offset,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _usernameFocus.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          controller: _scrollController,
          child: Form(
            key: widget.controller
                .formstate, // Ensure this is initialized in controller
            child: Column(
              children: [
                _buildUsernameField(),
                const SizedBox(height: 20),
                _buildPasswordField(),
                const SizedBox(height: 35),
                _buildLoginButton(),
                const SizedBox(height: 150),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildUsernameField() {
    return GetBuilder<AdminLoginControllerImp>(
      builder: (controller) => CustomTextField(
        controller: controller.username,
        label: 'Username'.tr,
        hint: 'Enter Your Username'.tr,
        icon: Icons.person_outline_rounded,
        validator: (val) => validInput(val!, 3, 100, "username"),
        focusNode: _usernameFocus,
      ),
    );
  }

  Widget _buildPasswordField() {
    return GetBuilder<AdminLoginControllerImp>(
      builder: (controller) => CustomTextField(
        controller: controller.password,
        label: 'Password'.tr,
        hint: 'Enter Your Password'.tr,
        icon: Icons.lock_outline_rounded,
        obscureText: controller.isshowpassword,
        suffixIcon: IconButton(
          icon: Icon(
            controller.isshowpassword
                ? Icons.visibility_off_outlined
                : Icons.visibility_outlined,
            color: Colors.grey.shade600,
          ),
          onPressed: controller.showPassword,
        ),
        validator: (val) => validInput(val!, 1, 20, "password"),
        focusNode: _passwordFocus,
      ),
    );
  }

  Widget _buildLoginButton() {
    return GradientButton(
      text: 'LogIn'.tr,
      onPressed: widget.controller.login,
      isLoading: widget.controller.statusRequest == StatusRequest.loading,
    );
  }
}

class AuthFooter extends StatelessWidget {
  final AdminLoginControllerImp controller;

  const AuthFooter({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          'Or continue with',
          style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
        ),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SocialAuthButton(
              icon: Icons.g_mobiledata_rounded,
              onPressed: () {},
              color: Colors.redAccent,
            ),
            const SizedBox(width: 20),
            SocialAuthButton(
              icon: Icons.apple,
              onPressed: () {},
              color: Colors.black,
            ),
            const SizedBox(width: 20),
            SocialAuthButton(
              icon: Icons.facebook_rounded,
              onPressed: () {},
              color: Colors.blue,
            ),
          ],
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Don\'t have an account? ',
              style: TextStyle(color: Colors.grey.shade600),
            ),
            TextButton(
              onPressed: controller.goToSignUp,
              child: Text(
                'Sign Up',
                style: TextStyle(
                  color: AppColor.primaryColor,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class CustomTextField extends StatelessWidget {
  final TextEditingController? controller;
  final String label;
  final String hint;
  final IconData icon;
  final bool obscureText;
  final Widget? suffixIcon;
  final String? Function(String?)? validator;
  final FocusNode? focusNode;

  const CustomTextField({
    super.key,
    this.controller,
    required this.label,
    required this.hint,
    required this.icon,
    this.obscureText = false,
    this.suffixIcon,
    this.validator,
    this.focusNode,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      focusNode: focusNode, // Add this
      obscureText: obscureText,
      validator: validator,
      style: TextStyle(color: Colors.grey.shade800, fontSize: 16),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        floatingLabelBehavior: FloatingLabelBehavior.auto,
        prefixIcon: Icon(icon, color: Colors.grey.shade600),
        suffixIcon: suffixIcon,
        contentPadding: const EdgeInsets.symmetric(
          vertical: 18,
          horizontal: 20,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(color: AppColor.primaryColor, width: 1.5),
        ),
        filled: true,
        fillColor: AppColor.backgroundcolor,
      ),
    );
  }
}

class GradientButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;

  const GradientButton({
    super.key,
    required this.text,
    this.onPressed,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(15),
        color: AppColor.primaryColor,
        boxShadow: [
          BoxShadow(
            color: AppColor.primaryColor.withOpacity(0.3),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 40),
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
        ),
        child: isLoading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation(Colors.white),
                ),
              )
            : Text(
                text,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                  letterSpacing: 1.1,
                ),
              ),
      ),
    );
  }
}

class SocialAuthButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onPressed;
  final Color color;

  const SocialAuthButton({
    super.key,
    required this.icon,
    required this.onPressed,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        shape: BoxShape.circle,
      ),
      child: IconButton(
        icon: Icon(icon, color: color, size: 28),
        onPressed: onPressed,
        style: IconButton.styleFrom(
          padding: const EdgeInsets.all(14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(50),
            side: BorderSide(color: color.withOpacity(0.2), width: 1),
          ),
        ),
      ),
    );
  }
}
