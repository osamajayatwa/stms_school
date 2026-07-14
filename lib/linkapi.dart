class AppLink {
  static const String server =
      "https://oracleapex.com/ords/mohammad99/TrackingApp";
// ================================= Auth ========================== //
  static const String logindata = "$server/ManagerLogin";
//================================ admin ======================//
  static const String adminlogin = "$server/SchoolLogin";
  static const String adminhomepagerides = "$server/GetRoundsForSchools";
  static const String ridesmorning = "$server/GetRoundsForSchools";
  static const String ridesevening = "$server/GetRoundsForSchools";
  static const String trackingpage = "$server/TrackBus";
  static const String chart = "$server/CostChart";
  static const String token = "$server/UpdateToken";
  static const String status = "$server/PushNotification";

  static const String childstatus = "$server/ABSENCE_OR_NOT";
// ================================= ForgetPassword ========================== //
// Home
  static const String stdfordriver = "$server/StdForManager";
  static const String shocoollocation = "$server/GetSchoolLoc";

  static const String homepage = "$server/GetRoundsForManager";
  static const String ridesm = "$server/GetRoundsForManager";
  static const String isactive = "$server/Active/InActiveRound";
  static const String ridese = "$server/GetRoundsForManager";
  static const String parenthome = "$server/ParentHome";
  static const String trackbus = "$server/TrackBusForDriver";
  static const String logoutdata = "$server/ManagerLogout";
  static const String notification = "$server/NOTES";
}
