import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:stms_school/School/view/screen/drawer/drawer.dart';
import 'package:stms_school/core/constant/color.dart';
import 'package:stms_school/core/constant/imageassests.dart';
import 'package:stms_school/core/constant/routes.dart';

class ContactUsAdmin extends StatefulWidget {
  const ContactUsAdmin({super.key});

  @override
  _ContactUsAdminState createState() => _ContactUsAdminState();
}

class _ContactUsAdminState extends State<ContactUsAdmin> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _messageController = TextEditingController();

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('105'.tr)),
      );
      // Clear the form after submission
      _nameController.clear();
      _emailController.clear();
      _messageController.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    final heightSize = MediaQuery.of(context).size.height;
    final widthSize = MediaQuery.of(context).size.width;

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(heightSize * 0.1),
        child: AppBar(
          backgroundColor: AppColor.primaryColor.withOpacity(0.1),
          automaticallyImplyLeading: false,
          title: Row(
            children: [
              SizedBox(width: widthSize * 0.01),
              InkWell(
                onTap: () {
                  Get.toNamed(AppRoute.adminhomepage);
                },
                child: Image.asset(
                  width: widthSize * 0.14,
                  height: heightSize * 0.07,
                  ImageAssest.logo,
                  fit: BoxFit.fill,
                ),
              ),
              SizedBox(width: widthSize * 0.05),
              Text(
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColor.primaryColor, fontSize: 16),
                "S  B  T  S",
              ),
            ],
          ),
          actions: [
            Builder(
              builder: (BuildContext context) {
                return Padding(
                  padding: const EdgeInsets.only(right: 10.0),
                  child: IconButton(
                    color: AppColor.primaryColor,
                    icon: Icon(
                      Icons.menu,
                      size: 35,
                    ),
                    onPressed: () {
                      Scaffold.of(context).openEndDrawer();
                    },
                  ),
                );
              },
            ),
          ],
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "53".tr,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppColor.primaryColor,
                  ),
                ),
                SizedBox(height: 20),
                TextFormField(
                  controller: _nameController,
                  decoration: InputDecoration(
                    labelText: '51'.tr,
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20)),
                    labelStyle: TextStyle(color: AppColor.primaryColor),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20),
                      borderSide: BorderSide(color: AppColor.primaryColor),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return '52'.tr;
                    }
                    return null;
                  },
                ),
                SizedBox(height: 16),
                TextFormField(
                  controller: _emailController,
                  decoration: InputDecoration(
                    labelText: '18'.tr, //email
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20)),
                    labelStyle: TextStyle(color: AppColor.primaryColor),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20),
                      borderSide: BorderSide(color: AppColor.primaryColor),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your email';
                    }
                    if (!RegExp(r'^[a-zA-Z0-9]+@[a-zA-Z0-9]+\.[a-zA-Z]+')
                        .hasMatch(value)) {
                      return 'Please enter a valid email address';
                    }
                    return null;
                  },
                ),
                SizedBox(height: 16),
                TextFormField(
                  controller: _messageController,
                  maxLines: 5,
                  decoration: InputDecoration(
                    labelText: '55'.tr, //Your Message
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20)),
                    labelStyle: TextStyle(color: AppColor.primaryColor),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20),
                      borderSide: BorderSide(color: AppColor.primaryColor),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return '56'.tr; //Please enter your message
                    }
                    return null;
                  },
                ),
                SizedBox(height: 20),
                ElevatedButton(
                  onPressed: _submitForm,
                  child: Text(
                    '57'.tr, //Send Message
                    style: TextStyle(color: AppColor.backgroundcolor),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColor.primaryColor,
                    padding: EdgeInsets.symmetric(horizontal: 40, vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      endDrawer: Drawer(
        child: CustomDrawer(),
      ),
    );
  }
}
