
import 'package:flutter_riverpod/legacy.dart';
import 'package:image_picker/image_picker.dart';

class SelfieClockInState {
  final XFile? photo;

  const SelfieClockInState({this.photo});

  SelfieClockInState copyWith({XFile? photo}) {
    return SelfieClockInState(photo: photo ?? this.photo);
  }
}

class SelfieClockInNotifier extends StateNotifier<SelfieClockInState> {
  SelfieClockInNotifier() : super(const SelfieClockInState());

  Future<void> takePhoto() async {
    final picker = ImagePicker();
    // Constrain image size and compression to resolve "request entity too large"
    final photo = await picker.pickImage(
      source: ImageSource.camera,
      preferredCameraDevice: CameraDevice.front,
      imageQuality: 50,
      maxWidth: 800,
      maxHeight: 800,
    );

    if (photo != null && mounted) {
      state = state.copyWith(photo: photo);
    }
  }
}

final selfieClockInProvider = StateNotifierProvider.autoDispose<
    SelfieClockInNotifier, SelfieClockInState>(
  (ref) => SelfieClockInNotifier(),
);