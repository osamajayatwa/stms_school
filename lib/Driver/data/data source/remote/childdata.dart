import 'package:stms_school/core/class/crud.dart';
import 'package:stms_school/linkapi.dart';

class ChildsData {
  Crud crud;
  ChildsData(this.crud);
  getData(String id, String roundid, String lang) async {
    var response = await crud.getData(AppLink.stdfordriver,
        {"manager": id, "roundId": roundid, "lang": lang});
    return response.fold((l) => 1, (r) => r);
  }

  postData(
      String msg, String roundId, String isActive, String roundType ,
      // String accessToken
       ) async {
    var response = await crud.postData(AppLink.isactive, {
      "msg_code": msg,
      "round": roundId,
      "is_active": isActive,
      "type": roundType,
     // "access_token":accessToken
    });
    print("===========$response");
    print("===========$roundId");
    print("===========$isActive");

    return response.fold((l) => 1, (r) => r);
  }
}
