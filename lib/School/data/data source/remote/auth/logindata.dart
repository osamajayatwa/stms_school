import 'package:stms_school/core/class/crud.dart';
import 'package:stms_school/linkapi.dart';

class AdminLoginData {
  Crud crud;
  AdminLoginData(this.crud);
  loginpostdata(String username, String password) async {
    var response = await crud.postData(AppLink.adminlogin, {
      "username": username,
      "password": password,
    });
    print("controller=============== $response");
    return response.fold((l) => 1, (r) => r);
  }
}
