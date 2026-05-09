import 'package:equatable/equatable.dart';

import '../../data/models/product_model.dart';

// ─── إحصائيات لوحة التحكم ─────────────────────────────────────
class AdminStats extends Equatable {
  final int totalAds;
  final int activeAds;
  final int inactiveAds;
  final int totalUsers;

  const AdminStats({
    this.totalAds = 0,
    this.activeAds = 0,
    this.inactiveAds = 0,
    this.totalUsers = 0,
  });

  @override
  List<Object?> get props => [totalAds, activeAds, inactiveAds, totalUsers];
}

// ─── States ────────────────────────────────────────────────────
abstract class AdminState extends Equatable {
  const AdminState();

  @override
  List<Object?> get props => [];
}

class AdminInitial extends AdminState {
  const AdminInitial();
}

class AdminLoading extends AdminState {
  const AdminLoading();
}

class AdminLoaded extends AdminState {
  final List<ProductModel> ads;
  final List<ProductModel> filteredAds;
  final AdminStats stats;
  final String searchQuery;
  final String selectedGovernorate;
  final String selectedCategory;
  final String selectedStatus; // 'الكل' | 'نشط' | 'معطل'

  const AdminLoaded({
    required this.ads,
    required this.filteredAds,
    required this.stats,
    this.searchQuery = '',
    this.selectedGovernorate = 'الكل',
    this.selectedCategory = 'الكل',
    this.selectedStatus = 'الكل',
  });

  AdminLoaded copyWith({
    List<ProductModel>? ads,
    List<ProductModel>? filteredAds,
    AdminStats? stats,
    String? searchQuery,
    String? selectedGovernorate,
    String? selectedCategory,
    String? selectedStatus,
  }) {
    return AdminLoaded(
      ads: ads ?? this.ads,
      filteredAds: filteredAds ?? this.filteredAds,
      stats: stats ?? this.stats,
      searchQuery: searchQuery ?? this.searchQuery,
      selectedGovernorate: selectedGovernorate ?? this.selectedGovernorate,
      selectedCategory: selectedCategory ?? this.selectedCategory,
      selectedStatus: selectedStatus ?? this.selectedStatus,
    );
  }

  @override
  List<Object?> get props => [
        ads,
        filteredAds,
        stats,
        searchQuery,
        selectedGovernorate,
        selectedCategory,
        selectedStatus,
      ];
}

class AdminError extends AdminState {
  final String message;

  const AdminError(this.message);

  @override
  List<Object?> get props => [message];
}

class AdminActionLoading extends AdminState {
  final String adId;

  const AdminActionLoading(this.adId);

  @override
  List<Object?> get props => [adId];
}
