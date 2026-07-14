import 'package:get/get.dart';
import 'package:stms_school/core/class/crud.dart';
import 'package:stms_school/core/services/services.dart';
import 'package:stms_school/linkapi.dart';

class HomeData {
  MyServices myServices = Get.find();

  Crud crud;
  HomeData(this.crud);
  getData(String id, String roundtype) async {
    var response = await crud.getData(AppLink.homepage, {
      "driver": id,
      "type": roundtype,
    });
    return response.fold((l) => 1, (r) => r);
  }

  deleteFcmToken(String managerId) async {
    final token =
        await myServices.secureStorage.read(key: 'access_token') ?? '';

    var response = await crud.postData(
      AppLink.logoutdata,
      {"manager": managerId},
      headers: {'Authorization': 'Bearer $token'},
    );
    print("$response");
    return response.fold((l) => 1, (r) => r);
  }
}
