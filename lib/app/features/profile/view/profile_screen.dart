// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../assets/assets_screen.dart';
import '../../auth/provider/auth_provider.dart';
import '../../overtime/view/overtime_screen.dart';
import '../../payslip/view/payslip_screen.dart';
import '../../remote_work/view/remote_work_screen.dart';
import '../provider/profile_provider.dart';
import 'personal_data.dart';

class MyProfileScreen extends ConsumerStatefulWidget {
  const MyProfileScreen({super.key});

  @override
  ConsumerState<MyProfileScreen> createState() => _MyProfileScreenState();
}

class _MyProfileScreenState extends ConsumerState<MyProfileScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (ref.read(profileProvider).profile == null) {
        ref.read(profileProvider.notifier).fetchProfile();
      }
    });
  }

  static const Color _primaryPurple = Color(0xFF6C5CE7);
  static const Color _lightPurple = Color(0xFF8C7CFF);
  static const Color _cardBackground = Color(0xFFF6F7FB);

  @override
  Widget build(BuildContext context) {
    final profileState = ref.watch(profileProvider);
    final profile = profileState.profile;

    return Scaffold(
      backgroundColor: _primaryPurple,
      appBar: AppBar(
        backgroundColor: _primaryPurple,
        elevation: 0,
        centerTitle: true,
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: IconButton(
            style: IconButton.styleFrom(
              backgroundColor: Colors.white,
              shape: const CircleBorder(),
            ),
            icon: const Icon(
              Icons.chevron_left,
              color: _primaryPurple,
              size: 24,
            ),
            onPressed: () => Navigator.of(context).maybePop(),
          ),
        ),
        title: const Text(
          'My Profile',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: profile == null
          ? const Center(child: CircularProgressIndicator(color: Colors.white))
          : SingleChildScrollView(
              child: Column(
                children: [
                  // Top Spacing for AppBar offset
                  const SizedBox(height: 20),

                  // Stack for Header Container and Overlapping Avatar
                  Stack(
                    alignment: Alignment.topCenter,
                    clipBehavior: Clip.none,
                    children: [
                      // 1. White Main Content Box (Rounded Top)
                      Container(
                        margin: const EdgeInsets.only(top: 60),
                        width: double.infinity,
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(28),
                            topRight: Radius.circular(28),
                          ),
                        ),
                        child: Column(
                          children: [
                            // Spacer for Avatar Overlap
                            const SizedBox(height: 60),

                            // Name & Verified Badge
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  profile.fullName,
                                  style: const TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.black87,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                const Icon(
                                  Icons.verified,
                                  color: _primaryPurple,
                                  size: 20,
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),

                            // Role / Designation
                            Text(
                              profile.designation ??
                                  'Junior Full Stack Developer',
                              style: const TextStyle(
                                color: _lightPurple,
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 24),

                            // Contact, Account & Settings Cards
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // CONTACT
                                  const _SectionHeading('CONTACT'),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 8,
                                      horizontal: 12,
                                    ),
                                    decoration: BoxDecoration(
                                      color: _cardBackground,
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    child: Column(
                                      children: [
                                        _InfoTile(
                                          icon: Icons.mail_rounded,
                                          text: profile.email,
                                        ),
                                        _InfoTile(
                                          icon: Icons.phone_rounded,
                                          text: profile.phone ?? '_',
                                        ),
                                        if (profile.address != null)
                                          _InfoTile(
                                            icon: Icons.location_on_rounded,
                                            text: profile.address!,
                                          ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 20),

                                  // ACCOUNT
                                  const _SectionHeading('ACCOUNT'),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 4,
                                      horizontal: 12,
                                    ),
                                    decoration: BoxDecoration(
                                      color: _cardBackground,
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    child: Column(
                                      children: [
                                        _NavRow(
                                          icon: Icons.person_rounded,
                                          label: 'Personal Data',
                                          onTap: () => Navigator.of(context).push(
                                            MaterialPageRoute(
                                              builder: (context) =>
                                                  const PersonalDetailScreen(),
                                            ),
                                          ),
                                        ),
                                        _NavRow(
                                          icon: Icons.folder_rounded,
                                          label: 'Office Assets',
                                          onTap: () =>
                                              Navigator.of(context).push(
                                                MaterialPageRoute(
                                                  builder: (context) =>
                                                      const OfficeAssetsScreen(),
                                                ),
                                              ),
                                        ),
                                        _NavRow(
                                          icon: Icons
                                              .account_balance_wallet_rounded,
                                          label: 'Payroll & Tax',
                                          onTap: () =>
                                              Navigator.of(context).push(
                                                MaterialPageRoute(
                                                  builder: (context) =>
                                                      const PayrollScreen(),
                                                ),
                                              ),
                                        ),
                                        _NavRow(
                                          icon: Icons
                                              .home_work_outlined,
                                          label: 'Remote Work',
                                          onTap: () =>
                                              Navigator.of(context).push(
                                                MaterialPageRoute(
                                                  builder: (context) =>
                                                      const RemoteWorkScreen(),
                                                ),
                                              ),
                                        ),
                                        _NavRow(
                                          icon: Icons.more_time_outlined,
                                          label: 'Overtime & Hours',
                                          onTap: () =>
                                              Navigator.of(context).push(
                                                MaterialPageRoute(
                                                  builder: (context) =>
                                                      const OvertimeScreen(),
                                                ),
                                              ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 20),

                                  // SETTINGS
                                  const _SectionHeading('SETTINGS'),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 4,
                                      horizontal: 12,
                                    ),
                                    decoration: BoxDecoration(
                                      color: _cardBackground,
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    child: Column(
                                      children: [
                                        _NavRow(
                                          icon: Icons.settings_rounded,
                                          label: 'Change Password',
                                          onTap: () =>
                                              ScaffoldMessenger.of(
                                                context,
                                              ).showSnackBar(
                                                const SnackBar(
                                                  content: Text(
                                                    'Password change coming soon',
                                                  ),
                                                ),
                                              ),
                                        ),
                                        _NavRow(
                                          icon: Icons.code_rounded,
                                          label: 'Versioning',
                                          onTap: () =>
                                              ScaffoldMessenger.of(
                                                context,
                                              ).showSnackBar(
                                                const SnackBar(
                                                  content: Text(
                                                    'App version 1.0.0',
                                                  ),
                                                ),
                                              ),
                                        ),
                                        _NavRow(
                                          icon: Icons.chat_bubble_rounded,
                                          label: 'FAQ and Help',
                                          onTap: () =>
                                              ScaffoldMessenger.of(
                                                context,
                                              ).showSnackBar(
                                                const SnackBar(
                                                  content: Text(
                                                    'Support coming soon',
                                                  ),
                                                ),
                                              ),
                                        ),
                                        _NavRow(
                                          icon: Icons.logout_rounded,
                                          label: 'Logout',
                                          iconColor: const Color(0xFFFF5252),
                                          onTap: () => ref
                                              .read(authProvider.notifier)
                                              .logout(),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 40),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      // 2. Avatar Stacked directly OVER the header & white box
                      Positioned(
                        top: 10,
                        child: Container(
                          width: 100,
                          height: 100,
                          decoration: BoxDecoration(
                            color: const Color(0xFFB1C5FE),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: Colors.white, width: 4),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.08),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                            image: profile.avatarUrl != null
                                ? DecorationImage(
                                    image: NetworkImage(profile.avatarUrl!),
                                    fit: BoxFit.cover,
                                  )
                                : null,
                          ),
                          child: profile.avatarUrl == null
                              ? const Icon(
                                  Icons.person,
                                  size: 64,
                                  color: Colors.white,
                                )
                              : null,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10, left: 4),
      child: Text(
        text,
        style: const TextStyle(
          fontWeight: FontWeight.w800,
          fontSize: 12,
          letterSpacing: 0.8,
          color: Color(0xFF4F5B76),
        ),
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: const Color(0xFF6C5CE7),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 16, color: Colors.white),
          ),
          const SizedBox(width: 14),
          Text(
            text,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Color(0xFF2D3142),
            ),
          ),
        ],
      ),
    );
  }
}

class _NavRow extends StatelessWidget {
  const _NavRow({
    required this.icon,
    required this.label,
    required this.onTap,
    this.iconColor,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: iconColor ?? const Color(0xFF6C5CE7),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, size: 16, color: Colors.white),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF2D3142),
                ),
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: Color(0xFFB0B7C3),
              size: 22,
            ),
          ],
        ),
      ),
    );
  }
}
