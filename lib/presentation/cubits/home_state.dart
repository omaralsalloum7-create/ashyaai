import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

import '../../data/models/product_model.dart';

abstract class HomeState extends Equatable {
  const HomeState();

  @override
  List<Object?> get props => [];
}

class HomeInitial extends HomeState {
  const HomeInitial();
}

class HomeLoading extends HomeState {
  const HomeLoading();
}

class HomeLoaded extends HomeState {
  final List<ProductModel> products;
  final List<ProductModel> featured;
  final String selectedGovernorate;
  final String selectedCategory;
  final String searchQuery;
  final DocumentSnapshot? lastDocument;
  final bool hasMore;
  final String? paginationError;

  static const _sentinel = Object();

  const HomeLoaded({
    required this.products,
    required this.featured,
    this.selectedGovernorate = 'الكل',
    this.selectedCategory = 'الكل',
    this.searchQuery = '',
    this.lastDocument,
    this.hasMore = true,
    this.paginationError,
  });

  HomeLoaded copyWith({
    List<ProductModel>? products,
    List<ProductModel>? featured,
    String? selectedGovernorate,
    String? selectedCategory,
    String? searchQuery,
    Object? lastDocument = _sentinel,
    bool? hasMore,
    Object? paginationError = _sentinel,
  }) {
    return HomeLoaded(
      products: products ?? this.products,
      featured: featured ?? this.featured,
      selectedGovernorate: selectedGovernorate ?? this.selectedGovernorate,
      selectedCategory: selectedCategory ?? this.selectedCategory,
      searchQuery: searchQuery ?? this.searchQuery,
      lastDocument: lastDocument == _sentinel
          ? this.lastDocument
          : lastDocument as DocumentSnapshot?,
      hasMore: hasMore ?? this.hasMore,
      paginationError: paginationError == _sentinel
          ? this.paginationError
          : paginationError as String?,
    );
  }

  @override
  List<Object?> get props => [
        products,
        featured,
        selectedGovernorate,
        selectedCategory,
        searchQuery,
        lastDocument,
        hasMore,
        paginationError,
      ];
}

class HomeError extends HomeState {
  final String message;
  final String? errorCode;

  const HomeError(this.message, {this.errorCode});

  @override
  List<Object?> get props => [message, errorCode];
}
