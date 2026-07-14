// ignore_for_file: body_might_complete_normally_catch_error, deprecated_member_use

import 'dart:async';
import 'dart:convert';
import 'dart:io' show Platform;

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:stms_school/Driver/data/data%20source/remote/trackbusdata.dart';
import 'package:stms_school/core/class/statusrequest.dart';
import 'package:stms_school/core/constant/color.dart';
import 'package:stms_school/core/constant/imageassests.dart';
import 'package:stms_school/core/functions/polyline.dart';
import 'package:stms_school/core/services/services.dart';
import 'package:url_launcher/url_launcher.dart';

abstract class TrackingToSchoolController extends GetxController {}

class TrackingToSchoolControllerImp extends TrackingToSchoolController {
  // ---------------- MAP ----------------
  final Completer<GoogleMapController> mapController = Completer();
  GoogleMapController? gmc;
  CameraPosition? cameraPosition;

  // ---------------- SERVICES ----------------
  final Trackbusdata trackbusdata = Trackbusdata(Get.find());
  final MyServices myServices = Get.find();

  // ---------------- STATE ----------------
  StatusRequest statusRequest = StatusRequest.success;

  // ---------------- UI INFO ----------------
  final RxString eta = 'Calculating'.tr.obs;
  final RxString distance = 'Km'.tr.obs;

  // ---------------- ROUTE ----------------
  Set<Polyline> polylineset = {};
  List<LatLng> polylineCoordinates = [];

  // ---------------- MARKERS ----------------
  final Set<Marker> markers = {};
  BitmapDescriptor? busIcon;

  // ---------------- DEST / CURRENT ----------------
  double? destLat;
  double? destLng;
  double? currentLat;
  double? currentLng;

  // ---------------- SPEED ----------------
  double speedMs = 0.0;
  double speedKmh = 0.0;

  // fallback speed for offline ETA
  double averageSpeedKmh = 25.0;

  // ---------------- Firebase ----------------
  final DatabaseReference _databaseRef = FirebaseDatabase.instanceFor(
    app: Firebase.app(),
    databaseURL:
        'https://school-transportation-1f99f-default-rtdb.europe-west1.firebasedatabase.app/',
  ).ref();

  DateTime? _lastSentTime;
  StreamSubscription<Position>? positionStream;

  // ---------------- GOOGLE ----------------
  final String googleAPIKey = dotenv.env['GOOGLE_API_KEY'] ?? '';
  final String directionsBaseUrl =
      'https://maps.googleapis.com/maps/api/directions/json?';

  // throttle heavy calls
  DateTime? _lastEtaApiCallAt;
  static const Duration _etaApiInterval = Duration(seconds: 20);

  // marker debounce
  DateTime? _lastMarkerUpdate;
  final Duration _markerDebounce = const Duration(seconds: 1);

  // ---------------- ID ----------------
  String? branchId;
  String currentLang = Get.locale?.languageCode ?? 'en';

  @override
  void onInit() async {
    super.onInit();

    branchId = myServices.sharedPreferences.getString("branch_id");

    await Future.wait([
      if (branchId != null) fetchDestinationCoordinates(branchId!),
      loadCustomBusIcon(),
    ]).catchError((_) {});

    await getCurrentLocation();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      updatePolyline();
    });

    startBackgroundTracking();
  }

  // ------------------------------------------------------------
  // LOCATION STREAM
  // ------------------------------------------------------------
  void startBackgroundTracking() {
    // ✅ prevent double stream
    positionStream?.cancel();

    final settings = Platform.isAndroid
        ? AndroidSettings(
            accuracy: LocationAccuracy.bestForNavigation,
            distanceFilter: 10,
            foregroundNotificationConfig: ForegroundNotificationConfig(
              notificationTitle: "Driver Tracking".tr,
              notificationText: "Active location tracking".tr,
              notificationIcon: const AndroidResource(name: 'ic_notification'),
            ),
          )
        : AppleSettings(
            accuracy: LocationAccuracy.bestForNavigation,
            distanceFilter: 10,
          );

    positionStream =
        Geolocator.getPositionStream(locationSettings: settings).listen(
      (Position position) async {
        currentLat = position.latitude;
        currentLng = position.longitude;

        _updateSpeed(position);
        updateDistance();

        await sendLocationToFirebase(position);

        // ✅ ETA throttled + offline fallback
        await safeCalculateETA(
          currentLat: position.latitude,
          currentLng: position.longitude,
          speedMs: position.speed,
        );

        // ✅ polyline refresh only if drift > 50m
        if (polylineCoordinates.isNotEmpty) {
          final lastPoint = polylineCoordinates.last;
          final d = Geolocator.distanceBetween(
            position.latitude,
            position.longitude,
            lastPoint.latitude,
            lastPoint.longitude,
          );
          if (d > 50) {
            updatePolyline();
          }
        }

        updateMarkerPosition(position.latitude, position.longitude);
      },
      onError: (e) => debugPrint('Position stream error: $e'),
    );
  }

  // ------------------------------------------------------------
  // SEND TO FIREBASE (realistic)
  // ------------------------------------------------------------
  Future<void> sendLocationToFirebase(Position position) async {
    final now = DateTime.now();

    // ✅ send every 10 seconds max
    if (_lastSentTime != null &&
        now.difference(_lastSentTime!).inSeconds < 10) {
      return;
    }
    _lastSentTime = now;

    final roundId = Get.arguments[0];

    final locationData = {
      'lat': position.latitude,
      'lng': position.longitude,

      // ✅ store both units
      'speedMs': position.speed,
      'speedKmh': position.speed * 3.6,

      // ✅ correct eta
      'eta': eta.value,

      'formatted_time': DateFormat('M/d/yyyy h:mm a').format(now),

      // ✅ best
      'timestampMs': now.millisecondsSinceEpoch,
      'timestamp': now.toIso8601String(),
    };

    try {
      await _databaseRef
          .child('drivers/$roundId/locations')
          .push()
          .set(locationData);
    } catch (e) {
      debugPrint("Error sending location to Firebase: $e");
    }
  }

  // ------------------------------------------------------------
  // ETA (throttled)
  // ------------------------------------------------------------
  Future<void> safeCalculateETA({
    required double currentLat,
    required double currentLng,
    required double speedMs,
  }) async {
    if (destLat == null || destLng == null) return;

    final now = DateTime.now();
    final canCallApi = _lastEtaApiCallAt == null ||
        now.difference(_lastEtaApiCallAt!) >= _etaApiInterval;

    if (!canCallApi) {
      _calculateETAOffline(
        currentLat: currentLat,
        currentLng: currentLng,
        speedMs: speedMs,
      );
      return;
    }

    try {
      _lastEtaApiCallAt = now;
      await _calculateETAFromAPI(
        originLat: currentLat,
        originLng: currentLng,
        destLat: destLat!,
        destLng: destLng!,
      );
    } catch (_) {
      _calculateETAOffline(
        currentLat: currentLat,
        currentLng: currentLng,
        speedMs: speedMs,
      );
    }
  }

  Future<void> _calculateETAFromAPI({
    required double originLat,
    required double originLng,
    required double destLat,
    required double destLng,
  }) async {
    if (googleAPIKey.isEmpty) {
      _calculateETAOffline(
        currentLat: originLat,
        currentLng: originLng,
        speedMs: speedMs,
      );
      return;
    }

    final url = Uri.parse(
      'https://maps.googleapis.com/maps/api/directions/json'
      '?origin=$originLat,$originLng'
      '&destination=$destLat,$destLng'
      '&mode=driving'
      '&key=$googleAPIKey',
    );

    final response = await http.get(url);
    if (response.statusCode != 200) {
      _calculateETAOffline(
        currentLat: originLat,
        currentLng: originLng,
        speedMs: speedMs,
      );
      return;
    }

    final data = jsonDecode(response.body);
    if (data['status'] != 'OK' || (data['routes'] as List).isEmpty) {
      _calculateETAOffline(
        currentLat: originLat,
        currentLng: originLng,
        speedMs: speedMs,
      );
      return;
    }

    final leg = data['routes'][0]['legs'][0];
    eta.value = (leg['duration']['text'] ?? '...').toString();
    distance.value = (leg['distance']['text'] ?? '').toString();

    update(['eta']);
  }

  // ✅ Offline ETA (no Position creation)
  void _calculateETAOffline({
    required double currentLat,
    required double currentLng,
    required double speedMs,
  }) {
    try {
      if (hasArrived()) {
        eta.value = 'Arrived'.tr;
        update(['eta']);
        return;
      }

      double ms = speedMs;
      if (ms <= 0) ms = averageSpeedKmh / 3.6;
      if (ms <= 0) ms = 7.0;

      final meters = Geolocator.distanceBetween(
        currentLat,
        currentLng,
        destLat!,
        destLng!,
      );

      final minutes = ((meters / ms) / 60).ceil().clamp(1, 999);
      eta.value = '$minutes ${'min'.tr}';
      update(['eta']);
    } catch (_) {}
  }

  // ------------------------------------------------------------
  // DISTANCE
  // ------------------------------------------------------------
  void updateDistance() {
    if (currentLat == null ||
        currentLng == null ||
        destLat == null ||
        destLng == null) {
      distance.value = '';
      return;
    }

    final meters = Geolocator.distanceBetween(
      currentLat!,
      currentLng!,
      destLat!,
      destLng!,
    );

    distance.value = _formatDistance(meters);
  }

  String _formatDistance(double meters) {
    if (meters < 1000) return '${meters.round()} ${'m'.tr}';
    return '${(meters / 1000).toStringAsFixed(1)} ${'km'.tr}';
  }

  // ------------------------------------------------------------
  // POLYLINE
  // ------------------------------------------------------------
  Future<void> updatePolyline() async {
    if (currentLat == null ||
        currentLng == null ||
        destLat == null ||
        destLng == null ||
        googleAPIKey.isEmpty) {
      return;
    }

    try {
      final response = await http.get(
        Uri.parse(
          '${directionsBaseUrl}origin=$currentLat,$currentLng'
          '&destination=$destLat,$destLng'
          '&mode=driving'
          '&key=$googleAPIKey',
        ),
      );

      if (response.statusCode != 200) return;

      final data = jsonDecode(response.body);
      if (data['status'] != 'OK') return;

      final encoded =
          data['routes'][0]['overview_polyline']['points'] as String;
      polylineCoordinates = PolylineDecoder.decodePolyline(encoded);

      polylineset = {
        Polyline(
          polylineId: const PolylineId('route'),
          color: Colors.blue,
          width: 5,
          points: polylineCoordinates,
        ),
      };

      update();
    } catch (_) {
      polylineset = {
        Polyline(
          polylineId: const PolylineId('route'),
          points: [
            LatLng(currentLat!, currentLng!),
            LatLng(destLat!, destLng!),
          ],
          color: Colors.blue,
          width: 5,
        ),
      };
      update();
    }
  }

  // ------------------------------------------------------------
  // MARKERS
  // ------------------------------------------------------------
  void updateMarkerPosition(double latitude, double longitude) {
    final now = DateTime.now();
    if (_lastMarkerUpdate != null &&
        now.difference(_lastMarkerUpdate!) < _markerDebounce) {
      return;
    }
    _lastMarkerUpdate = now;

    markers.removeWhere((m) => m.markerId.value == "current");
    markers.add(
      Marker(
        markerId: const MarkerId("current"),
        position: LatLng(latitude, longitude),
        icon: busIcon ??
            BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
        anchor: const Offset(0.5, 0.5),
      ),
    );

    update();
  }

  void _updateDestinationMarker() {
    if (destLat == null || destLng == null) return;

    markers.removeWhere((m) => m.markerId.value == "destination");
    markers.add(
      Marker(
        markerId: const MarkerId("destination"),
        position: LatLng(destLat!, destLng!),
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
        infoWindow: InfoWindow(
          title: "School Destination".tr,
          snippet: "Your child's school location".tr,
        ),
      ),
    );

    update();
  }

  // ------------------------------------------------------------
  // ICON
  // ------------------------------------------------------------
  Future<void> loadCustomBusIcon() async {
    const String iconPath = ImageAssest.busicon;

    try {
      final ByteData originalData = await rootBundle.load(iconPath);
      final Uint8List originalBytes = originalData.buffer.asUint8List();

      final Uint8List optimized = await FlutterImageCompress.compressWithList(
        originalBytes,
        minWidth: 200,
        minHeight: 200,
        quality: 95,
        format: CompressFormat.png,
      );

      busIcon = BitmapDescriptor.fromBytes(optimized);
    } catch (_) {
      busIcon = BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue);
    }

    update();
  }

  // ------------------------------------------------------------
  // DESTINATION FETCH
  // ------------------------------------------------------------
  Future<void> fetchDestinationCoordinates(String id) async {
    final response = await trackbusdata.getschoolData(id);

    if (response == null || response['items'] == null) return;
    final items = response['items'] as List;
    if (items.isEmpty) return;

    final item = items[0] as Map;

    destLat = (item['lat'] as num?)?.toDouble();
    destLng = (item['lang'] as num?)?.toDouble(); // ⚠️ كما هو عندك

    if (destLat != null && destLng != null) {
      _updateDestinationMarker();
      update();
    }
  }

  // ------------------------------------------------------------
  // CURRENT LOCATION
  // ------------------------------------------------------------
  Future<void> getCurrentLocation() async {
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) return;
    }
    if (permission == LocationPermission.deniedForever) return;

    try {
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      currentLat = position.latitude;
      currentLng = position.longitude;

      cameraPosition = CameraPosition(
        target: LatLng(currentLat!, currentLng!),
        zoom: 16.5,
      );

      updateMarkerPosition(currentLat!, currentLng!);
      updatePolyline();

      if (mapController.isCompleted) {
        final controller = await mapController.future;
        controller.animateCamera(
          CameraUpdate.newCameraPosition(cameraPosition!),
        );
      }
    } catch (_) {}
  }

  // ------------------------------------------------------------
  // MAP LAUNCH
  // ------------------------------------------------------------
  void launchGoogleMaps() async {
    if (destLat == null || destLng == null) {
      Get.snackbar(
        'Error'.tr,
        'Location not available'.tr,
        backgroundColor: AppColor.backgroundcolor,
      );
      return;
    }

    final url =
        'https://www.google.com/maps/search/?api=1&query=$destLat,$destLng';
    try {
      if (await canLaunch(url)) await launch(url);
    } catch (_) {
      Get.snackbar(
        'Error'.tr,
        'Could not open Google Maps'.tr,
        backgroundColor: AppColor.backgroundcolor,
      );
    }
  }

  // ------------------------------------------------------------
  // SPEED
  // ------------------------------------------------------------
  void _updateSpeed(Position position) {
    speedMs = position.speed;
    speedKmh = speedMs * 3.6;

    if (speedKmh >= 5 && speedKmh <= 140) {
      averageSpeedKmh = speedKmh;
    }
  }

  // ------------------------------------------------------------
  // ARRIVAL
  // ------------------------------------------------------------
  bool hasArrived() {
    if (currentLat == null ||
        currentLng == null ||
        destLat == null ||
        destLng == null) {
      return false;
    }
    final d = Geolocator.distanceBetween(
      currentLat!,
      currentLng!,
      destLat!,
      destLng!,
    );
    return d <= 150;
  }

  @override
  void onClose() {
    positionStream?.cancel();
    gmc?.dispose();
    markers.clear();
    polylineset.clear();
    super.onClose();
  }
}
