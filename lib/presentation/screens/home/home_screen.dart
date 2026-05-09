import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/syrian_governorates.dart';
import '../../../core/utils/debouncer.dart';
import '../../../data/models/product_model.dart';
import '../../cubits/home_cubit.dart';
import '../../cubits/home_state.dart'; // ignore: unused_import
import '../../widgets/syrian_flag_widget.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: _HomeAppBar(),
      body: const _HomeBody(),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/auth/phone'),
        backgroundColor: AppColors.accent,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text(
          'أضف إعلان',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}

// ─── AppBar ───────────────────────────────────────────────────────────────────

class _HomeAppBar extends StatelessWidget implements PreferredSizeWidget {
  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: AppColors.primary,
      title: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SyrianFlagWidget(width: 32, height: 22, animated: false, showShadow: false),
          SizedBox(width: 10),
          Text(
            'أشيائي',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 20,
            ),
          ),
        ],
      ),
      centerTitle: true,
      actions: [
        IconButton(
          icon: const Icon(Icons.admin_panel_settings_outlined, color: Colors.white70),
          tooltip: 'لوحة الإدارة',
          onPressed: () => context.push('/admin/login'),
        ),
      ],
    );
  }
}

// ─── Body ─────────────────────────────────────────────────────────────────────

class _HomeBody extends StatelessWidget {
  const _HomeBody();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeCubit, HomeState>(
      builder: (context, state) {
        if (state is HomeLoading) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.accent),
          );
        }

        if (state is HomeError) {
          return _ErrorView(
            message: state.message,
            errorCode: state.errorCode,
            onRetry: () => context.read<HomeCubit>().loadProducts(),
          );
        }

        if (state is HomeLoaded) {
          return _LoadedView(state: state);
        }

        return const Center(
          child: CircularProgressIndicator(color: AppColors.accent),
        );
      },
    );
  }
}

// ─── Loaded View ──────────────────────────────────────────────────────────────

class _LoadedView extends StatelessWidget {
  final HomeLoaded state;

  const _LoadedView({required this.state});

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: AppColors.accent,
      onRefresh: () => context.read<HomeCubit>().refreshProducts(),
      child: CustomScrollView(
        slivers: [
          // شريط البحث
          SliverToBoxAdapter(child: _SearchBar(state: state)),

          // فلتر المحافظات
          SliverToBoxAdapter(child: _GovernoratesFilter(state: state)),

          // فلتر الفئات
          SliverToBoxAdapter(child: _CategoriesFilter(state: state)),

          // المنتجات المميزة
          if (state.featured.isNotEmpty) ...[
            const SliverToBoxAdapter(child: _SectionTitle(title: 'مميزة')),
            SliverToBoxAdapter(child: _FeaturedList(featured: state.featured)),
          ],

          // عنوان القائمة الرئيسية
          const SliverToBoxAdapter(child: _SectionTitle(title: 'جميع الإعلانات')),

          // قائمة المنتجات
          if (state.products.isEmpty)
            const SliverToBoxAdapter(child: _EmptyState())
          else
            _ResponsiveProductGrid(products: state.products),

          const SliverToBoxAdapter(child: SizedBox(height: 80)),
        ],
      ),
    );
  }
}

// ─── Responsive Product Grid ──────────────────────────────────────────────────

class _ResponsiveProductGrid extends StatelessWidget {
  final List<ProductModel> products;

  const _ResponsiveProductGrid({required this.products});

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      sliver: SliverLayoutBuilder(
        builder: (context, constraints) {
          final double width = constraints.crossAxisExtent;
          int crossAxisCount = 2;
          double aspectRatio = 0.72;

          if (width > 1200) {
            crossAxisCount = 5;
            aspectRatio = 0.85;
          } else if (width > 900) {
            crossAxisCount = 4;
            aspectRatio = 0.8;
          } else if (width > 600) {
            crossAxisCount = 3;
            aspectRatio = 0.75;
          }

          return SliverGrid(
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: crossAxisCount,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: aspectRatio,
            ),
            delegate: SliverChildBuilderDelegate(
              (_, i) => _ProductCard(product: products[i]),
              childCount: products.length,
            ),
          );
        },
      ),
    );
  }
}

// ─── Search Bar ───────────────────────────────────────────────────────────────

class _SearchBar extends StatefulWidget {
  final HomeLoaded state;

  const _SearchBar({required this.state});

  @override
  State<_SearchBar> createState() => _SearchBarState();
}

class _SearchBarState extends State<_SearchBar> {
  final _ctrl = TextEditingController();
  final _debouncer = Debouncer(milliseconds: 500);

  @override
  void dispose() {
    _ctrl.dispose();
    _debouncer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
      child: TextField(
        controller: _ctrl,
        textDirection: TextDirection.rtl,
        decoration: InputDecoration(
          hintText: 'ابحث عن إعلان...',
          hintStyle: TextStyle(color: Colors.grey[400], fontSize: 14),
          prefixIcon: const Icon(Icons.search, color: AppColors.accent),
          suffixIcon: _ctrl.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear, size: 18),
                  onPressed: () {
                    _ctrl.clear();
                    context.read<HomeCubit>().search('');
                    setState(() {});
                  },
                )
              : null,
          filled: true,
          fillColor: Colors.white,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
        ),
        onChanged: (v) {
          setState(() {}); // لتحديث أيقونة الـ clear فوراً
          _debouncer.run(() {
            if (context.mounted) {
              context.read<HomeCubit>().search(v);
            }
          });
        },
      ),
    );
  }
}

// ─── Governorates Filter ──────────────────────────────────────────────────────

class _GovernoratesFilter extends StatelessWidget {
  final HomeLoaded state;

  const _GovernoratesFilter({required this.state});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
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
              style: TextStyle(
                fontSize: 12,
                color: isSelected ? Colors.white : AppColors.primary,
                fontWeight:
                    isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
            selected: isSelected,
            onSelected: (_) => context
                .read<HomeCubit>()
                .filterByGovernorate(gov['name']!),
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
    );
  }
}

// ─── Categories Filter ────────────────────────────────────────────────────────

class _CategoriesFilter extends StatelessWidget {
  final HomeLoaded state;

  const _CategoriesFilter({required this.state});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 40,
      margin: const EdgeInsets.only(top: 8),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        itemCount: ProductCategory.values.length + 1,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final isAll = i == 0;
          final category = isAll ? null : ProductCategory.values[i - 1];
          final label = isAll ? 'الكل' : category!.label;
          final emoji = isAll ? '🏷️' : category!.emoji;
          final isSelected = state.selectedCategory == label;

          return FilterChip(
            label: Text(
              '$emoji $label',
              style: TextStyle(
                fontSize: 12,
                color: isSelected ? Colors.white : AppColors.primary,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
            selected: isSelected,
            onSelected: (_) =>
                context.read<HomeCubit>().filterByCategory(label),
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
    );
  }
}

// ─── Featured List ────────────────────────────────────────────────────────────

class _FeaturedList extends StatelessWidget {
  final List<ProductModel> featured;

  const _FeaturedList({required this.featured});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 160,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        itemCount: featured.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (_, i) => _FeaturedCard(product: featured[i]),
      ),
    );
  }
}

class _FeaturedCard extends StatelessWidget {
  final ProductModel product;

  const _FeaturedCard({required this.product});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 200,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.08),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
            child: Container(
              height: 90,
              color: Colors.grey[100],
              child: product.firstImage != null
                  ? Image.network(
                      product.firstImage!,
                      fit: BoxFit.cover,
                      width: double.infinity,
                      errorBuilder: (_, __, ___) => const Icon(
                        Icons.image_outlined,
                        size: 40,
                        color: Colors.grey,
                      ),
                    )
                  : const Center(
                      child: Icon(Icons.image_outlined,
                          size: 40, color: Colors.grey),
                    ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  product.formattedPrice,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.accent,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Section Title ────────────────────────────────────────────────────────────

class _SectionTitle extends StatelessWidget {
  final String title;

  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
      child: Row(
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
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Product Card ─────────────────────────────────────────────────────────────

class _ProductCard extends StatelessWidget {
  final ProductModel product;

  const _ProductCard({required this.product});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.06),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // صورة المنتج
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
            child: Container(
              height: 110,
              color: Colors.grey[100],
              child: product.firstImage != null
                  ? Image.network(
                      product.firstImage!,
                      fit: BoxFit.cover,
                      width: double.infinity,
                      errorBuilder: (_, __, ___) => const Center(
                        child: Icon(Icons.image_outlined,
                            size: 40, color: Colors.grey),
                      ),
                    )
                  : const Center(
                      child: Icon(Icons.image_outlined,
                          size: 40, color: Colors.grey),
                    ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  product.formattedPrice,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.accent,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.location_on_outlined,
                        size: 12, color: Colors.grey),
                    const SizedBox(width: 2),
                    Expanded(
                      child: Text(
                        '${SyrianGovernorates.emojiFor(product.governorate)} ${product.governorate}',
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey[500],
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Empty State ──────────────────────────────────────────────────────────────

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 60),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.search_off_rounded, size: 64, color: Colors.grey[300]),
          const SizedBox(height: 16),
          Text(
            'لا توجد إعلانات مطابقة',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[400],
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Error View ───────────────────────────────────────────────────────────────

class _ErrorView extends StatelessWidget {
  final String message;
  final String? errorCode;
  final VoidCallback onRetry;

  const _ErrorView({
    required this.message,
    this.errorCode,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    // تحديد الأيقونة بناءً على كود الخطأ أو محتوى الرسالة كخيار احتياطي
    final bool isDatabaseError = errorCode == 'failed-precondition' ||
        errorCode == 'permission-denied' ||
        message.contains('فهرس') ||
        message.contains('قاعدة');
    
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isDatabaseError ? Icons.storage_rounded : Icons.wifi_off_rounded,
              size: 64,
              color: AppColors.error,
            ),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: Colors.grey[600], height: 1.5),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: onRetry,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.accent,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('إعادة المحاولة'),
            ),
          ],
        ),
      ),
    );
  }
}
