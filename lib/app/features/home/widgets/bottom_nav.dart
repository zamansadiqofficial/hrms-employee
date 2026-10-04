import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import '../../../../core/constants/app_assets.dart';
import '../nav_bar.dart';

class BottomNavbar extends ConsumerWidget {
  BottomNavbar({super.key});

  final List<Widget> icons = [
    SvgPicture.asset(AppAssets.home),
    SvgPicture.asset(AppAssets.calendar),
    SvgPicture.asset(AppAssets.notetext),
    SvgPicture.asset(AppAssets.receipt),
    SvgPicture.asset(AppAssets.layer1),
  ];

  final List<Widget> activeicons = [
    SvgPicture.asset(AppAssets.homeactive),
    SvgPicture.asset(AppAssets.calendar1),
    SvgPicture.asset(AppAssets.notetext1),
    SvgPicture.asset(AppAssets.receipt1),
    SvgPicture.asset(AppAssets.layer),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedIndex = ref.watch(navIndexProvider);

    return Container(
      height: 75,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xff0f0f0f), Color(0xff1b1b1b)],
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(icons.length, (index) {
          final isActive = selectedIndex == index;

          return GestureDetector(
            onTap: () {
              ref.read(navIndexProvider.notifier).state = index;
            },
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: SizedBox(
                    key: ValueKey<bool>(isActive),
                    height: 30,
                    width: 45,
                    child: isActive ? activeicons[index] : icons[index],
                  ),
                ),
                const SizedBox(height: 4),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  height: 3,
                  width: isActive ? 18 : 0,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}
