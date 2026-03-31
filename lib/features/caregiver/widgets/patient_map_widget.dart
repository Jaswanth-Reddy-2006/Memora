import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'dart:math';
import '../../../core/theme/app_colors.dart';

class PatientMapWidget extends StatefulWidget {
  final double lat;
  final double lng;
  final String patientName;

  const PatientMapWidget({
    super.key, 
    required this.lat, 
    required this.lng, 
    this.patientName = 'Patient'
  });

  @override
  State<PatientMapWidget> createState() => _PatientMapWidgetState();
}

class _PatientMapWidgetState extends State<PatientMapWidget> {
  GoogleMapController? _controller;
  LatLng? _caregiverPos;

  @override
  void initState() {
    super.initState();
    _getCurrentLocation();
  }

  Future<void> _getCurrentLocation() async {
    try {
      final permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.always || permission == LocationPermission.whileInUse) {
        final pos = await Geolocator.getCurrentPosition();
        if (mounted) {
          setState(() {
            _caregiverPos = LatLng(pos.latitude, pos.longitude);
          });
          _fitBounds();
        }
      }
    } catch (e) {
      debugPrint('Error getting caregiver location: $e');
    }
  }

  void _fitBounds() {
    if (_controller == null || _caregiverPos == null) return;
    
    final patientPos = LatLng(widget.lat, widget.lng);
    final bounds = LatLngBounds(
      southwest: LatLng(
        min(patientPos.latitude, _caregiverPos!.latitude),
        min(patientPos.longitude, _caregiverPos!.longitude),
      ),
      northeast: LatLng(
        max(patientPos.latitude, _caregiverPos!.latitude),
        max(patientPos.longitude, _caregiverPos!.longitude),
      ),
    );

    _controller!.animateCamera(CameraUpdate.newLatLngBounds(bounds, 50));
  }

  @override
  Widget build(BuildContext context) {
    final LatLng position = LatLng(widget.lat, widget.lng);

    return Container(
      height: 250,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.1)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          GoogleMap(
            initialCameraPosition: CameraPosition(
              target: position,
              zoom: 15,
            ),
            markers: {
              Marker(
                markerId: const MarkerId('patient_loc'),
                position: position,
                infoWindow: InfoWindow(title: widget.patientName),
                icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueOrange),
              ),
              if (_caregiverPos != null)
                Marker(
                  markerId: const MarkerId('caregiver_loc'),
                  position: _caregiverPos!,
                  infoWindow: const InfoWindow(title: 'You'),
                  icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
                ),
            },
            onMapCreated: (controller) {
              _controller = controller;
              if (_caregiverPos != null) _fitBounds();
            },
            zoomControlsEnabled: false,
            myLocationButtonEnabled: false,
            mapToolbarEnabled: false,
          ),
          
          // Overlay info
          Positioned(
            top: 12,
            right: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(50),
                boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 4)],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.gps_fixed_rounded, size: 14, color: AppColors.success),
                  const SizedBox(width: 6),
                  Text(
                    _caregiverPos == null ? 'Live Monitoring' : 'Dual Tracking Active',
                    style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
