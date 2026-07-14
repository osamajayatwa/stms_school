
import 'package:get/get_navigation/src/routes/get_route.dart';
import 'package:stms_school/Driver/view/screen/Auth/login.dart';
import 'package:stms_school/Driver/view/screen/Tracking/tracking_to_school.dart';
import 'package:stms_school/Driver/view/screen/drawer/Contact_us.dart';
import 'package:stms_school/Driver/view/screen/drawer/Terms.dart';
import 'package:stms_school/Driver/view/screen/drawer/about_us.dart';
import 'package:stms_school/Driver/view/screen/home/home_screen.dart';
import 'package:stms_school/Driver/view/screen/rides&student/list_child_of_the_ride.dart';
import 'package:stms_school/Driver/view/widget/home/listdriverrideshome.dart';
import 'package:stms_school/Driver/view/screen/notification.dart';
import 'package:stms_school/Driver/view/screen/profile.dart';
import 'package:stms_school/Driver/view/screen/rides&student/list_rounds.dart';
import 'package:stms_school/Driver/view/screen/Tracking/tracking.dart';
import 'package:stms_school/School/view/screen/Adminprofile.dart';
import 'package:stms_school/School/view/screen/Auth/login.dart';
import 'package:stms_school/School/view/screen/drawer/Contact_us.dart';
import 'package:stms_school/School/view/screen/drawer/Terms.dart';
import 'package:stms_school/School/view/screen/drawer/about_us.dart';
import 'package:stms_school/School/view/screen/home/home_screen.dart';
import 'package:stms_school/School/view/screen/notification.dart';
import 'package:stms_school/School/view/screen/trackingadmin.dart';
import 'package:stms_school/School/view/widget/home/listridesadminhome.dart';
import 'package:stms_school/School/view/screen/Rounds/list_rides.dart';

import 'package:stms_school/core/constant/routes.dart';
import 'package:stms_school/core/mymiddleware/middleware.dart';
import 'package:stms_school/splashscreens/language.dart';
import 'package:stms_school/splashscreens/splash.dart';

List<GetPage<dynamic>>? routes = [
  GetPage(
      name: "/", page: () => const Language(), middlewares: [MyMiddleware()]),
  //Driver
  GetPage(name: AppRoute.login, page: () => const Login()),
  GetPage(name: AppRoute.notification, page: () => const NotificationView()),
  GetPage(name: AppRoute.contact_us, page: () => const ContactUs()),
  GetPage(name: AppRoute.about_us, page: () => const AboutUs()),
  GetPage(name: AppRoute.terms, page: () => const TermsPage()),
  GetPage(name: AppRoute.profile, page: () => const Profile()),
  GetPage(name: AppRoute.homepage, page: () => const HomeScreen()),
  GetPage(name: AppRoute.tracking, page: () => const Tracking()),
  GetPage(
      name: AppRoute.trackingtoschool, page: () => const TrackingToSchool()),

  GetPage(name: AppRoute.driverrides, page: () => ListDriverRides()),
  GetPage(name: AppRoute.ridesdriver, page: () => const ListDriverRidesHome()),
  GetPage(
      name: AppRoute.listchildrenoftheride,
      page: () => const ListStudentOfTheRounde()),
  //ADMIN
  GetPage(name: AppRoute.adminlogin, page: () => const AdminLogin()),
  GetPage(name: AppRoute.adminprofile, page: () => const AdminProfile()),

  GetPage(name: AppRoute.adminrides, page: () => ListRides()),
  GetPage(
      name: AppRoute.adminnotification,
      page: () => const AdminNotificationView()),
  GetPage(name: AppRoute.ridesadmin, page: () => const ListAdminRidesHome()),
  GetPage(name: AppRoute.adminhomepage, page: () => const AdminHomeScreen()),
  GetPage(name: AppRoute.trackingdetails, page: () => const AdminTracking()),
  GetPage(name: AppRoute.adminterm, page: () => const AdminTermsPage()),
  GetPage(name: AppRoute.admincontactus, page: () => const ContactUsAdmin()),
  GetPage(name: AppRoute.adminaboutus, page: () => const AdminAboutUs()),
  //Shared
  GetPage(name: AppRoute.splash, page: () => const SplashScreen()),
];
