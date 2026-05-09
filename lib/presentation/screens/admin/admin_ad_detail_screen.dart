import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/constants/app_colors.dart';
import '../../../data/models/product_model.dart';
import '../../../data/repositories/product_repository.dart';
import '../../cubits/admin_cubit.dart';
import '../../cubits/admin_state.dart';

class AdminAdDetailScreen extends StatefulWidget {
  final String adId;

  const AdminAdDetailScreen({super.key, required this.adId});

  @override
  State<AdminAdDetailScreen> createState() => _AdminAdDetailScreenState();
}

class _AdminAdDetailScreenState extends State<AdminAdDetailScreen> {
  ProductModel? _ad;
  bool _fetchLoading = false;
  String? _fetchError;

  @override
  void initState() {
    super.initState();
    _resolveAd();
  }

  /// يحاول إيجاد الإعلان في حالة AdminCubit أولاً،
  /// وإن لم يُوجد يجلبه مباشرةً من Firestore.
  Future<void> _resolveAd() {
    final state = context.read<AdminCubit>().state;
    if (state is AdminLoaded) {
      final found = state.ads.where((a) => a.id == widget.adId).firstOrNull;
      if (found != null) {
        if (mounted) setState(() => _ad = found);
        return Future.value();
      }
    }
    return _fetchFromFirestore();
  }

  Future<void> _fetchFromFirestore() async {
    if (!mounted) return;
    setState(() {
      _fetchLoading = true;
      _fetchError = null;
    });
    try {
      final ad =
          await context.read<ProductRepository>().getProductById(widget.adId);
      if (!mounted) return;
      if (ad == null) {
        setState(() {
          _fetchError = 'لم يُعثر على الإعلان.';
          _fetchLoading = false;
        });
        return;
      }
      setState(() {
        _ad = ad;
        _fetchLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _fetchError = 'فشل تحميل الإعلان: $e';
        _fetchLoading = false;
      });
    }
  }

  // ─── حوار تأكيد الحذف ─────────────────────────────────────
  Future<void> _confirmDelete(BuildContext context, ProductModel ad) async {
    final cubit = context.read<AdminCubit>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Row(
          children: [
            const Icon(Icons.warning_amber_rounded,
                color: AppColors.error, size: 28),
            const SizedBox(width: 8),
            Text(
              'تأكيد الحذف',
              style: GoogleFonts.cairo(
                  fontWeight: FontWeight.bold, color: AppColors.primary),
            ),
          ],
        ),
        content: Text(
          'هل تريد حذف إعلان "${ad.title}" نهائيًا؟ لا يمكن التراجع عن هذه العملية.',
          style: GoogleFonts.cairo(color: Colors.grey[700]),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx, false),
            child: Text('إلغاء',
                style: GoogleFonts.cairo(color: AppColors.primary)),
          ),
          ElevatedButton.icon(
            onPressed: () => Navigator.pop(dialogCtx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            icon: const Icon(Icons.delete_forever_rounded,
                color: Colors.white, size: 18),
            label: Text('حذف نهائي',
                style: GoogleFonts.cairo(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      await cubit.deleteAd(ad.id);
      if (context.mounted) context.go('/admin');
    }
  }

  // ─── حوار تأكيد تبديل الحالة ─────────────────────────────
  Future<void> _confirmToggle(BuildContext context, ProductModel ad) async {
    final cubit = context.read<AdminCubit>();
    final action = ad.isActive ? 'تعطيل' : 'تفعيل';
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text(
          '$action الإعلان',
          style: GoogleFonts.cairo(
              fontWeight: FontWeight.bold, color: AppColors.primary),
        ),
        content: Text(
          'هل تريد $action إعلان "${ad.title}"؟',
          style: GoogleFonts.cairo(color: Colors.grey[700]),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx, false),
            child: Text('إلغاء',
                style: GoogleFonts.cairo(color: AppColors.primary)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogCtx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor:
                  ad.isActive ? AppColors.error : AppColors.success,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            child: Text(action, style: GoogleFonts.cairo(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      // تمرير currentStatus لـ toggleAdStatus كما يتطلب الـ signature
      await cubit.toggleAdStatus(ad.id, ad.isActive);
      if (context.mounted) context.go('/admin');
    }
  }

  @override
  Widget build(BuildContext context) {
    // حالة التحميل الأولي من Firestore
    if (_fetchLoading) {
      return Scaffold(
        backgroundColor: AppColors.surface,
        appBar: AppBar(
          backgroundColor: AppColors.primary,
          title: Text('تفاصيل الإعلان',
              style: GoogleFonts.cairo(color: Colors.white, fontSize: 18)),
          centerTitle: true,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
            onPressed: () => context.go('/admin'),
          ),
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    // حالة الخطأ
    if (_fetchError != null || _ad == null) {
      return Scaffold(
        backgroundColor: AppColors.surface,
        appBar: AppBar(
          backgroundColor: AppColors.primary,
          title: Text('تفاصيل الإعلان',
              style: GoogleFonts.cairo(color: Colors.white, fontSize: 18)),
          centerTitle: true,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
            onPressed: () => context.go('/admin'),
          ),
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline_rounded,
                    size: 64, color: AppColors.error),
                const SizedBox(height: 16),
                Text(
                  _fetchError ?? 'الإعلان غير موجود.',
                  textAlign: TextAlign.center,
                  style:
                      GoogleFonts.cairo(fontSize: 15, color: Colors.grey[700]),
                ),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: _fetchFromFirestore,
                  icon: const Icon(Icons.refresh_rounded),
                  label: Text('إعادة المحاولة', style: GoogleFonts.cairo()),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final ad = _ad!;

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        title: Text(
          'تفاصيل الإعلان',
          style: GoogleFonts.cairo(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
          onPressed: () => context.go('/admin'),
        ),
      ),
      body: BlocConsumer<AdminCubit, AdminState>(
        listener: (ctx, state) {
          if (state is AdminError) {
            ScaffoldMessenger.of(ctx).showSnackBar(
              SnackBar(
                content: Text(state.message,
                    style: GoogleFonts.cairo(color: Colors.white)),
                backgroundColor: AppColors.error,
                behavior: SnackBarBehavior.floating,
              ),
            );
          }
          // تحديث النموذج المحلي إذا تغيّرت بيانات الإعلان في الـ state
          if (state is AdminLoaded) {
            final updated =
                state.ads.where((a) => a.id == widget.adId).firstOrNull;
            if (updated != null && updated != _ad) {
              setState(() => _ad = updated);
            }
          }
        },
        builder: (ctx, state) {
          final isLoading = state is AdminActionLoading && state.adId == ad.id;

          return Stack(
            children: [
              CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(child: _buildImageGallery(ad)),
                  SliverToBoxAdapter(child: _buildStatusBanner(ad)),
                  SliverToBoxAdapter(child: _buildInfoCard(ad)),
                  SliverToBoxAdapter(child: _buildOwnerCard(ad)),
                  SliverToBoxAdapter(child: _buildActionButtons(ctx, ad)),
                  const SliverToBoxAdapter(child: SizedBox(height: 40)),
                ],
              ),
              if (isLoading)
                Positioned.fill(
                  child: Container(
                    color: Colors.black.withValues(alpha: 0.3),
                    child: const Center(
                      child: CircularProgressIndicator(color: Colors.white),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  // ─── معرض الصور ───────────────────────────────────────────
  Widget _buildImageGallery(ProductModel ad) {
    if (ad.images.isEmpty) {
      return Container(
        height: 220,
        color: Colors.grey[100],
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.image_not_supported_outlined,
                  size: 60, color: Colors.grey[300]),
              const SizedBox(height: 8),
              Text('لا توجد صور',
                  style: GoogleFonts.cairo(color: Colors.grey[400])),
            ],
          ),
        ),
      );
    }

    return SizedBox(
      height: 240,
      child: PageView.builder(
        itemCount: ad.images.length,
        itemBuilder: (_, i) => CachedNetworkImage(
          imageUrl: ad.images[i],
          fit: BoxFit.cover,
          placeholder: (_, __) => Container(color: Colors.grey[100]),
          errorWidget: (_, __, ___) => Container(
            color: Colors.grey[100],
            child: const Icon(Icons.image_not_supported,
                size: 50, color: Colors.grey),
          ),
        ),
      ),
    );
  }

  // ─── بانر الحالة ──────────────────────────────────────────
  Widget _buildStatusBanner(ProductModel ad) {
    return Container(
      margin: const EdgeInsetsDirectional.only(start: 16, end: 16, top: 16),
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
      decoration: BoxDecoration(
        color: ad.isActive
            ? AppColors.success.withValues(alpha: 0.1)
            : AppColors.error.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: ad.isActive
              ? AppColors.success.withValues(alpha: 0.3)
              : AppColors.error.withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        children: [
          Icon(
            ad.isActive
                ? Icons.check_circle_outline_rounded
                : Icons.block_rounded,
            color: ad.isActive ? AppColors.success : AppColors.error,
            size: 20,
          ),
          const SizedBox(width: 8),
          Text(
            ad.isActive
                ? 'الإعلان نشط وظاهر للمستخدمين'
                : 'الإعلان معطل وغير ظاهر',
            style: GoogleFonts.cairo(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: ad.isActive ? AppColors.success : AppColors.error,
            ),
          ),
        ],
      ),
    );
  }

  // ─── بطاقة معلومات الإعلان ────────────────────────────────
  Widget _buildInfoCard(ProductModel ad) {
    return Container(
      margin: const EdgeInsetsDirectional.only(start: 16, end: 16, top: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.06),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle('بيانات الإعلان'),
          const SizedBox(height: 12),
          _infoRow(Icons.title_rounded, 'العنوان', ad.title),
          _infoRow(Icons.attach_money_rounded, 'السعر', ad.formattedPrice),
          _infoRow(Icons.category_outlined, 'التصنيف', ad.category.label),
          _infoRow(Icons.location_on_outlined, 'المحافظة', ad.governorate),
          _infoRow(Icons.inventory_2_outlined, 'الحالة', ad.condition.label),
          const Divider(height: 24),
          _sectionTitle('الوصف'),
          const SizedBox(height: 8),
          Text(
            ad.description.isNotEmpty ? ad.description : 'لا يوجد وصف',
            style: GoogleFonts.cairo(
              fontSize: 14,
              color: Colors.grey[600],
              height: 1.6,
            ),
          ),
          const Divider(height: 24),
          _infoRow(
            Icons.calendar_today_outlined,
            'تاريخ النشر',
            '${ad.createdAt.day}/${ad.createdAt.month}/${ad.createdAt.year}',
          ),
        ],
      ),
    );
  }

  // ─── بطاقة صاحب الإعلان ───────────────────────────────────
  Widget _buildOwnerCard(ProductModel ad) {
    return Container(
      margin: const EdgeInsetsDirectional.only(start: 16, end: 16, top: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.06),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle('معلومات صاحب الإعلان'),
          const SizedBox(height: 12),
          _infoRow(Icons.fingerprint_rounded, 'معرّف المستخدم',
              ad.userId.isNotEmpty ? ad.userId : 'غير متاح',
              small: true),
          _infoRow(Icons.phone_outlined, 'رقم الهاتف',
              ad.phoneNumber.isNotEmpty ? ad.phoneNumber : 'غير متاح'),
        ],
      ),
    );
  }

  // ─── أزرار الإجراءات ──────────────────────────────────────
  Widget _buildActionButtons(BuildContext ctx, ProductModel ad) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 16, end: 16, top: 16),
      child: Column(
        children: [
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton.icon(
              onPressed: () => _confirmToggle(ctx, ad),
              style: ElevatedButton.styleFrom(
                backgroundColor:
                    ad.isActive ? AppColors.warning : AppColors.success,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
                elevation: 0,
              ),
              icon: Icon(
                ad.isActive
                    ? Icons.block_rounded
                    : Icons.check_circle_outline_rounded,
                size: 20,
              ),
              label: Text(
                ad.isActive ? 'تعطيل الإعلان' : 'تفعيل الإعلان',
                style: GoogleFonts.cairo(
                    fontSize: 15, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: OutlinedButton.icon(
              onPressed: () => _confirmDelete(ctx, ad),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.error,
                side: const BorderSide(color: AppColors.error, width: 1.5),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
              ),
              icon: const Icon(Icons.delete_forever_rounded,
                  size: 20, color: AppColors.error),
              label: Text(
                'حذف الإعلان نهائيًا',
                style: GoogleFonts.cairo(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: AppColors.error,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─── مساعدات UI ───────────────────────────────────────────
  Widget _sectionTitle(String title) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 18,
          decoration: BoxDecoration(
            color: AppColors.accent,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          title,
          style: GoogleFonts.cairo(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: AppColors.primary,
          ),
        ),
      ],
    );
  }

  Widget _infoRow(IconData icon, String label, String value,
      {bool small = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: AppColors.accent),
          const SizedBox(width: 8),
          Text(
            '$label: ',
            style: GoogleFonts.cairo(
              fontSize: 13,
              color: Colors.grey[500],
              fontWeight: FontWeight.w500,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: GoogleFonts.cairo(
                fontSize: small ? 11 : 13,
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
              ),
              overflow: TextOverflow.ellipsis,
              maxLines: small ? 2 : 1,
            ),
          ),
        ],
      ),
    );
  }
}
