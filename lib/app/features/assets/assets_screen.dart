// ignore_for_file: unnecessary_underscores

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'assets_provider.dart';

final selectedAssetIndexProvider = StateProvider<int>((ref) => 0);

class OfficeAssetsScreen extends ConsumerStatefulWidget {
  const OfficeAssetsScreen({super.key});

  @override
  ConsumerState<OfficeAssetsScreen> createState() => _OfficeAssetsScreenState();
}

class _OfficeAssetsScreenState extends ConsumerState<OfficeAssetsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(myAssetsProvider.notifier).fetchMyAssets();
    });
  }

  Color get _purple => const Color(0xFF6C5DD3);

  IconData _iconForType(String type) {
    switch (type) {
      case 'laptop':
        return Icons.laptop_mac_outlined;
      case 'mobile':
        return Icons.phone_iphone_outlined;
      case 'monitor':
        return Icons.desktop_windows_outlined;
      default:
        return Icons.devices_other_outlined;
    }
  }

  String _formatDate(String? iso) {
    if (iso == null) return '—';
    final date = DateTime.tryParse(iso);
    if (date == null) return iso;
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

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(myAssetsProvider);
    final selectedIndex = ref.watch(selectedAssetIndexProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Office Assets')),
      body: state.isLoading
          ? const Center(child: CircularProgressIndicator())
          : state.assets.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  state.errorMessage ?? 'No assets assigned to you yet.',
                  textAlign: TextAlign.center,
                ),
              ),
            )
          : Builder(
              builder: (context) {
                final index = selectedIndex < state.assets.length
                    ? selectedIndex
                    : 0;
                final asset = state.assets[index];
                return ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    if (state.assets.length > 1) ...[
                      SizedBox(
                        height: 36,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: state.assets.length,
                          separatorBuilder: (_, __) => const SizedBox(width: 8),
                          itemBuilder: (context, i) => ChoiceChip(
                            label: Text(state.assets[i].name),
                            selected: index == i,
                            onSelected: (_) =>
                                ref
                                        .read(
                                          selectedAssetIndexProvider.notifier,
                                        )
                                        .state =
                                    i,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],

                    Text(
                      'Assets Information',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      'Your office assets information',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // ---- "Photo" placeholder — real product photos aren't
                    // stored per-asset yet, so this shows a representative
                    // icon on a neutral background instead. ----
                    Container(
                      height: 220,
                      decoration: BoxDecoration(
                        color: Theme.of(
                          context,
                        ).colorScheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Center(
                        child: Icon(
                          _iconForType(asset.assetType),
                          size: 96,
                          color: Theme.of(context).colorScheme.outline,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    _ReadOnlyField(
                      icon: Icons.devices_other_outlined,
                      purple: _purple,
                      label: 'Assets Name',
                      value: asset.name,
                    ),
                    const SizedBox(height: 14),
                    _ReadOnlyField(
                      icon: Icons.local_offer_outlined,
                      purple: _purple,
                      label: 'Type',
                      value:
                          asset.assetType[0].toUpperCase() +
                          asset.assetType.substring(1),
                    ),
                    const SizedBox(height: 14),
                    _ReadOnlyField(
                      icon: Icons.confirmation_number_outlined,
                      purple: _purple,
                      label: 'Serial Number',
                      value: asset.serialNumber ?? 'Not recorded',
                    ),
                    const SizedBox(height: 14),
                    _ReadOnlyField(
                      icon: Icons.verified_outlined,
                      purple: _purple,
                      label: 'Status',
                      value:
                          asset.status[0].toUpperCase() +
                          asset.status.substring(1),
                    ),
                    const SizedBox(height: 14),
                    _ReadOnlyField(
                      icon: Icons.event_outlined,
                      purple: _purple,
                      label: 'Buying Date',
                      value: _formatDate(asset.purchaseDate),
                    ),
                    const SizedBox(height: 14),
                    _ReadOnlyField(
                      icon: Icons.calendar_today_outlined,
                      purple: _purple,
                      label: 'Received On',
                      value: _formatDate(asset.assignedAt),
                    ),
                  ],
                );
              },
            ),
    );
  }
}

class _ReadOnlyField extends StatelessWidget {
  const _ReadOnlyField({
    required this.icon,
    required this.purple,
    required this.label,
    required this.value,
  });
  final IconData icon;
  final Color purple;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          decoration: BoxDecoration(
            border: Border.all(
              color: Theme.of(context).colorScheme.outlineVariant,
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Icon(icon, size: 18, color: purple),
              const SizedBox(width: 10),
              Expanded(child: Text(value)),
            ],
          ),
        ),
      ],
    );
  }
}
