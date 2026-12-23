import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _onboardingCompletedKey = 'onboarding_completed';

final onboardingCompletedProvider = FutureProvider<bool>((ref) async {
  final preferences = await SharedPreferences.getInstance();
  return preferences.getBool(_onboardingCompletedKey) ?? false;
});

final onboardingPageProvider = StateProvider.autoDispose<int>((ref) => 0);

Future<void> markOnboardingCompleted() async {
  final preferences = await SharedPreferences.getInstance();
  await preferences.setBool(_onboardingCompletedKey, true);
}
