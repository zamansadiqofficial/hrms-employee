import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:geolocator/geolocator.dart';
import '../../profile/provider/profile_provider.dart';
import '../provider/attendance_provider.dart';

class ClockInAreaState {
  final bool isLoadingLocation;
  final String? locationError;
  final double? currentLat;
  final double? currentLng;
  final bool isInsideGeofence;

  const ClockInAreaState({
    this.isLoadingLocation = true,
    this.locationError,
    this.currentLat,
    this.currentLng,
    this.isInsideGeofence = true,
  });

  ClockInAreaState copyWith({
    bool? isLoadingLocation,
    String? locationError,
    double? currentLat,
    double? currentLng,
    bool? isInsideGeofence,
  }) {
    return ClockInAreaState(
      isLoadingLocation: isLoadingLocation ?? this.isLoadingLocation,
      locationError: locationError,
      currentLat: currentLat ?? this.currentLat,
      currentLng: currentLng ?? this.currentLng,
      isInsideGeofence: isInsideGeofence ?? this.isInsideGeofence,
    );
  }
}

class ClockInAreaNotifier extends StateNotifier<ClockInAreaState> {
  final Ref _ref;

  ClockInAreaNotifier(this._ref) : super(const ClockInAreaState()) {
    init();
  }

  void init() {
    if (_ref.read(profileProvider).profile == null) {
      _ref.read(profileProvider.notifier).fetchProfile();
    }
    resolveLocation();
  }

  Future<void> resolveLocation() async {
    state = state.copyWith(isLoadingLocation: true, locationError: null);

    try {
      var permission = await Geolocator.checkPermission();
      if (!mounted) return; // <-- Check mounted after await

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (!mounted) return; // <-- Check mounted after await
      }

      if (permission == LocationPermission.deniedForever ||
          permission == LocationPermission.denied) {
        if (!mounted) return;
        state = state.copyWith(
          isLoadingLocation: false,
          locationError: 'Location permission denied',
        );
        return;
      }

      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!mounted) return; // <-- Check mounted after await

      if (!serviceEnabled) {
        state = state.copyWith(
          isLoadingLocation: false,
          locationError: 'Location services are off',
        );
        return;
      }

      final position = await Geolocator.getCurrentPosition();
      if (!mounted) return; // <-- Check mounted after await

      final office = await _ref
          .read(attendanceProvider.notifier)
          .fetchOfficeLocation();
      if (!mounted) return; // <-- Check mounted after await

      bool inside = true;
      if (office != null && office.lat != null && office.lng != null) {
        final distance = Geolocator.distanceBetween(
          position.latitude,
          position.longitude,
          office.lat!,
          office.lng!,
        );
        inside = distance <= office.radiusMeters;
      }

      state = state.copyWith(
        currentLat: position.latitude,
        currentLng: position.longitude,
        isInsideGeofence: inside,
        isLoadingLocation: false,
      );
    } catch (e) {
      if (!mounted) return; // <-- Prevent setting error state if disposed
      state = state.copyWith(
        isLoadingLocation: false,
        locationError: 'Could not get your location',
      );
    }
  }
}

final clockInAreaProvider =
    StateNotifierProvider.autoDispose<ClockInAreaNotifier, ClockInAreaState>(
      (ref) => ClockInAreaNotifier(ref),
    );
