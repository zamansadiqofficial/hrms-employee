import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../auth/provider/auth_provider.dart';

class MyAsset {
  final String id;
  final String name;
  final String assetType;
  final String status;
  final String? serialNumber;
  final String? purchaseDate;
  final String? assignedAt;

  MyAsset({
    required this.id,
    required this.name,
    required this.assetType,
    required this.status,
    this.serialNumber,
    this.purchaseDate,
    this.assignedAt,
  });

  factory MyAsset.fromJson(Map<String, dynamic> json) => MyAsset(
        id: json['id'] as String,
        name: json['name'] as String,
        assetType: json['asset_type'] as String,
        status: json['status'] as String,
        serialNumber: json['serial_number'] as String?,
        purchaseDate: json['purchase_date'] as String?,
        assignedAt: json['assigned_at'] as String?,
      );
}

class MyAssetsState {
  final bool isLoading;
  final String? errorMessage;
  final List<MyAsset> assets;

  const MyAssetsState({this.isLoading = false, this.errorMessage, this.assets = const []});

  MyAssetsState copyWith({bool? isLoading, String? errorMessage, List<MyAsset>? assets}) {
    return MyAssetsState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      assets: assets ?? this.assets,
    );
  }
}

class MyAssetsNotifier extends StateNotifier<MyAssetsState> {
  MyAssetsNotifier(this._ref) : super(const MyAssetsState());
  final Ref _ref;

  Future<void> fetchMyAssets() async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final dio = _ref.read(apiClientProvider).dio;
      final response = await dio.get('/assets', queryParameters: {'mine': 'true'});
      final list = (response.data['assets'] as List)
          .map((j) => MyAsset.fromJson(j as Map<String, dynamic>))
          .toList();
      state = state.copyWith(isLoading: false, assets: list);
    } on DioException catch (e) {
      final msg = e.response?.data is Map && e.response?.data['error'] != null
          ? e.response!.data['error'] as String
          : 'Could not reach the server';
      state = state.copyWith(isLoading: false, errorMessage: msg);
    }
  }
}

final myAssetsProvider = StateNotifierProvider<MyAssetsNotifier, MyAssetsState>((ref) {
  return MyAssetsNotifier(ref);
});