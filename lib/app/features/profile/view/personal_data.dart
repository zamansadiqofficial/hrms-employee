// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:image_picker/image_picker.dart';
import 'package:csc_picker/csc_picker.dart';
import '../models/profile_model.dart';
import '../provider/profile_provider.dart';

final personalDataFormProvider = StateProvider.autoDispose<PersonalDataForm>(
  (ref) => const PersonalDataForm(),
);

class PersonalDataForm {
  const PersonalDataForm({
    this.country,
    this.state,
    this.city,
    this.dateOfBirth,
  });

  final String? country;
  final String? state;
  final String? city;
  final DateTime? dateOfBirth;
}

class PersonalDetailScreen extends ConsumerStatefulWidget {
  const PersonalDetailScreen({super.key});

  @override
  ConsumerState<PersonalDetailScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<PersonalDetailScreen> {
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _fullAddressController = TextEditingController();
  bool _initialized = false;

  Color get _purple => const Color(0xFF6C5DD3);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(profileProvider.notifier).fetchProfile();
    });
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _fullAddressController.dispose();
    super.dispose();
  }

  void _hydrateIfNeeded(MyProfile profile) {
    if (_initialized) return;
    _initialized = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _firstNameController.text = profile.firstName;
      _lastNameController.text = profile.lastName;
      _fullAddressController.text = profile.address ?? '';
      ref.read(personalDataFormProvider.notifier).state = PersonalDataForm(
        country: profile.country,
        state: profile.state,
        city: profile.city,
        dateOfBirth: profile.dateOfBirth == null
            ? null
            : DateTime.tryParse(profile.dateOfBirth!),
      );
    });
  }

  // FIXED: Proper File Byte Extraction & Clean Ext Normalization
  Future<void> _pickAvatar({
    ImageSource? source,
    int imageQuality = 80,
    double maxWidth = 1000,
    double maxHeight = 1000,
  }) async {
    // 1. If source isn't passed directly, ask the user (Camera vs Gallery)
    final ImageSource? selectedSource = source ?? await _showImageSourceSheet();
    if (selectedSource == null) return;

    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: selectedSource,
        imageQuality: imageQuality,
        maxWidth: maxWidth,
        maxHeight: maxHeight,
      );

      if (picked == null) return;

      final bytes = await picked.readAsBytes();
      if (bytes.isEmpty) {
        _showSnackBar('Failed to read image data.', isError: true);
        return;
      }

      // Extract & normalize extension
      String ext = picked.path.contains('.')
          ? picked.path.split('.').last.toLowerCase()
          : 'jpeg';
      if (ext == 'jpg') ext = 'jpeg';

      // Upload via Riverpod provider
      final error = await ref
          .read(profileProvider.notifier)
          .uploadAvatar(bytes, ext);

      if (!mounted) return;

      if (error != null) {
        _showSnackBar(error, isError: true);
      } else {
        _showSnackBar('Photo updated successfully!');
      }
    } catch (e) {
      _showSnackBar('Error picking image: ${e.toString()}', isError: true);
    }
  }

  /// Bottom Sheet for selecting Camera or Gallery
  Future<ImageSource?> _showImageSourceSheet() {
    return showModalBottomSheet<ImageSource>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.photo_library_outlined),
                title: const Text('Choose from Gallery'),
                onTap: () => Navigator.of(context).pop(ImageSource.gallery),
              ),
              ListTile(
                leading: const Icon(Icons.camera_alt_outlined),
                title: const Text('Take a Photo'),
                onTap: () => Navigator.of(context).pop(ImageSource.camera),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Helper method to avoid boilerplate SnackBar code
  void _showSnackBar(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.redAccent : null,
      ),
    );
  }

  Future<void> _pickDateOfBirth() async {
    final dateOfBirth = ref.read(personalDataFormProvider).dateOfBirth;
    final picked = await showDatePicker(
      context: context,
      initialDate: dateOfBirth ?? DateTime(2000, 1, 1),
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      final form = ref.read(personalDataFormProvider);
      ref.read(personalDataFormProvider.notifier).state = PersonalDataForm(
        country: form.country,
        state: form.state,
        city: form.city,
        dateOfBirth: picked,
      );
    }
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'Select date of birth';
    const months = [
      '',
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return '${date.day} ${months[date.month]} ${date.year}';
  }

  Future<void> _handleUpdateTap() async {
    final confirmed = await _showConfirmSheet();
    if (confirmed != true || !mounted) return;

    final form = ref.read(personalDataFormProvider);
    final fullName = MyProfile.toFullName(
      _firstNameController.text,
      _lastNameController.text,
    );
    final error = await ref
        .read(profileProvider.notifier)
        .updateProfile(
          fullName: fullName,
          address: _fullAddressController.text.trim(),
          dateOfBirth: form.dateOfBirth?.toIso8601String().substring(0, 10),
          country: form.country,
          state1: form.state,
          city: form.city,
        );

    if (!mounted) return;
    if (error != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error)));
      return;
    }
    _showSuccessSheet();
  }

  Future<bool?> _showConfirmSheet() {
    return showModalBottomSheet<bool>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 32, 24, 32),
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.topCenter,
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 20),
                Text(
                  'Update Profile',
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                Text(
                  'Are you sure you want to update your profile? This will help us improve your experience and provide personalized features.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: FilledButton(
                    style: FilledButton.styleFrom(backgroundColor: _purple),
                    onPressed: () => Navigator.of(context).pop(true),
                    child: const Text('Yes, Update Profile'),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(false),
                    child: const Text('No, Let me check'),
                  ),
                ),
              ],
            ),

            Positioned(
              top: -70,
              child: Container(
                width: 74,
                height: 74,
                decoration: BoxDecoration(
                  color: _purple,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: const Icon(Icons.person, color: Colors.white, size: 30),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showSuccessSheet() {
    return showModalBottomSheet<void>(
      context: context,
      isDismissible: false,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 32, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: _purple,
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Icon(Icons.person, color: Colors.white, size: 30),
            ),
            const SizedBox(height: 20),
            Text(
              'Profile Updated!',
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text(
              "Your profile has been successfully updated. We're excited to see you take this step!",
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: FilledButton(
                style: FilledButton.styleFrom(backgroundColor: _purple),
                onPressed: () {
                  Navigator.of(context).pop();
                  Navigator.of(context).pop();
                },
                child: const Text('View My Profile'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(profileProvider);
    final form = ref.watch(personalDataFormProvider);
    final profile = state.profile;

    if (profile == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    _hydrateIfNeeded(profile);

    return Scaffold(
      appBar: AppBar(title: const Text('Personal Data')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
        children: [
          Text(
            'My Personal Data',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          Text(
            'Details about my personal data',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),

          // ---- Avatar Frame ----
          Center(
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 110,
                  height: 110,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    color: Theme.of(
                      context,
                    ).colorScheme.primaryContainer.withOpacity(0.3),
                    image:
                        profile.avatarUrl != null &&
                            profile.avatarUrl!.isNotEmpty
                        ? DecorationImage(
                            // Added CacheBusting key query to break NetworkImage caching on update
                            image: NetworkImage(
                              '${profile.avatarUrl}?v=${profile.avatarUrl.hashCode}',
                            ),
                            fit: BoxFit.cover,
                          )
                        : null,
                  ),
                  child: profile.avatarUrl == null || profile.avatarUrl!.isEmpty
                      ? Icon(Icons.person_outline, size: 48, color: _purple)
                      : null,
                ),
                Positioned(
                  top: -6,
                  right: -6,
                  child: GestureDetector(
                    onTap: state.isUploadingAvatar ? null : _pickAvatar,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: _purple,
                        shape: BoxShape.circle,
                      ),
                      child: state.isUploadingAvatar
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(
                              Icons.refresh,
                              size: 20,
                              color: Colors.white,
                            ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Center(
            child: Text(
              'Upload Photo',
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Text(
                'Format should be in .jpeg .png at least 800x800px and less than 5MB',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),

          _FieldLabel('First Name'),
          TextField(
            controller: _firstNameController,
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.person_outline),
            ),
          ),
          const SizedBox(height: 14),
          _FieldLabel('Last Name'),
          TextField(
            controller: _lastNameController,
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.person_outline),
            ),
          ),
          const SizedBox(height: 14),
          _FieldLabel('Date of Birth'),
          _PickerField(
            icon: Icons.calendar_today_outlined,
            purple: _purple,
            value: _formatDate(form.dateOfBirth),
            onTap: _pickDateOfBirth,
          ),
          const SizedBox(height: 14),
          _FieldLabel('Position'),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            decoration: BoxDecoration(
              border: Border.all(
                color: Theme.of(context).colorScheme.outlineVariant,
              ),
              borderRadius: BorderRadius.circular(12),
              color: Theme.of(context).colorScheme.surfaceContainerLowest,
            ),
            child: Row(
              children: [
                Icon(Icons.badge_outlined, size: 18, color: _purple),
                const SizedBox(width: 10),
                Text(profile.designation ?? 'Not set'),
              ],
            ),
          ),
          const SizedBox(height: 14),
          _FieldLabel('Skills'),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            decoration: BoxDecoration(
              border: Border.all(
                color: Theme.of(context).colorScheme.outlineVariant,
              ),
              borderRadius: BorderRadius.circular(12),
              color: Theme.of(context).colorScheme.surfaceContainerLowest,
            ),
            child: Row(
              children: [
                Icon(Icons.badge_outlined, size: 18, color: _purple),
                const SizedBox(width: 10),
                Text(profile.techSkills.first),
              ],
            ),
          ),
          const SizedBox(height: 14),
          _FieldLabel('Experience'),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            decoration: BoxDecoration(
              border: Border.all(
                color: Theme.of(context).colorScheme.outlineVariant,
              ),
              borderRadius: BorderRadius.circular(12),
              color: Theme.of(context).colorScheme.surfaceContainerLowest,
            ),
            child: Row(
              children: [
                Icon(Icons.badge_outlined, size: 18, color: _purple),
                const SizedBox(width: 10),
                Text(profile.experienceYears.toString()),
              ],
            ),
          ),

          const SizedBox(height: 28),
          Text(
            'Address',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          Text(
            'Your current domicile',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),

          _FieldLabel('Location'),
          CSCPicker(
            layout: Layout.vertical,
            currentCountry: form.country,
            currentState: form.state,
            currentCity: form.city,
            onCountryChanged: (value) {
              ref
                  .read(personalDataFormProvider.notifier)
                  .state = PersonalDataForm(
                country: value,
                dateOfBirth: form.dateOfBirth,
              );
            },
            onStateChanged: (value) {
              ref
                  .read(personalDataFormProvider.notifier)
                  .state = PersonalDataForm(
                country: form.country,
                state: value,
                dateOfBirth: form.dateOfBirth,
              );
            },
            onCityChanged: (value) {
              ref
                  .read(personalDataFormProvider.notifier)
                  .state = PersonalDataForm(
                country: form.country,
                state: form.state,
                city: value,
                dateOfBirth: form.dateOfBirth,
              );
            },
            dropdownDecoration: BoxDecoration(
              border: Border.all(
                color: Theme.of(context).colorScheme.outlineVariant,
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            disabledDropdownDecoration: BoxDecoration(
              border: Border.all(
                color: Theme.of(
                  context,
                ).colorScheme.outlineVariant.withOpacity(0.5),
              ),
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          const SizedBox(height: 14),
          _FieldLabel('Full Address'),
          TextField(
            controller: _fullAddressController,
            maxLines: 3,
            decoration: const InputDecoration(),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        color: Colors.white, // Match your screen background
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        child: SafeArea(
          child: SizedBox(
            width: double.infinity,
            height: 52,
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: _purple,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(26),
                ),
              ),
              onPressed: state.isSaving ? null : _handleUpdateTap,
              child: state.isSaving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text('Update', style: TextStyle(fontSize: 16)),
            ),
          ),
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

class _PickerField extends StatelessWidget {
  const _PickerField({
    required this.icon,
    required this.purple,
    required this.value,
    required this.onTap,
  });
  final IconData icon;
  final Color purple;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          border: Border.all(
            color: Theme.of(context).colorScheme.outlineVariant,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(icon, color: purple, size: 18),
            const SizedBox(width: 10),
            Expanded(child: Text(value)),
            Icon(
              Icons.keyboard_arrow_down,
              color: Theme.of(context).colorScheme.outline,
            ),
          ],
        ),
      ),
    );
  }
}
