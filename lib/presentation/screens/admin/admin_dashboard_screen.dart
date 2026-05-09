import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/syrian_governorates.dart';
import '../../../core/utils/debouncer.dart';
import '../../../data/models/product_model.dart';
import '../../cubits/admin_cubit.dart';
import '../../cubits/admin_state.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  final _debouncer = Debouncer(milliseconds: 500);

  static const List<Map<String, String>> _categories = [
    {'name': 'الكل', 'emoji': '🏷️'},
    {'name': 'إلكترونيات', 'emoji': '💻'},
    {'name': 'ملابس', 'emoji': '👕'},
    {'name': 'أثاث', 'emoji': '🪑'},
    {'name': 'سيارات', 'emoji': '🚗'},
    {'name': 'هواتف', 'emoji': '📱'},
    {'name': 'رياضة', 'emoji': '⚽'},
    {'name': 'أخرى', 'emoji': '📦'},
  ];

  static const List<String> _statusOptions = ['الكل', 'نشط', 'معطل'];

  @override
  void initState() {
    super.initState();
    context.read<AdminCubit>().loadAllAds();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _debouncer.dispose();
    super.dispose();
  }

  Future<void> _confirmDelete(BuildContext ctx, ProductModel ad) async {
    final cubit = ctx.read<AdminCubit>();
    final confirmed = await showDialog<bool>(
      context: ctx,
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

    if (confirmed == true) {
      cubit.deleteAd(ad.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: _buildAppBar(context),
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
        },
        builder: (ctx, state) {
          if (state is AdminLoading) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.accent),
            );
          }
          if (state is AdminError) {
            return _buildErrorState(ctx, state.message);
          }
          if (state is AdminLoaded) {
            return _buildLoadedBody(ctx, state);
          }
          return const Center(
            child: CircularProgressIndicator(color: AppColors.accent),
          );
        },
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: AppColors.primary,
      title: Text(
        'لوحة تحكم المشرف',
        style: GoogleFonts.cairo(
          color: Colors.white,
          fontSize: 19,
          fontWeight: FontWeight.bold,
        ),
      ),
      centerTitle: true,
      actions: [
        IconButton(
          icon: const Icon(Icons.logout_rounded, color: Colors.white),
          tooltip: 'تسجيل الخروج',
          onPressed: () async {
            final confirmed = await showDialog<bool>(
              context: context,
              builder: (dialogCtx) => AlertDialog(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18)),
                title: Text('تسجيل الخروج',
                    style: GoogleFonts.cairo(fontWeight: FontWeight.bold)),
                content: Text('هل تريد تسجيل الخروج من لوحة التحكم؟',
                    style: GoogleFonts.cairo()),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(dialogCtx, false),
                    child: Text('إلغاء',
                        style: GoogleFonts.cairo(color: AppColors.primary)),
                  ),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(dialogCtx, true),
                    style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary),
                    child: Text('خروج',
                        style: GoogleFonts.cairo(color: Colors.white)),
                  ),
                ],
              ),
            );
            if (confirmed == true && context.mounted) {
              await context.read<AdminCubit>().logout();
              if (context.mounted) context.go('/admin/login');
            }
          },
        ),
      ],
    );
  }

  Widget _buildLoadedBody(BuildContext ctx, AdminLoaded state) {
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(child: _buildStatsRow(state.stats)),
        SliverToBoxAdapter(child: _buildSearchBar(ctx, state)),
        SliverToBoxAdapter(child: _buildGovernoratesFilter(ctx, state)),
        SliverToBoxAdapter(child: _buildCategoriesFilter(ctx, state)),
        SliverToBoxAdapter(child: _buildStatusFilter(ctx, state)),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsetsDirectional.only(
                start: 16, end: 16, top: 8, bottom: 4),
            child: Row(
              children: [
                Container(
                  width: 4,
                  height: 20,
                  decoration: BoxDecoration(
                    color: AppColors.accent,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'الإعلانات',
                  style: GoogleFonts.cairo(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.accent.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '${state.filteredAds.length}',
                    style: GoogleFonts.cairo(
                      fontSize: 12,
                      color: AppColors.accent,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (state.filteredAds.isEmpty)
          SliverToBoxAdapter(child: _buildEmptyState())
        else
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (_, i) => _buildAdCard(ctx, state.filteredAds[i]),
              childCount: state.filteredAds.length,
            ),
          ),
        const SliverToBoxAdapter(child: SizedBox(height: 32)),
      ],
    );
  }

  Widget _buildStatsRow(AdminStats stats) {
    return Container(
      color: AppColors.primary,
      padding: const EdgeInsetsDirectional.only(
          start: 16, end: 16, top: 12, bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'نظرة عامة',
            style: GoogleFonts.cairo(color: Colors.white70, fontSize: 13),
          ),
          const SizedBox(height: 12),
          LayoutBuilder(builder: (context, constraints) {
            final isWide = constraints.maxWidth > 600;
            return Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                _statCard('الكل', stats.totalAds.toString(),
                    Icons.inventory_2_outlined, Colors.white, isWide),
                _statCard(
                    'نشطة',
                    stats.activeAds.toString(),
                    Icons.check_circle_outline_rounded,
                    AppColors.success,
                    isWide),
                _statCard('معطلة', stats.inactiveAds.toString(),
                    Icons.block_rounded, AppColors.error, isWide),
                _statCard('مستخدمون', stats.totalUsers.toString(),
                    Icons.people_alt_outlined, AppColors.gold, isWide),
              ],
            );
          }),
        ],
      ),
    );
  }

  Widget _statCard(
      String label, String value, IconData icon, Color iconColor, bool isWide) {
    return Container(
      width: isWide ? 140 : (MediaQuery.of(context).size.width - 42) / 2,
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border:
            Border.all(color: Colors.white.withValues(alpha: 0.12), width: 1),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: iconColor, size: 22),
          const SizedBox(height: 4),
          Text(
            value,
            style: GoogleFonts.cairo(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              color: Colors.white,
            ),
          ),
          Text(
            label,
            style: GoogleFonts.cairo(fontSize: 10, color: Colors.white60),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar(BuildContext ctx, AdminLoaded state) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 16, end: 16, top: 16),
      child: TextField(
        controller: _searchCtrl,
        textDirection: TextDirection.rtl,
        style: GoogleFonts.cairo(fontSize: 14),
        onChanged: (v) {
          setState(() {});
          _debouncer.run(() {
            if (mounted) {
              ctx.read<AdminCubit>().searchAds(v);
            }
          });
        },
        decoration: InputDecoration(
          hintText: 'ابحث بعنوان الإعلان...',
          hintStyle: GoogleFonts.cairo(color: Colors.grey[400], fontSize: 14),
          prefixIcon: const Icon(Icons.search, color: AppColors.accent),
          suffixIcon: _searchCtrl.text.isNotEmpty
              ? IconButton(
                  icon: Icon(Icons.clear, color: Colors.grey[400], size: 18),
                  onPressed: () {
                    _searchCtrl.clear();
                    ctx.read<AdminCubit>().searchAds('');
                    setState(() {});
                  },
                )
              : null,
        ),
      ),
    );
  }

  Widget _buildGovernoratesFilter(BuildContext ctx, AdminLoaded state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.only(
              start: 16, end: 16, top: 14, bottom: 6),
          child: Text(
            'المحافظة',
            style: GoogleFonts.cairo(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: AppColors.primary.withValues(alpha: 0.7),
            ),
          ),
        ),
        SizedBox(
          height: 38,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            itemCount: SyrianGovernorates.governorates.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (_, i) {
              final gov = SyrianGovernorates.governorates[i];
              final isSelected = state.selectedGovernorate == gov['name'];
              return FilterChip(
                label: Text(
                  '${gov['emoji']} ${gov['name']}',
                  style: GoogleFonts.cairo(
                    fontSize: 12,
                    fontWeight:
                        isSelected ? FontWeight.bold : FontWeight.normal,
                    color: isSelected ? Colors.white : AppColors.primary,
                  ),
                ),
                selected: isSelected,
                onSelected: (_) =>
                    ctx.read<AdminCubit>().filterAds(governorate: gov['name']),
                selectedColor: AppColors.accent,
                backgroundColor: Colors.white,
                checkmarkColor: Colors.white,
                showCheckmark: false,
                side: BorderSide(
                  color: isSelected
                      ? AppColors.accent
                      : AppColors.primary.withValues(alpha: 0.15),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 4),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildCategoriesFilter(BuildContext ctx, AdminLoaded state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.only(
              start: 16, end: 16, top: 10, bottom: 6),
          child: Text(
            'التصنيف',
            style: GoogleFonts.cairo(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: AppColors.primary.withValues(alpha: 0.7),
            ),
          ),
        ),
        SizedBox(
          height: 38,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            itemCount: _categories.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (_, i) {
              final cat = _categories[i];
              final isSelected = state.selectedCategory == cat['name'];
              return FilterChip(
                label: Text(
                  '${cat['emoji']} ${cat['name']}',
                  style: GoogleFonts.cairo(
                    fontSize: 12,
                    fontWeight:
                        isSelected ? FontWeight.bold : FontWeight.normal,
                    color: isSelected ? Colors.white : AppColors.primary,
                  ),
                ),
                selected: isSelected,
                onSelected: (_) =>
                    ctx.read<AdminCubit>().filterAds(category: cat['name']),
                selectedColor: AppColors.primary,
                backgroundColor: Colors.white,
                checkmarkColor: Colors.white,
                showCheckmark: false,
                side: BorderSide(
                  color: isSelected
                      ? AppColors.primary
                      : AppColors.primary.withValues(alpha: 0.15),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 4),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildStatusFilter(BuildContext ctx, AdminLoaded state) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(
          start: 16, end: 16, top: 10, bottom: 6),
      child: Row(
        children: [
          Text(
            'الحالة:',
            style: GoogleFonts.cairo(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: AppColors.primary.withValues(alpha: 0.7),
            ),
          ),
          const SizedBox(width: 12),
          ..._statusOptions.map((s) {
            final isSelected = state.selectedStatus == s;
            final Color selectedColor;
            if (s == 'نشط') {
              selectedColor = AppColors.success;
            } else if (s == 'معطل') {
              selectedColor = AppColors.error;
            } else {
              selectedColor = AppColors.primary;
            }
            return Padding(
              padding: const EdgeInsetsDirectional.only(end: 8),
              child: FilterChip(
                label: Text(
                  s,
                  style: GoogleFonts.cairo(
                    fontSize: 12,
                    fontWeight:
                        isSelected ? FontWeight.bold : FontWeight.normal,
                    color: isSelected ? Colors.white : AppColors.primary,
                  ),
                ),
                selected: isSelected,
                onSelected: (_) => ctx.read<AdminCubit>().filterAds(status: s),
                selectedColor: selectedColor,
                backgroundColor: Colors.white,
                checkmarkColor: Colors.white,
                showCheckmark: false,
                side: BorderSide(
                  color: isSelected
                      ? selectedColor
                      : AppColors.primary.withValues(alpha: 0.15),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 6),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildAdCard(BuildContext ctx, ProductModel ad) {
    final cubitState = ctx.watch<AdminCubit>().state;
    final isLoading =
        cubitState is AdminActionLoading && cubitState.adId == ad.id;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: ad.isActive
              ? Colors.transparent
              : AppColors.error.withValues(alpha: 0.3),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.06),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: InkWell(
        onTap: () => context.go('/admin/ad/${ad.id}'),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  width: 72,
                  height: 72,
                  child: ad.firstImage != null
                      ? CachedNetworkImage(
                          imageUrl: ad.firstImage!,
                          fit: BoxFit.cover,
                          placeholder: (_, __) =>
                              Container(color: Colors.grey[100]),
                          errorWidget: (_, __, ___) => Container(
                            color: Colors.grey[100],
                            child: const Icon(Icons.image_not_supported,
                                color: Colors.grey),
                          ),
                        )
                      : Container(
                          color: Colors.grey[100],
                          child: const Icon(Icons.image_not_supported,
                              color: Colors.grey),
                        ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            ad.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.cairo(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: ad.isActive
                                ? AppColors.success.withValues(alpha: 0.1)
                                : AppColors.error.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            ad.isActive ? 'نشط' : 'معطل',
                            style: GoogleFonts.cairo(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: ad.isActive
                                  ? AppColors.success
                                  : AppColors.error,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      ad.formattedPrice,
                      style: GoogleFonts.cairo(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.accent,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(Icons.location_on_outlined,
                            size: 12, color: Colors.grey[400]),
                        const SizedBox(width: 2),
                        Text(
                          '${SyrianGovernorates.emojiFor(ad.governorate)} ${ad.governorate}',
                          style: GoogleFonts.cairo(
                            fontSize: 11,
                            color: Colors.grey[500],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Icon(
                          Icons.category_outlined,
                          size: 12,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(width: 2),
                        Text(
                          ad.category.name,
                          style: GoogleFonts.cairo(
                            fontSize: 11,
                            color: Colors.grey[500],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Icon(
                          Icons.category_outlined,
                          size: 12,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(width: 2),
                        Text(
                          ad.category.name,
                          style: GoogleFonts.cairo(
                            fontSize: 11,
                            color: Colors.grey[500],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (isLoading)
                const Padding(
                  padding: EdgeInsets.all(12),
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: AppColors.accent),
                  ),
                )
              else
                Column(
                  children: [
                    IconButton(
                      onPressed: () => ctx
                          .read<AdminCubit>()
                          .toggleAdStatus(ad.id, ad.isActive),
                      icon: Icon(
                        ad.isActive
                            ? Icons.toggle_on_rounded
                            : Icons.toggle_off_rounded,
                        color:
                            ad.isActive ? AppColors.success : Colors.grey[400],
                        size: 30,
                      ),
                      tooltip: ad.isActive ? 'تعطيل' : 'تفعيل',
                      padding: const EdgeInsets.all(4),
                      constraints: const BoxConstraints(),
                    ),
                    const SizedBox(height: 4),
                    IconButton(
                      onPressed: () => _confirmDelete(ctx, ad),
                      icon: const Icon(
                        Icons.delete_outline_rounded,
                        color: AppColors.error,
                        size: 22,
                      ),
                      tooltip: 'حذف',
                      padding: const EdgeInsets.all(4),
                      constraints: const BoxConstraints(),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 60),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.search_off_rounded, size: 64, color: Colors.grey[300]),
          const SizedBox(height: 16),
          Text(
            'لا توجد إعلانات مطابقة',
            style: GoogleFonts.cairo(
                fontSize: 16,
                color: Colors.grey[400],
                fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(BuildContext ctx, String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline_rounded,
                size: 64, color: AppColors.error),
            const SizedBox(height: 16),
            Text(message,
                textAlign: TextAlign.center,
                style:
                    GoogleFonts.cairo(fontSize: 14, color: Colors.grey[600])),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () => ctx.read<AdminCubit>().loadAllAds(),
              icon: const Icon(Icons.refresh_rounded),
              label: Text('إعادة المحاولة', style: GoogleFonts.cairo()),
            ),
          ],
        ),
      ),
    );
  }
}
