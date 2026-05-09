import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/utils/error_handler.dart';
import '../../data/models/product_model.dart';
import '../../data/repositories/product_repository.dart';
import 'home_state.dart';

class HomeCubit extends Cubit<HomeState> {
  final ProductRepository _productRepository;

  List<ProductModel> _allProducts = [];
  bool _isLoadingMore = false;

  HomeCubit(this._productRepository) : super(const HomeInitial());

  Future<void> loadProducts({bool forceRefresh = false}) async {
    if (isClosed) return;
    emit(const HomeLoading());
    try {
      final (products, lastDoc) = await _productRepository.getProducts(
        forceRefresh: forceRefresh,
      );
      if (isClosed) return;
      _allProducts = products;
      _emitFiltered(lastDoc: lastDoc, hasMore: products.length >= 10);
    } catch (e) {
      if (isClosed) return;
      final failure = ErrorHandler.handle(e);
      emit(HomeError(failure.message, errorCode: failure.code));
    }
  }

  Future<void> loadMore() async {
    final current = state;
    if (current is! HomeLoaded || !current.hasMore || _isLoadingMore || isClosed) return;

    _isLoadingMore = true;

    final categoryName = current.selectedCategory == 'الكل'
        ? 'الكل'
        : ProductCategory.fromLabel(current.selectedCategory).name;

    try {
      final (products, lastDoc) = await _productRepository.getProducts(
        lastDocument: current.lastDocument,
        governorate: current.selectedGovernorate,
        category: categoryName,
      );
      if (isClosed) return;

      // التأكد من عدم تغير الفلاتر أثناء الطلب لتجنب تضارب البيانات
      final latest = state;
      if (latest is! HomeLoaded ||
          latest.selectedCategory != current.selectedCategory ||
          latest.selectedGovernorate != current.selectedGovernorate ||
          latest.searchQuery != current.searchQuery) {
        return;
      }

      _allProducts.addAll(products);
      
      _emitFiltered(
        lastDoc: lastDoc,
        hasMore: products.length >= 10,
        selectedGovernorate: current.selectedGovernorate,
        selectedCategory: current.selectedCategory,
        searchQuery: current.searchQuery,
      );
    } catch (e) {
      if (isClosed) return;
      // Preserve current state and log the error.
      // We set paginationError to show feedback in the UI.
      addError(e);
      if (state is HomeLoaded) {
        final failure = ErrorHandler.handle(e);
        emit((state as HomeLoaded).copyWith(paginationError: failure.message));
      }
    } finally {
      _isLoadingMore = false;
    }
  }

  Future<void> refreshProducts() => loadProducts(forceRefresh: true);

  void search(String query) {
    if (isClosed) return;
    final current = state;
    _emitFiltered(
      searchQuery: query,
      selectedGovernorate:
          current is HomeLoaded ? current.selectedGovernorate : 'الكل',
      selectedCategory:
          current is HomeLoaded ? current.selectedCategory : 'الكل',
      lastDoc: current is HomeLoaded ? current.lastDocument : null,
      hasMore: current is HomeLoaded ? current.hasMore : true,
    );
  }

  Future<void> filterByGovernorate(String governorate) async {
    if (isClosed) return;
    final current = state;
    final searchQuery = current is HomeLoaded ? current.searchQuery : '';
    final selectedCategory = current is HomeLoaded ? current.selectedCategory : 'الكل';
    final categoryName = selectedCategory == 'الكل'
        ? 'الكل'
        : ProductCategory.fromLabel(selectedCategory).name;

    emit(const HomeLoading());
    try {
      final (products, lastDoc) = await _productRepository.getProducts(
        governorate: governorate,
        category: categoryName,
      );
      _allProducts = products;
      _emitFiltered(
        selectedGovernorate: governorate,
        selectedCategory: selectedCategory,
        searchQuery: searchQuery,
        lastDoc: lastDoc,
        hasMore: products.length >= 10,
      );
    } catch (e) {
      if (isClosed) return;
      final failure = ErrorHandler.handle(e);
      emit(HomeError(failure.message, errorCode: failure.code));
    }
  }

  Future<void> filterByCategory(String category) async {
    if (isClosed) return;
    final current = state;
    final searchQuery = current is HomeLoaded ? current.searchQuery : '';
    final selectedGovernorate = current is HomeLoaded ? current.selectedGovernorate : 'الكل';
    final categoryName =
        category == 'الكل' ? 'الكل' : ProductCategory.fromLabel(category).name;

    emit(const HomeLoading());
    try {
      final (products, lastDoc) = await _productRepository.getProducts(
        governorate: selectedGovernorate,
        category: categoryName,
      );
      _allProducts = products;
      _emitFiltered(
        selectedCategory: category,
        selectedGovernorate: selectedGovernorate,
        searchQuery: searchQuery,
        lastDoc: lastDoc,
        hasMore: products.length >= 10,
      );
    } catch (e) {
      if (isClosed) return;
      final failure = ErrorHandler.handle(e);
      emit(HomeError(failure.message, errorCode: failure.code));
    }
  }

  void _emitFiltered({
    String selectedGovernorate = 'الكل',
    String selectedCategory = 'الكل',
    String searchQuery = '',
    DocumentSnapshot? lastDoc,
    bool hasMore = true,
  }) {
    if (isClosed) return;

    var filtered = _allProducts;
    final query = searchQuery.trim().toLowerCase();

    if (selectedGovernorate != 'الكل') {
      filtered =
          filtered.where((p) => p.governorate == selectedGovernorate).toList();
    }

    if (selectedCategory != 'الكل') {
      filtered =
          filtered.where((p) => p.category.label == selectedCategory).toList();
    }

    // المنتجات المميزة تتبع الفلترة حسب المحافظة والفئة، ولكن ليس البحث النصي
    final featured = filtered.where((p) => p.isFeatured).toList();

    if (query.isNotEmpty) {
      filtered = filtered
          .where((p) =>
              p.title.toLowerCase().contains(query) ||
              p.description.toLowerCase().contains(query))
          .toList();
    }

    emit(HomeLoaded(
      products: filtered,
      featured: featured,
      selectedGovernorate: selectedGovernorate,
      selectedCategory: selectedCategory,
      searchQuery: searchQuery,
      lastDocument: lastDoc,
      hasMore: hasMore,
    ));
  }
}
