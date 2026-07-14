import 'dart:typed_data';
import 'dart:ui';

import 'package:google_maps_flutter/google_maps_flutter.dart';

class BusMarker {
  final LatLng position;
  final Uint8List? icon;

  BusMarker(this.position, {this.icon});

  Marker toMarker() => Marker(
        markerId: const MarkerId('current'),
        position: position,
        icon: icon != null
            ? BitmapDescriptor.fromBytes(icon!)
            : BitmapDescriptor.defaultMarker,
        anchor: const Offset(0.5, 0.5),
      );
}
