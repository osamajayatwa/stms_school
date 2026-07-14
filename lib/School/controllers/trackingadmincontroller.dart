import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:stms_school/core/class/statusrequest.dart';
import 'package:stms_school/core/constant/imageassests.dart';

class AdminTrackingController extends GetxController {
  final FirebaseDatabase _database = FirebaseDatabase.instanceFor(
    databaseURL:
        'https://school-transportation-1f99f-default-rtdb.europe-west1.firebasedatabase.app',
    app: Firebase.app(),
  );

  final Completer<GoogleMapController> mapControllerCompleter = Completer();
  GoogleMapController? mapController;

  StatusRequest statusRequest = StatusRequest.loading;

  BitmapDescriptor? _busIcon;
  StreamSubscription<DatabaseEvent>? _dataSubscription;

  String lastUpdateTime = '';
  double currentSpeed = 0.0;
  String eta = 'Calculating...';
  String? roundName;
  String? roundId;

  LatLng? destination;
  Set<Marker> _markers = {};
  Set<Polyline> polylines = {};
  final List<LatLng> _routePoints = [];
  MapType currentMapType = MapType.normal;
  CameraPosition? currentCameraPosition;

  static const LatLng defaultLocation = LatLng(31.9544, 35.9106);
  static const double defaultZoom = 15.0;

  Set<Marker> get markers => _markers;

  @override
  void onInit() {
    super.onInit();
    _initializeTracking();
  }

  @override
  void onClose() {
    _dataSubscription?.cancel();
    mapController?.dispose();
    super.onClose();
  }

  Future<void> _initializeTracking() async {
    try {
      final args = Get.arguments;
      roundName = args['roundname'] ?? '';
      roundId = args['roundId']?.toString();

      if (roundId == null) throw Exception('No roundId provided');

      if (args.containsKey('destLat') && args.containsKey('destLng')) {
        destination = LatLng(
          (args['destLat'] as num).toDouble(),
          (args['destLng'] as num).toDouble(),
        );
      }

      await _loadCustomBusIcon();
      _setupRealtimeUpdates();

      currentCameraPosition = CameraPosition(
        target: defaultLocation,
        zoom: defaultZoom,
      );

      statusRequest = StatusRequest.success;
    } catch (e) {
      _handleError(e);
    }
    update();
  }

  Future<void> _loadCustomBusIcon() async {
    try {
      final data = await rootBundle.load(ImageAssest.busicon);
      final bytes = data.buffer.asUint8List();
      final compressed = await FlutterImageCompress.compressWithList(
        bytes,
        minWidth: 125,
        minHeight: 125,
        quality: 100,
        format: CompressFormat.png,
      );
      _busIcon = BitmapDescriptor.fromBytes(compressed);
    } catch (_) {
      _busIcon = BitmapDescriptor.defaultMarkerWithHue(
        BitmapDescriptor.hueBlue,
      );
    }
  }

  void _setupRealtimeUpdates() {
    _dataSubscription = _database.ref('drivers/$roundId').onValue.listen((
      event,
    ) {
      final snapshot = event.snapshot;
      if (snapshot.value != null) {
        final data = snapshot.value as Map<dynamic, dynamic>;
        final locations = data['locations'] as Map<dynamic, dynamic>?;
        if (locations != null) {
          final latest = _getLatestLocationEntry(locations);
          if (latest != null) _processLocationUpdate(latest.value);
        }
      }
    }, onError: _handleError);
  }

  MapEntry<dynamic, dynamic>? _getLatestLocationEntry(
    Map<dynamic, dynamic> locations,
  ) {
    if (locations.isEmpty) return null;
    final entries = locations.entries.toList()
      ..sort((a, b) => b.key.compareTo(a.key));
    return entries.first;
  }

  void _processLocationUpdate(Map<dynamic, dynamic> locationData) {
    final lat = (locationData['lat'] as num).toDouble();
    final lng = (locationData['lng'] as num).toDouble();
    final speed = (locationData['speed'] as num).toDouble();
    final etaUpdate = locationData['eta']?.toString() ?? 'Calculating...';
    final timestamp = DateTime.tryParse(locationData['timestamp'].toString());

    if (timestamp == null) return;

    final newPosition = LatLng(lat, lng);
    if (_routePoints.isEmpty ||
        Geolocator.distanceBetween(
              _routePoints.last.latitude,
              _routePoints.last.longitude,
              lat,
              lng,
            ) >
            10) {
      _routePoints.add(newPosition);
    }

    currentSpeed = speed;
    eta = etaUpdate;
    lastUpdateTime = DateFormat('MMM d, h:mm a').format(timestamp);

    currentCameraPosition = CameraPosition(
      target: newPosition,
      zoom: defaultZoom,
    );
    _updateMarkers(newPosition);
    _moveCamera(newPosition);
    update();
  }

  void _updateMarkers(LatLng position) {
    _markers = {
      Marker(
        markerId: const MarkerId('bus'),
        position: position,
        icon: _busIcon ?? BitmapDescriptor.defaultMarker,
        infoWindow: InfoWindow(
          title: roundName ?? 'School Bus',
          snippet:
              'Speed: ${currentSpeed.toStringAsFixed(1)} m/s\nETA: $eta\nUpdated: $lastUpdateTime',
        ),
      ),
    };
  }

  void _moveCamera(LatLng target) {
    mapController?.animateCamera(CameraUpdate.newLatLng(target));
  }

  void onMapCreated(GoogleMapController controller) {
    if (!mapControllerCompleter.isCompleted) {
      mapControllerCompleter.complete(controller);
    }
    mapController = controller;
  }

  void centerMap() {
    if (currentCameraPosition != null) {
      mapController?.animateCamera(
        CameraUpdate.newCameraPosition(currentCameraPosition!),
      );
    }
  }

  void zoomIn() => mapController?.animateCamera(CameraUpdate.zoomIn());
  void zoomOut() => mapController?.animateCamera(CameraUpdate.zoomOut());

  void toggleMapType() {
    currentMapType =
        currentMapType == MapType.normal ? MapType.satellite : MapType.normal;
    update();
  }

  void retry() => _initializeTracking();

  void _handleError(dynamic error) {
    debugPrint('Tracking error: \$error');
    statusRequest = StatusRequest.failure;
    update();
  }
}
