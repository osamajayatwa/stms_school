import 'package:stms_school/core/class/crud.dart';
import 'package:stms_school/linkapi.dart';

class Locationdata {
  Crud crud;
  Locationdata(this.crud);

  getlocation(String roundid, String time) async {
    var response = await crud.getData(AppLink.trackingpage, {
      'roundId': roundid,
      'time': time,
    });
    print("object$roundid");
    print("object$time");

    print("Getlocation Response: $response");
    return response.fold((l) => 1, (r) => r);
  }
}
