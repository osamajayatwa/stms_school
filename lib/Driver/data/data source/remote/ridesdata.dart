import 'package:get/get.dart';
import 'package:stms_school/core/class/crud.dart';
import 'package:stms_school/core/services/services.dart';
import 'package:stms_school/linkapi.dart';

class RidesData {
    MyServices myServices = Get.find();

  Crud crud;
  RidesData(this.crud);
  getData(String id, String roundtype, String lang) async {
    var response = await crud.Data(
        AppLink.ridese, {"manager": id, "type": roundtype, "lang": lang});
    return response.fold((l) => 1, (r) => r);
  }

  postData(
      String msg, String roundId, String isActive, String roundType) async {
final token =
        await myServices.secureStorage.read(key: 'access_token') ?? '';
    var response = await crud.postData(AppLink.isactive, {
      "msg_code": msg,
      "round": roundId,
      "is_active": isActive,
      "type": roundType
    },
          headers: {'Authorization': 'Bearer $token'},
);
print("$response");
    return response.fold((l) => 1, (r) => r);
  }
}
