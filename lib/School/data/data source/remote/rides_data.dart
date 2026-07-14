import 'package:stms_school/core/class/crud.dart';
import 'package:stms_school/linkapi.dart';

class AdminRidesData {
  Crud crud;
  AdminRidesData(this.crud);
  getData(String round, String idschool, String branch, String lang) async {
    var response = await crud.getData(AppLink.ridesevening,
        {"type": round, "school": idschool, "branch": branch, "lang": lang});
    return response.fold((l) => 1, (r) => r);
  }
}
