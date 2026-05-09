import 'dart:io' as io;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/syrian_governorates.dart';
import '../../../core/services/ad_service.dart';
import '../../cubits/add_ad_cubit.dart';
import '../../cubits/add_ad_state.dart';

class AddAdScreen extends StatefulWidget {
  const AddAdScreen({super.key});

  @override
  State<AddAdScreen> createState() => _AddAdScreenState();
}

class _AddAdScreenState extends State<AddAdScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _priceController = TextEditingController();
  final _whatsappController = TextEditingController();

  String _selectedGovernorate = 'دمشق';
  String _selectedCategory = 'إلكترونيات';
  String _selectedCondition = 'جديد';

  static const List<String> _categories = [
    'إلكترونيات',
    'ملابس',
    'أثاث',
    'سيارات',
    'هواتف',
    'رياضة',
    'أخرى',
  ];

  static const List<String> _conditions = ['جديد', 'شبه جديد', 'مستعمل'];

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _priceController.dispose();
    _whatsappController.dispose();
    super.dispose();
  }

  // ─────────────────────────────────────────────────────────────
  // Submit
  // ─────────────────────────────────────────────────────────────
  void _submit(BuildContext context) {
    if (!_formKey.currentState!.validate()) return;

    final cubit = context.read<AddAdCubit>();
    if (cubit.images.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('يرجى إضافة صورة واحدة على الأقل',
              style: GoogleFonts.cairo()),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    cubit.uploadAd(
      title: _titleController.text.trim(),
      description: _descController.text.trim(),
      price: double.tryParse(_priceController.text.trim()) ?? 0,
      governorate: _selectedGovernorate,
      category: _selectedCategory,
      condition: _selectedCondition,
      whatsappNumber: _whatsappController.text.trim().isEmpty
          ? null
          : _whatsappController.text.trim(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AddAdCubit, AddAdState>(
      listener: (context, state) {
        if (state is AddAdSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('تم نشر إعلانك بنجاح!', style: GoogleFonts.cairo()),
              backgroundColor: AppColors.success,
            ),
          );
          context.read<AddAdCubit>().reset();
          context.go('/');
        } else if (state is AddAdError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message, style: GoogleFonts.cairo()),
              backgroundColor: AppColors.error,
            ),
          );
        }
      },
      builder: (context, state) {
        final isLoading = state is AddAdLoading || state is AddAdUploading;

        return Scaffold(
          backgroundColor: AppColors.surface,
          appBar: _buildAppBar(context),
          body: Stack(
            children: [
              Form(
                key: _formKey,
                child: CustomScrollView(
                  slivers: [
                    // ─── رفع الصور ───────────────────────────
                    SliverToBoxAdapter(
                        child: _buildImagePicker(context, state)),
                    // ─── حقل العنوان ─────────────────────────
                    SliverToBoxAdapter(
                        child: _buildFieldSection(
                      label: 'عنوان الإعلان',
                      child: _buildTextField(
                        controller: _titleController,
                        hint: 'مثال: آيفون 14 برو ماكس - 256 جيجا',
                        maxLength: 80,
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) {
                            return 'العنوان مطلوب';
                          }
                          if (v.trim().length < 5) {
                            return 'العنوان قصير جداً (5 أحرف على الأقل)';
                          }
                          return null;
                        },
                      ),
                    )),
                    // ─── حقل الوصف ──────────────────────────
                    SliverToBoxAdapter(
                        child: _buildFieldSection(
                      label: 'وصف الإعلان',
                      child: _buildTextField(
                        controller: _descController,
                        hint: 'صف حالة المنتج، مميزاته، سبب البيع...',
                        maxLines: 4,
                        maxLength: 500,
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) {
                            return 'الوصف مطلوب';
                          }
                          return null;
                        },
                      ),
                    )),
                    // ─── حقل السعر ──────────────────────────
                    SliverToBoxAdapter(
                        child: _buildFieldSection(
                      label: 'السعر',
                      child: _buildPriceField(),
                    )),
                    // ─── المحافظة ────────────────────────────
                    SliverToBoxAdapter(
                        child: _buildFieldSection(
                      label: 'المحافظة',
                      child: _buildGovernorateDropdown(),
                    )),
                    // ─── الفئة ───────────────────────────────
                    SliverToBoxAdapter(
                        child: _buildFieldSection(
                      label: 'الفئة',
                      child: _buildCategoryDropdown(),
                    )),
                    // ─── الحالة ──────────────────────────────
                    SliverToBoxAdapter(
                        child: _buildFieldSection(
                      label: 'حالة المنتج',
                      child: _buildConditionSelector(),
                    )),
                    // ─── واتساب (اختياري) ────────────────────
                    SliverToBoxAdapter(
                        child: _buildFieldSection(
                      label: 'رقم واتساب للتواصل (اختياري)',
                      child: _buildTextField(
                        controller: _whatsappController,
                        hint: 'مثال: 09XXXXXXXX',
                        keyboardType: TextInputType.phone,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(10),
                        ],
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) return null;
                          if (!RegExp(r'^09\d{8}$').hasMatch(v.trim())) {
                            return 'رقم الهاتف غير صحيح (يبدأ بـ 09)';
                          }
                          return null;
                        },
                      ),
                    )),
                    // ─── زر النشر ───────────────────────────
                    SliverToBoxAdapter(
                        child: _buildSubmitButton(context, state)),
                    // ─── بانر إعلاني ─────────────────────────
                    const SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        child: Center(child: BannerAdWidget()),
                      ),
                    ),
                    const SliverToBoxAdapter(child: SizedBox(height: 32)),
                  ],
                ),
              ),
              // ─── مؤشر التحميل العلوي ─────────────────────
              if (isLoading) _buildLoadingOverlay(state),
            ],
          ),
        );
      },
    );
  }

  // ─────────────────────────────────────────────────────────────
  // AppBar
  // ─────────────────────────────────────────────────────────────
  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: AppColors.primary,
      elevation: 0,
      centerTitle: true,
      title: Text(
        'إضافة إعلان جديد',
        style: GoogleFonts.cairo(
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
        onPressed: () => context.go('/'),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────
  // قسم رفع الصور
  // ─────────────────────────────────────────────────────────────
  Widget _buildImagePicker(BuildContext context, AddAdState state) {
    final images = state is AddAdInitial
        ? state.images
        : state is AddAdError
            ? state.images
            : context.read<AddAdCubit>().images;

    return Container(
      margin: const EdgeInsetsDirectional.only(start: 16, end: 16, top: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.photo_library_outlined,
                  color: AppColors.accent, size: 20),
              const SizedBox(width: 8),
              Text(
                'صور الإعلان',
                style: GoogleFonts.cairo(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.accent.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${images.length}/5',
                  style: GoogleFonts.cairo(
                    fontSize: 12,
                    color: AppColors.accent,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 100,
            child: Row(
              children: [
                // زر الإضافة
                if (images.length < 5)
                  GestureDetector(
                    onTap: () => context.read<AddAdCubit>().pickImages(),
                    child: Container(
                      width: 90,
                      height: 90,
                      margin: const EdgeInsetsDirectional.only(end: 8),
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: AppColors.accent.withValues(alpha: 0.4),
                          width: 1.5,
                          style: BorderStyle.solid,
                        ),
                        borderRadius: BorderRadius.circular(14),
                        color: AppColors.accent.withValues(alpha: 0.04),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.add_photo_alternate_outlined,
                              color: AppColors.accent, size: 28),
                          const SizedBox(height: 4),
                          Text(
                            'إضافة صورة',
                            style: GoogleFonts.cairo(
                              fontSize: 11,
                              color: AppColors.accent,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                // قائمة الصور المختارة
                Expanded(
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsetsDirectional.only(start: 4),
                    itemCount: images.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (ctx, i) => _buildImageThumbnail(
                      context,
                      images[i].path,
                      i,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (images.isEmpty)
            Padding(
              padding: const EdgeInsetsDirectional.only(top: 8),
              child: Text(
                'أضف من 1 إلى 5 صور لإعلانك',
                style: GoogleFonts.cairo(
                  fontSize: 12,
                  color: Colors.grey[400],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildImageThumbnail(BuildContext context, String path, int index) {
    return Stack(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: kIsWeb
              ? Image.network(
                  path,
                  width: 90,
                  height: 90,
                  fit: BoxFit.cover,
                )
              : Image.file(
                  io.File(path),
                  width: 90,
                  height: 90,
                  fit: BoxFit.cover,
                ),
        ),
        PositionedDirectional(
          top: 4,
          start: 4,
          child: GestureDetector(
            onTap: () => context.read<AddAdCubit>().removeImage(index),
            child: Container(
              width: 22,
              height: 22,
              decoration: const BoxDecoration(
                color: AppColors.error,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.close_rounded,
                  color: Colors.white, size: 14),
            ),
          ),
        ),
        if (index == 0)
          PositionedDirectional(
            bottom: 4,
            end: 4,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.accent,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                'رئيسية',
                style: GoogleFonts.cairo(
                  fontSize: 9,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
      ],
    );
  }

  // ─────────────────────────────────────────────────────────────
  // بناء قسم حقل
  // ─────────────────────────────────────────────────────────────
  Widget _buildFieldSection({required String label, required Widget child}) {
    return Container(
      margin: const EdgeInsetsDirectional.only(start: 16, end: 16, top: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: GoogleFonts.cairo(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────
  // حقل نصي عام
  // ─────────────────────────────────────────────────────────────
  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    int? maxLines,
    int? maxLength,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines ?? 1,
      maxLength: maxLength,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      textDirection: TextDirection.rtl,
      style: GoogleFonts.cairo(fontSize: 14, color: AppColors.primary),
      validator: validator,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.cairo(color: Colors.grey[400], fontSize: 13),
        counterStyle: GoogleFonts.cairo(fontSize: 11, color: Colors.grey[400]),
        filled: true,
        fillColor: AppColors.surface,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide:
              BorderSide(color: AppColors.primary.withValues(alpha: 0.12)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide:
              BorderSide(color: AppColors.primary.withValues(alpha: 0.1)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.accent, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.error, width: 1),
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────
  // حقل السعر
  // ─────────────────────────────────────────────────────────────
  Widget _buildPriceField() {
    return TextFormField(
      controller: _priceController,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
      ],
      textDirection: TextDirection.ltr,
      style: GoogleFonts.cairo(fontSize: 14, color: AppColors.primary),
      validator: (v) {
        if (v == null || v.trim().isEmpty) return 'السعر مطلوب';
        final parsed = double.tryParse(v.trim());
        if (parsed == null || parsed <= 0) return 'أدخل سعراً صحيحاً';
        return null;
      },
      decoration: InputDecoration(
        hintText: 'مثال: 500000',
        hintStyle: GoogleFonts.cairo(color: Colors.grey[400], fontSize: 13),
        suffixText: 'ل.س',
        suffixStyle: GoogleFonts.cairo(
          color: AppColors.accent,
          fontWeight: FontWeight.bold,
          fontSize: 14,
        ),
        filled: true,
        fillColor: AppColors.surface,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide:
              BorderSide(color: AppColors.primary.withValues(alpha: 0.12)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide:
              BorderSide(color: AppColors.primary.withValues(alpha: 0.1)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.accent, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.error, width: 1),
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────
  // Dropdown المحافظة
  // ─────────────────────────────────────────────────────────────
  Widget _buildGovernorateDropdown() {
    final govs = SyrianGovernorates.governorates
        .where((g) => g['name'] != 'الكل')
        .toList();

    return DropdownButtonFormField<String>(
      initialValue: _selectedGovernorate,
      decoration: InputDecoration(
        filled: true,
        fillColor: AppColors.surface,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide:
              BorderSide(color: AppColors.primary.withValues(alpha: 0.12)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide:
              BorderSide(color: AppColors.primary.withValues(alpha: 0.1)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.accent, width: 1.5),
        ),
      ),
      style: GoogleFonts.cairo(fontSize: 14, color: AppColors.primary),
      dropdownColor: Colors.white,
      isExpanded: true,
      items: govs
          .map(
            (g) => DropdownMenuItem<String>(
              value: g['name'],
              child: Text(
                '${g['emoji']} ${g['name']}',
                style: GoogleFonts.cairo(fontSize: 14),
              ),
            ),
          )
          .toList(),
      onChanged: (v) {
        if (v != null) setState(() => _selectedGovernorate = v);
      },
    );
  }

  // ─────────────────────────────────────────────────────────────
  // Dropdown الفئة
  // ─────────────────────────────────────────────────────────────
  Widget _buildCategoryDropdown() {
    return DropdownButtonFormField<String>(
      initialValue: _selectedCategory,
      decoration: InputDecoration(
        filled: true,
        fillColor: AppColors.surface,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide:
              BorderSide(color: AppColors.primary.withValues(alpha: 0.12)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide:
              BorderSide(color: AppColors.primary.withValues(alpha: 0.1)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.accent, width: 1.5),
        ),
      ),
      style: GoogleFonts.cairo(fontSize: 14, color: AppColors.primary),
      dropdownColor: Colors.white,
      isExpanded: true,
      items: _categories
          .map(
            (c) => DropdownMenuItem<String>(
              value: c,
              child: Text(c, style: GoogleFonts.cairo(fontSize: 14)),
            ),
          )
          .toList(),
      onChanged: (v) {
        if (v != null) setState(() => _selectedCategory = v);
      },
    );
  }

  // ─────────────────────────────────────────────────────────────
  // اختيار الحالة (جديد / شبه جديد / مستعمل)
  // ─────────────────────────────────────────────────────────────
  Widget _buildConditionSelector() {
    return Row(
      children: _conditions.map((c) {
        final isSelected = _selectedCondition == c;
        Color badgeColor;
        switch (c) {
          case 'جديد':
            badgeColor = AppColors.success;
            break;
          case 'شبه جديد':
            badgeColor = AppColors.gold;
            break;
          default:
            badgeColor = Colors.grey[600]!;
        }

        return Expanded(
          child: GestureDetector(
            onTap: () => setState(() => _selectedCondition = c),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.symmetric(horizontal: 4),
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                color: isSelected ? badgeColor : Colors.transparent,
                border: Border.all(
                  color: isSelected
                      ? badgeColor
                      : AppColors.primary.withValues(alpha: 0.15),
                  width: 1.5,
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                c,
                textAlign: TextAlign.center,
                style: GoogleFonts.cairo(
                  fontSize: 13,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  color: isSelected ? Colors.white : AppColors.primary,
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  // ─────────────────────────────────────────────────────────────
  // زر النشر
  // ─────────────────────────────────────────────────────────────
  Widget _buildSubmitButton(BuildContext context, AddAdState state) {
    final isLoading = state is AddAdLoading || state is AddAdUploading;

    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 16, end: 16, top: 20),
      child: SizedBox(
        width: double.infinity,
        height: 52,
        child: ElevatedButton(
          onPressed: isLoading ? null : () => _submit(context),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.accent,
            disabledBackgroundColor: AppColors.accent.withValues(alpha: 0.5),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            elevation: 0,
          ),
          child: isLoading
              ? Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2.5,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      state is AddAdUploading
                          ? 'جارٍ رفع الصور... ${(state.progress * 100).toInt()}%'
                          : 'جارٍ النشر...',
                      style: GoogleFonts.cairo(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.campaign_rounded, size: 22),
                    const SizedBox(width: 8),
                    Text(
                      'نشر الإعلان',
                      style: GoogleFonts.cairo(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────
  // Loading overlay
  // ─────────────────────────────────────────────────────────────
  Widget _buildLoadingOverlay(AddAdState state) {
    return Positioned.fill(
      child: Container(
        color: Colors.black.withValues(alpha: 0.3),
        child: Center(
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(AppColors.accent),
                ),
                const SizedBox(height: 16),
                Text(
                  state is AddAdUploading
                      ? 'جارٍ رفع الصور...\n${(state.progress * 100).toInt()}%'
                      : 'جارٍ نشر الإعلان...',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.cairo(
                    fontSize: 15,
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
