import 'package:stms_school/core/class/crud.dart';
import 'package:stms_school/linkapi.dart';

class ChartData {
  Crud crud;
  ChartData(this.crud);
  getData(String school, String branch) async {
    var response = await crud.getData(AppLink.chart, {
      "school": school,
      "branch": branch,
    });
    return response.fold((l) => 1, (r) => r);
  }
}
