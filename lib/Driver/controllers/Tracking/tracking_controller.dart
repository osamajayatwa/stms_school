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

abstract class TrackingController extends GetxController
    with WidgetsBindingObserver {}

class TrackingControllerImp extends TrackingController
    with WidgetsBindingObserver {
  // ---------------- MAP ----------------
  final Completer<GoogleMapController> mapController = Completer();
  GoogleMapController? gmc;
  RxBool mapLoaded = false.obs;

  CameraPosition? cameraPosition;

  // ---------------- SERVICES ----------------
  late final Trackbusdata trackbusdata;
  final MyServices myServices = Get.find();

  // ---------------- FIREBASE ----------------
  final DatabaseReference _databaseRef = FirebaseDatabase.instanceFor(
    app: Firebase.app(),
    databaseURL:
        'https://school-transportation-1f99f-default-rtdb.europe-west1.firebasedatabase.app/',
  ).ref();

  // ---------------- STATE ----------------
  late StatusRequest statusRequest = StatusRequest.success;

  // ---------------- ICON / MARKERS ----------------
  BitmapDescriptor? busIcon;
  final Set<Polyline> polylineset = {};
  final Set<Marker> markers = {};

  // ---------------- ROUTE ----------------
  List<LatLng> polylineCoordinates = [];
  double? destLat;
  double? destLong;

  double? currentLat;
  double? currentLong;

  // ---------------- TRACKING ----------------
  StreamSubscription<Position>? positionStream;

  LatLng? _lastSentLatLng;
  DateTime? _lastSentAt;

  // Throttle sending + heavy computations
  static const Duration _minSendInterval = Duration(seconds: 2);
  static const double _minSendDistanceMeters = 10.0;

  DateTime? _lastEtaApiCallAt;
  static const Duration _etaApiInterval = Duration(seconds: 20);

  // ---------------- UI INFO ----------------
  final RxString eta = 'Calculating'.tr.obs;
  final RxString distance = 'Km'.tr.obs;

  // speed store (realistic)
  double speedMs = 0.0;
  double speedKmh = 0.0;

  // ---------------- ARGS ----------------
  String? id; // student/record id
  String? roundId; // round id for RTDB path
  String currentLang = Get.locale?.languageCode ?? 'en';

  // ---------------- GOOGLE ----------------
  final String googleAPIKey = dotenv.env['GOOGLE_API_KEY'] ?? '';
  final String directionsBaseUrl =
      'https://maps.googleapis.com/maps/api/directions/json?';

  // ---------------- TAP / ARRIVAL ----------------
  RxInt tapCount = 0.obs;
  DateTime? _lastTapTime;
  final Duration _tapTimeout = const Duration(seconds: 3);

  @override
  void onInit() async {
    WidgetsBinding.instance.addObserver(this);
    super.onInit();

    // توقعك للأرجومنتس: [0]=id, [4]=roundId
    id = Get.arguments[0]?.toString();
    roundId = Get.arguments[4]?.toString();

    trackbusdata = Trackbusdata(Get.find());

    await Future.wait([
      fetchDestinationCoordinates(id ?? ''),
      loadCustomBusIcon(),
    ]).catchError((_) {});

    await getCurrentLocation();
    update();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      updatePolyline(); // once at start
    });

    // ✅ Start tracking
    startBackgroundTracking();
  }

  // ✅ لا توقف التتبع فقط لأن التطبيق صار paused إذا هدفك تتبع بالخلفية
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // تجنب تكرار stream
      if (positionStream == null) {
        startBackgroundTracking();
      }
    }
  }

  // ------------------------------------------------------------
  // TAP ACTION (fix bug)
  // ------------------------------------------------------------
  void handleTap() {
    final now = DateTime.now();

    if (_lastTapTime != null && now.difference(_lastTapTime!) < _tapTimeout) {
      tapCount.value++;
    } else {
      tapCount.value = 1;
    }

    _lastTapTime = now;

    if (tapCount.value >= 5) {
      // مثال: إذا وصل، ابعت status arrived (اختياري)
      if (hasArrived()) {
        postStatusHasArrived();
      }
      tapCount.value = 0;
    }
  }

  // ------------------------------------------------------------
  // LOCATION STREAM
  // ------------------------------------------------------------
  void startBackgroundTracking() {
    stopTracking(); // ✅ مهم لمنع stream مزدوج

    final settings = Platform.isAndroid
        ? AndroidSettings(
            accuracy: LocationAccuracy.bestForNavigation,
            distanceFilter: _minSendDistanceMeters.toInt(),
            foregroundNotificationConfig: ForegroundNotificationConfig(
              notificationTitle: "Driver Tracking".tr,
              notificationText: "Active location tracking".tr,
              notificationIcon: const AndroidResource(name: 'ic_notification'),
            ),
          )
        : AppleSettings(
            accuracy: LocationAccuracy.bestForNavigation,
            distanceFilter: _minSendDistanceMeters.toInt(),
          );

    positionStream = Geolocator.getPositionStream(locationSettings: settings)
        .listen(
      (Position position) async {
        // تحديث سريع للقيم
        currentLat = position.latitude;
        currentLong = position.longitude;

        // speed realistic
        speedMs = position.speed;
        speedKmh = (speedMs * 3.6);

        updateMarkerPosition(currentLat!, currentLong!);

        // ✅ إرسال للفايربيس مع throttle حقيقي
        await sendLocationToFirebase(position);

        // ✅ ETA: لا تنادي API كل مرة (مكلف)
        await safeCalculateETA(position);

        // تحديث distance للـ UI
        updateDistance();

        // Polyline: فقط لو انحرف كثير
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
      },
      onError: (e) {
        debugPrint('Position stream error: $e');
      },
    );
  }

  void stopTracking() {
    positionStream?.cancel();
    positionStream = null;
  }

  // ------------------------------------------------------------
  // SEND TO FIREBASE (realistic + fixed eta + timestampMs)
  // ------------------------------------------------------------
  Future<void> sendLocationToFirebase(Position position) async {
    if (roundId == null || roundId!.trim().isEmpty) return;

    final now = DateTime.now();
    final currentLatLng = LatLng(position.latitude, position.longitude);

    // distance gate
    if (_lastSentLatLng != null) {
      final d = Geolocator.distanceBetween(
        _lastSentLatLng!.latitude,
        _lastSentLatLng!.longitude,
        currentLatLng.latitude,
        currentLatLng.longitude,
      );
      if (d < _minSendDistanceMeters) return;
    }

    // time gate
    if (_lastSentAt != null &&
        now.difference(_lastSentAt!) < _minSendInterval) {
      return;
    }

    _lastSentLatLng = currentLatLng;
    _lastSentAt = now;

    final locationData = <String, dynamic>{
      'lat': position.latitude,
      'lng': position.longitude,

      // ✅ store both units
      'speedMs': position.speed,
      'speedKmh': (position.speed * 3.6),

      // ✅ eta text only (fix)
      'eta': eta.value,

      'formatted_time': DateFormat('M/d/yyyy h:mm a').format(now),

      // ✅ best practice
      'timestampMs': now.millisecondsSinceEpoch,
      // optional ISO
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
  Future<void> safeCalculateETA(Position position) async {
    if (destLat == null || destLong == null) return;

    // throttle API calls
    final now = DateTime.now();
    if (_lastEtaApiCallAt != null &&
        now.difference(_lastEtaApiCallAt!) < _etaApiInterval) {
      // fallback calculation (cheap)
      calculateETAOffline(position);
      return;
    }

    try {
      _lastEtaApiCallAt = now;
      await calculateETAFromAPI(
        position.latitude,
        position.longitude,
        destLat!,
        destLong!,
      );
    } catch (_) {
      calculateETAOffline(position);
    }
  }

  Future<void> calculateETAFromAPI(
      double originLat, double originLng, double dLat, double dLng) async {
    if (googleAPIKey.isEmpty) {
      eta.value = '...';
      return;
    }

    final url = Uri.parse(
      'https://maps.googleapis.com/maps/api/directions/json'
      '?origin=$originLat,$originLng'
      '&destination=$dLat,$dLng'
      '&mode=driving'
      '&key=$googleAPIKey',
    );

    final response = await http.get(url);

    if (response.statusCode != 200) {
      eta.value = '...';
      update(['eta']);
      return;
    }

    final data = jsonDecode(response.body);
    if (data['status'] != 'OK') {
      eta.value = '...';
      update(['eta']);
      return;
    }

    final leg = data['routes'][0]['legs'][0];
    eta.value = (leg['duration']['text'] ?? '...').toString();
    distance.value = (leg['distance']['text'] ?? '').toString();

    update(['eta']);
  }

  // ✅ Offline ETA (cheap & realistic)
  void calculateETAOffline(Position position) {
    if (destLat == null ||
        destLong == null ||
        currentLat == null ||
        currentLong == null) return;

    if (hasArrived()) {
      eta.value = 'Arrived'.tr;
      update(['eta']);
      return;
    }

    // Use current speed; if 0 use a safe default city speed 25 km/h
    double kmh = speedKmh;
    if (kmh <= 1) kmh = 25;

    final meters = Geolocator.distanceBetween(
        currentLat!, currentLong!, destLat!, destLong!);
    final hours = (meters / 1000) / kmh;
    final minutes = (hours * 60).ceil().clamp(1, 999);

    eta.value = '$minutes ${'min'.tr}';
    update(['eta']);
  }

  // ------------------------------------------------------------
  // DISTANCE
  // ------------------------------------------------------------
  void updateDistance() {
    if (currentLat == null ||
        currentLong == null ||
        destLat == null ||
        destLong == null) {
      distance.value = '';
      return;
    }

    final meters = Geolocator.distanceBetween(
        currentLat!, currentLong!, destLat!, destLong!);
    distance.value = formatDistance(meters);
  }

  String formatDistance(double meters) {
    if (meters < 1000) return '${meters.round()} ${'m'.tr}';
    return '${(meters / 1000).toStringAsFixed(1)} ${'km'.tr}';
  }

  bool hasArrived() {
    if (currentLat == null ||
        currentLong == null ||
        destLat == null ||
        destLong == null) return false;
    final d = Geolocator.distanceBetween(
        currentLat!, currentLong!, destLat!, destLong!);
    return d <= 200;
  }

  // ------------------------------------------------------------
  // POLYLINE (keep, but call less)
  // ------------------------------------------------------------
  Future<void> updatePolyline() async {
    if (currentLat == null ||
        currentLong == null ||
        destLat == null ||
        destLong == null) return;
    if (googleAPIKey.isEmpty) return;

    try {
      final response = await http.get(
        Uri.parse(
          '${directionsBaseUrl}origin=$currentLat,$currentLong'
          '&destination=$destLat,$destLong'
          '&mode=driving'
          '&key=$googleAPIKey',
        ),
      );

      if (response.statusCode != 200) return;

      final data = jsonDecode(response.body);
      if (data['status'] != 'OK') return;

      final encoded = data['routes'][0]['overview_polyline']['points'];
      polylineCoordinates = PolylineDecoder.decodePolyline(encoded);

      polylineset
        ..clear()
        ..add(
          Polyline(
            polylineId: const PolylineId('route'),
            color: Colors.blue,
            width: 5,
            points: polylineCoordinates,
          ),
        );

      update();
    } catch (_) {
      // fallback direct line
      polylineset
        ..clear()
        ..add(
          Polyline(
            polylineId: const PolylineId('route'),
            points: [
              LatLng(currentLat!, currentLong!),
              LatLng(destLat!, destLong!)
            ],
            color: Colors.blue,
            width: 5,
          ),
        );
      update();
    }
  }

  // ------------------------------------------------------------
  // MARKERS
  // ------------------------------------------------------------
  void updateMarkerPosition(double latitude, double longitude) {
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
    if (destLat == null || destLong == null) return;

    markers.removeWhere((m) => m.markerId.value == "destination");
    markers.add(
      Marker(
        markerId: const MarkerId("destination"),
        position: LatLng(destLat!, destLong!),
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
    const int targetWidth = 200;
    const int targetHeight = 200;

    try {
      final ByteData data = await rootBundle.load(iconPath);
      final Uint8List bytes = data.buffer.asUint8List();

      final Uint8List optimized = await FlutterImageCompress.compressWithList(
        bytes,
        minWidth: targetWidth,
        minHeight: targetHeight,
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
  // DESTINATION FROM API
  // ------------------------------------------------------------
  Future<void> fetchDestinationCoordinates(String id) async {
    if (id.trim().isEmpty) return;

    final response = await trackbusdata.getData(id);
    if (response == null ||
        response['items'] == null ||
        response['items'].isEmpty) return;

    final item = response['items'][0];
    destLat = (item['lat'] as num?)?.toDouble();
    destLong = (item['lng'] as num?)?.toDouble();

    _updateDestinationMarker();
    update();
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

    final position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );

    currentLat = position.latitude;
    currentLong = position.longitude;

    cameraPosition = CameraPosition(
      target: LatLng(currentLat!, currentLong!),
      zoom: 16.5,
    );

    updateMarkerPosition(currentLat!, currentLong!);

    update();

    if (mapController.isCompleted) {
      final gm = await mapController.future;
      await gm.animateCamera(
        CameraUpdate.newCameraPosition(cameraPosition!),
      );
    }

    updatePolyline();
  }

  // ------------------------------------------------------------
  // GOOGLE MAPS LAUNCH
  // ------------------------------------------------------------
  void launchGoogleMaps() async {
    if (destLat == null || destLong == null) {
      Get.snackbar(
        'Error'.tr,
        'Location not available'.tr,
        backgroundColor: AppColor.backgroundcolor,
      );
      return;
    }

    final url =
        'https://www.google.com/maps/search/?api=1&query=$destLat,$destLong';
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
  // STATUS POSTS (unchanged)
  // ------------------------------------------------------------
  Future<void> postStatusHasArrived() async =>
      trackbusdata.postStatus(id ?? '', "1", currentLang);
  Future<void> postStatusHasArrivedHome() async =>
      trackbusdata.postStatus(id ?? '', "3", currentLang);
  Future<void> postStatusStudentInTheBus() async =>
      trackbusdata.postStatus(id ?? '', "2", currentLang);

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    stopTracking();
    super.onClose();
  }
}
