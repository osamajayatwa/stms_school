import 'package:stms_school/core/class/crud.dart';
import 'package:stms_school/linkapi.dart';

class AdminHomeData {
  Crud crud;
  AdminHomeData(this.crud);

  goToRidesMorning(String round, String idschool) async {
    var response = await crud.getData(
        AppLink.adminhomepagerides, {"type": round, "school": idschool});
    print(
      "object==========$response",
    );
    print(
      "object=========$round",
    );
    print(
      "object=$idschool",
    );

    return response.fold((l) => l, (r) => r);
  }
}
