 import 'package:stms_school/core/class/crud.dart';
 import 'package:stms_school/linkapi.dart';

 class LoginData {
   Crud crud;
   LoginData(this.crud);

   loginpostdata(String username, String password, String fcmToken) async {
     var response = await crud.postData(AppLink.logindata, {
       "username": username,
       "password": password,
       "token": fcmToken,
     });
     print("controller============$response");
     return response.fold((l) => l, (r) => r);
   }

   updateFcmToken(String table, String manager, String token) async {
     var response = await crud.postData(AppLink.token, {
       "table": table,
       "manager": manager,
       "token": token,
     });
     return response.fold((l) => 1, (r) => r);
   }
 }








// import 'package:stms_school/core/class/crud.dart';
// import 'package:stms_school/linkapi.dart';


// class LoginData {
//   final ApiService apiService;
//   LoginData(this.apiService);

//   /// Login
//   Future<dynamic> loginPostData(String username, String password, String fcmToken) async {
//     final result = await apiService.post(AppLink.logindata, {
//       "username": username,
//       "password": password,
//       "token": fcmToken,
//     });

//     // Fold: Left → Error, Right → Data
//     return result.fold((failure) => failure, (data) => data);
//   }

//   /// Update FCM Token
//   Future<dynamic> updateFcmToken(String table, String manager, String token) async {
//     final result = await apiService.post(AppLink.token, {
//       "table": table,
//       "manager": manager,
//       "token": token,
//     });

//     return result.fold((failure) => 1, (data) => data);
//   }
// }
