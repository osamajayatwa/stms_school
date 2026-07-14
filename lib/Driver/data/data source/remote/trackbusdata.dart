import 'package:stms_school/core/class/crud.dart';
import 'package:stms_school/linkapi.dart';

class Trackbusdata {
  Crud crud;
  Trackbusdata(this.crud);
//   postdata(String roundid, String lng, String lat, String time) async {
//     var response = await crud.postData(AppLink.trackbus, {
//       "roundId": roundid,
//       "lng": lng,
//       "lat": lat,
//       "time": time,
//     });
//     print("controller============$response");
//     print("controller============$roundid");
//     print("controller============$lng");
//     print("controller============$lat");
//     print("controller============$time");
//     response.fold(
//       (l) {
//         print('Server failure: ${l.toString()}');
//         return 1;
//       },
//       (r) {
//         print('Response from server: $r');
//         return r;
//       },
//     );
//   }

  getData(String id) async {
    var response = await crud.getData(AppLink.parenthome, {"std_id": id});
    print("===========$response");
    print("===========$id");

    return response.fold((l) => 1, (r) => r);
  }

  getschoolData(String id) async {
    var response = await crud.getData(AppLink.shocoollocation, {"branch": id});
    print("===========$response");
    print("===========$id");

    return response.fold((l) => 1, (r) => r);
  }

  postStatus(String id, String msg, String lang) async {
    var response = await crud.postData(
        AppLink.status, {"std_id": id, "MessageCode": msg, "lang": lang});
    print("===========$response");
    print("===========$id");

    return response.fold((l) => 1, (r) => r);
  }
}
