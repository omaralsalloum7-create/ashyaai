import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/product_model.dart';
import '../../data/repositories/product_repository.dart';
import 'admin_state.dart';

class AdminCubit extends Cubit<AdminState> {
  final ProductRepository _productRepository;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  StreamSubscription<QuerySnapshot>? _adsSubscription;
  List<ProductModel> _allAds = [];
  int _statsOpCounter = 0;

  AdminCubit(this._productRepository) : super(const AdminInitial());

  // ─── تسجيل الدخول ────────────────────────────────────────────────────────────

  Future<bool> loginAsAdmin(String email, String password) async {
    if (isClosed) return false;
    emit(const AdminLoading());
    try {
      // 1. تسجيل الدخول عبر Firebase Auth
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );

      final uid = credential.user?.uid;
      if (uid == null) throw Exception('مستخدم غير معروف');

      // 2. التحقق من رتبة الأدمن في Firestore
      final userDoc = await _firestore.collection('users').doc(uid).get();

      if (userDoc.exists && (userDoc.data()?['isAdmin'] == true)) {
        loadAllAds(); // تحميل البيانات بعد النجاح
        return true;
      } else {
        // إذا نجح تسجيل الدخول لكنه ليس أدمن، نخرجه فوراً
        await _auth.signOut();
        if (!isClosed) emit(const AdminError('عذراً، ليس لديك صلاحيات المسؤول'));
        return false;
      }
    } on FirebaseAuthException catch (e) {
      String message = 'حدث خطأ في تسجيل الدخول';
      if (e.code == 'user-not-found') message = 'البريد الإلكتروني غير مسجل';
      if (e.code == 'wrong-password') message = 'كلمة المرور خاطئة';
      if (!isClosed) emit(AdminError(message));
      return false;
    } catch (e) {
      if (!isClosed) emit(AdminError('خطأ غير متوقع: ${e.toString()}'));
      return false;
    }
  }

  // ─── تحميل الإعلانات ─────────────────────────────────────────────────────────

  void loadAllAds() {
    if (isClosed) return;
    emit(const AdminLoading());
    _adsSubscription?.cancel();

    _adsSubscription = _firestore
        .collection('ads')
        .orderBy('created_at', descending: true)
        .snapshots()
        .listen(
      // إصلاح: async داخل listen لانتظار _emitLoaded بشكل صحيح
      (snap) async {
        _allAds = snap.docs.map((d) => ProductModel.fromFirestore(d)).toList();
        await _emitLoaded();
      },
      onError: (Object e) {
        if (!isClosed) emit(AdminError('فشل اتصال البيانات: $e'));
      },
    );
  }

  // ─── حذف إعلان ───────────────────────────────────────────────────────────────

  Future<void> deleteAd(String id) async {
    if (isClosed) return;
    final prevState = state is AdminLoaded ? state as AdminLoaded : null;
    emit(AdminActionLoading(id));
    try {
      await _productRepository.deleteProduct(id);
      _allAds.removeWhere((a) => a.id == id);
      await _emitLoaded(prevState: prevState);
    } catch (e) {
      if (!isClosed) emit(AdminError('فشل حذف الإعلان: $e'));
    }
  }

  // ─── تفعيل / تعطيل إعلان ─────────────────────────────────────────────────────

  Future<void> toggleAdStatus(String id, bool currentStatus) =>
      updateAdStatus(id, !currentStatus);

  Future<void> updateAdStatus(String id, bool status) async {
    if (isClosed) return;
    final prevState = state is AdminLoaded ? state as AdminLoaded : null;
    emit(AdminActionLoading(id));
    try {
      await _productRepository.updateProduct(id, {'is_active': status});
      await _emitLoaded(prevState: prevState);
    } catch (e) {
      if (!isClosed) emit(AdminError('فشل تحديث الإعلان: $e'));
    }
  }

  // ─── البحث ───────────────────────────────────────────────────────────────────

  // إصلاح: Future<void> بدلاً من void لأنها تستدعي _emitLoaded الـ async
  Future<void> searchAds(String query) async {
    if (isClosed) return;
    final prev = state is AdminLoaded ? state as AdminLoaded : null;
    await _emitLoaded(
      prevState: prev != null
          ? AdminLoaded(
              ads: prev.ads,
              filteredAds: prev.filteredAds,
              stats: prev.stats,
              searchQuery: query,
              selectedGovernorate: prev.selectedGovernorate,
              selectedCategory: prev.selectedCategory,
              selectedStatus: prev.selectedStatus,
            )
          : null,
    );
  }

  // ─── الفلترة ──────────────────────────────────────────────────────────────────

  // إصلاح: Future<void> بدلاً من void
  Future<void> filterAds({
    String? governorate,
    String? category,
    String? status,
  }) async {
    if (isClosed) return;
    final prev = state is AdminLoaded ? state as AdminLoaded : null;
    await _emitLoaded(
      prevState: prev != null
          ? AdminLoaded(
              ads: prev.ads,
              filteredAds: prev.filteredAds,
              stats: prev.stats,
              searchQuery: prev.searchQuery,
              selectedGovernorate: governorate ?? prev.selectedGovernorate,
              selectedCategory: category ?? prev.selectedCategory,
              selectedStatus: status ?? prev.selectedStatus,
            )
          : null,
    );
  }

  // ─── إصدار الحالة مع الفلترة والإحصائيات ────────────────────────────────────

  // إصلاح: Future<void> بدلاً من void async — السبب الرئيسي للنقطة الصفراء
  Future<void> _emitLoaded({AdminLoaded? prevState}) async {
    final currentOpId = ++_statsOpCounter;
    final query = (prevState?.searchQuery ?? '').trim().toLowerCase();
    final gov = prevState?.selectedGovernorate ?? 'الكل';
    final cat = prevState?.selectedCategory ?? 'الكل';
    final status = prevState?.selectedStatus ?? 'الكل';

    final filtered = _allAds.where((a) {
      final matchQuery =
          query.isEmpty || a.title.toLowerCase().contains(query);
      final matchGov = gov == 'الكل' || a.governorate == gov;
      final matchCat = cat == 'الكل' || a.category.label == cat;
      final matchStatus = status == 'الكل' ||
          (status == 'نشط' && a.isActive) ||
          (status == 'معطل' && !a.isActive);
      return matchQuery && matchGov && matchCat && matchStatus;
    }).toList();

    final stats = await _calculateStats(_allAds);

    // التحقق بعد العملية الـ async من أن الـ Cubit لم يُغلق
    // وأن هذه العملية هي الأحدث (لمنع تضارب النتائج)
    if (isClosed || currentOpId != _statsOpCounter) return;

    emit(AdminLoaded(
      ads: List<ProductModel>.from(_allAds),
      filteredAds: filtered,
      stats: stats,
      searchQuery: query,
      selectedGovernorate: gov,
      selectedCategory: cat,
      selectedStatus: status,
    ));
  }

  Future<AdminStats> _calculateStats(List<ProductModel> ads) async {
    final active = ads.where((a) => a.isActive).length;
    int users = 0;
    try {
      final snap = await _firestore.collection('users').count().get();
      users = snap.count ?? 0;
    } catch (_) {}
    return AdminStats(
      totalAds: ads.length,
      activeAds: active,
      inactiveAds: ads.length - active,
      totalUsers: users,
    );
  }

  // ─── تسجيل الخروج ────────────────────────────────────────────────────────────

  Future<void> logout() async {
    await _adsSubscription?.cancel();
    _adsSubscription = null;
    _allAds = [];
    try {
      await _auth.signOut();
    } catch (_) {}
    if (!isClosed) emit(const AdminInitial());
  }

  @override
  Future<void> close() {
    _adsSubscription?.cancel();
    return super.close();
  }
}
