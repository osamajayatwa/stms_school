import 'package:flutter_polyline_points/flutter_polyline_points.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:stms_school/core/constant/color.dart';
import 'package:stms_school/core/services/websocket_service.dart';

Future<Set<Polyline>> showPolyline(
  double lat,
  double long,
  double destLat,
  double destLong,
  WebSocketService wsService,
) async {
  try {
    if (!wsService.isConnected) {
      throw Exception('WebSocket not connected');
    }
    final response = await wsService.sendRequest('routeRequest', {
      'origin': {'lat': lat, 'lng': long},
      'destination': {'lat': destLat, 'lng': destLong},
      'mode': 'walking',
    });

    final points = response['payload']['polyline']['points'];
    final decodedPoints = PolylinePoints().decodePolyline(points);

    return {
      Polyline(
        polylineId: const PolylineId("route"),
        color: AppColor.primaryColor.withOpacity(0.8),
        points:
            decodedPoints.map((p) => LatLng(p.latitude, p.longitude)).toList(),
        width: 4,
        startCap: Cap.roundCap,
        endCap: Cap.roundCap,
        jointType: JointType.round,
      )
    };
  } catch (e) {
    print("Error fetching polyline: $e");
    Get.snackbar('Error', 'Failed to load route');
    return {};
  }
}
