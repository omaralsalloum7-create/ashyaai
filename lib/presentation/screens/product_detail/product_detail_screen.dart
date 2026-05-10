import 'package:cached_network_image/cached_network_image.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/utils/whatsapp_launcher.dart';
import '../../../data/models/product_model.dart';
import '../../../data/repositories/chat_repository.dart';
import '../../../data/repositories/product_repository.dart';

class ProductDetailScreen extends StatefulWidget {
  final String productId;

  const ProductDetailScreen({super.key, required this.productId});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  ProductModel? _product;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadProduct();
  }

  Future<void> _loadProduct() async {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final product =
          await ProductRepository().getProductById(widget.productId);
      if (!mounted) return;

      if (product == null) {
        setState(() {
          _error = 'لم يُعثر على المنتج.';
          _isLoading = false;
        });
        return;
      }

      setState(() {
        _product = product;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'فشل تحميل المنتج: $e';
        _isLoading = false;
      });
    }
  }

  Future<void> _sendQuickMessage() async {
    final product = _product;
    if (product == null) return;

    final message = 'مرحباً، هل هذا المنتج "${product.title}" لا يزال متوفراً؟';
    // Clean phone number and launch WhatsApp
    final cleanPhone = product.phoneNumber.replaceAll(RegExp(r'[^\d]'), '');
    await WhatsAppLauncher.launch(cleanPhone, message);
  }

  Future<void> _openChat() async {
    final product = _product;
    if (product == null) return;

    // Check if user is logged in
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) {
      // Redirect to auth if not logged in
      if (mounted) {
        context.push('/auth');
      }
      return;
    }

    // Cannot chat with yourself
    if (currentUser.uid == product.userId) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'لا يمكنك محادثة نفسك',
              style: GoogleFonts.cairo(),
            ),
            backgroundColor: AppColors.error,
          ),
        );
      }
      return;
    }

    // Show loading
    if (mounted) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => const Center(
          child: CircularProgressIndicator(color: AppColors.accent),
        ),
      );
    }

    try {
      // Get or create chat with product owner
      final chatRepository = ChatRepository();
      final chat = await chatRepository.getOrCreateChat(
        currentUserId: currentUser.uid,
        otherUserId: product.userId,
        otherUserName: 'بائع',
      );

      // Close loading dialog
      if (mounted) {
        Navigator.of(context).pop();
      }

      // Navigate to chat room
      if (mounted) {
        context.push('/chat/${chat.id}');
      }
    } catch (e) {
      // Close loading dialog
      if (mounted) {
        Navigator.of(context).pop();
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'فشل فتح المحادثة',
              style: GoogleFonts.cairo(),
            ),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Loading state
    if (_isLoading) {
      return Scaffold(
        backgroundColor: AppColors.darkBg,
        appBar: AppBar(
          backgroundColor: AppColors.darkCard,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
            onPressed: () => context.pop(),
          ),
          title: Text(
            'تفاصيل المنتج',
            style: GoogleFonts.cairo(color: Colors.white, fontSize: 18),
          ),
          centerTitle: true,
        ),
        body: const Center(
          child: CircularProgressIndicator(color: AppColors.accent),
        ),
      );
    }

// Error state
    if (_error != null || _product == null) {
      return Scaffold(
        backgroundColor: AppColors.darkBg,
        appBar: AppBar(
          backgroundColor: AppColors.darkCard,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
            onPressed: () => context.pop(),
          ),
          title: Text(
            'تفاصيل المنتج',
            style: GoogleFonts.cairo(color: Colors.white, fontSize: 18),
          ),
          centerTitle: true,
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
                  _error ?? 'المنتج غير موجود.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.cairo(
                    fontSize: 15,
                    color: AppColors.darkTextSecondary,
                  ),
                ),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: _loadProduct,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.accent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(Icons.refresh_rounded, color: Colors.white),
                  label: Text(
                    'إعادة المحاولة',
                    style: GoogleFonts.cairo(color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final product = _product!;

    return Scaffold(
      backgroundColor: AppColors.darkBg,
      body: CustomScrollView(
        slivers: [
          // App Bar with image
          SliverAppBar(
            expandedHeight: 300,
            pinned: true,
            backgroundColor: AppColors.darkCard,
            leading: Container(
              margin: const EdgeInsets.all(8),
              decoration: const BoxDecoration(
                color: Colors.black38,
                shape: BoxShape.circle,
              ),
              child: IconButton(
                icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
                onPressed: () => context.pop(),
              ),
            ),
            actions: [
              Container(
                margin: const EdgeInsets.all(8),
                decoration: const BoxDecoration(
                  color: Colors.black38,
                  shape: BoxShape.circle,
                ),
                child: IconButton(
                  icon: const Icon(Icons.favorite_border, color: Colors.white),
                  onPressed: () {
                    // TODO: Add to favorites
                  },
                ),
              ),
              Container(
                margin: const EdgeInsets.all(8),
                decoration: const BoxDecoration(
                  color: Colors.black38,
                  shape: BoxShape.circle,
                ),
                child: IconButton(
                  icon: const Icon(Icons.share, color: Colors.white),
                  onPressed: () {
                    // TODO: Share product
                  },
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: _buildImageGallery(product),
            ),
          ),

          // Product Info
          SliverToBoxAdapter(child: _buildProductInfo(product)),

          // Publisher Card
          SliverToBoxAdapter(child: _buildPublisherCard(product)),

          // Bottom spacing for fixed buttons
          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),

      // Fixed Bottom Action Buttons
      bottomNavigationBar: _buildBottomActions(product),
    );
  }

  // Image Gallery with PageView
  Widget _buildImageGallery(ProductModel product) {
    if (product.images.isEmpty) {
      return Container(
        color: AppColors.darkCard,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.image_not_supported_outlined,
                size: 80,
                color: AppColors.darkTextSecondary,
              ),
              const SizedBox(height: 8),
              Text(
                'لا توجد صور',
                style: GoogleFonts.cairo(color: AppColors.darkTextSecondary),
              ),
            ],
          ),
        ),
      );
    }

    return Stack(
      children: [
        PageView.builder(
          itemCount: product.images.length,
          itemBuilder: (context, index) => CachedNetworkImage(
            imageUrl: product.images[index],
            fit: BoxFit.cover,
            placeholder: (_, __) => Container(
              color: AppColors.darkCard,
              child: const Center(
                child: CircularProgressIndicator(color: AppColors.accent),
              ),
            ),
            errorWidget: (_, __, ___) => Container(
              color: AppColors.darkCard,
              child: const Icon(
                Icons.broken_image,
                size: 50,
                color: AppColors.darkTextSecondary,
              ),
            ),
          ),
        ),
        // Image indicator
        if (product.images.length > 1)
          Positioned(
            bottom: 16,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                product.images.length,
                (index) => Container(
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: Colors.white54,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  // Product Information Card
  Widget _buildProductInfo(ProductModel product) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.darkCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.darkBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title
          Text(
            product.title,
            style: GoogleFonts.cairo(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppColors.darkTextPrimary,
            ),
          ),

          const SizedBox(height: 12),

          // Price with currency
          Row(
            children: [
              Text(
                product.formattedPrice,
                style: GoogleFonts.cairo(
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                  color: AppColors.accent,
                ),
              ),
              const Spacer(),
              // Condition badge
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: product.condition.label == 'جديد'
                      ? Colors.green.withOpacity(0.2)
                      : AppColors.accent.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  product.condition.label,
                  style: GoogleFonts.cairo(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: product.condition.label == 'جديد'
                        ? Colors.green
                        : AppColors.accent,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Category & Location
          Row(
            children: [
              _buildInfoChip(Icons.category_outlined, product.category.label),
              const SizedBox(width: 8),
              _buildInfoChip(Icons.location_on_outlined, product.governorate),
            ],
          ),

          const Divider(height: 32, color: AppColors.darkBorder),

          // Description
          Text(
            'الوصف',
            style: GoogleFonts.cairo(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.darkTextPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            product.description.isNotEmpty
                ? product.description
                : 'لا يوجد وصف',
            style: GoogleFonts.cairo(
              fontSize: 14,
              color: AppColors.darkTextSecondary,
              height: 1.6,
            ),
          ),

          const Divider(height: 32, color: AppColors.darkBorder),

          // Published date
          Row(
            children: [
              const Icon(
                Icons.calendar_today_outlined,
                size: 16,
                color: AppColors.darkTextSecondary,
              ),
              const SizedBox(width: 8),
              Text(
                'تاريخ النشر: ${_formatDate(product.createdAt)}',
                style: GoogleFonts.cairo(
                  fontSize: 12,
                  color: AppColors.darkTextSecondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.darkAccent.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.darkAccent),
          const SizedBox(width: 6),
          Text(
            label,
            style: GoogleFonts.cairo(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.darkAccent,
            ),
          ),
        ],
      ),
    );
  }

  // Publisher Card with View Profile button
  Widget _buildPublisherCard(ProductModel product) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.darkCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.darkBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // Publisher Avatar
              CircleAvatar(
                radius: 28,
                backgroundColor: AppColors.accent.withOpacity(0.2),
                child: const Icon(
                  Icons.person,
                  size: 28,
                  color: AppColors.accent,
                ),
              ),
              const SizedBox(width: 12),
              // Publisher Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'البائع',
                      style: GoogleFonts.cairo(
                        fontSize: 12,
                        color: AppColors.darkTextSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      product.userId.isNotEmpty
                          ? product.userId.substring(0, 8)
                          : 'بائع',
                      style: GoogleFonts.cairo(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.darkTextPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              // View Profile Button
              ElevatedButton(
                onPressed: () {
                  // Navigate to publisher's profile with their ads
                  context.push('/profile/${product.userId}');
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.accent.withOpacity(0.2),
                  foregroundColor: AppColors.accent,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                ),
                child: Text(
                  'عرض الملف',
                  style: GoogleFonts.cairo(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Fixed Bottom Action Buttons
  Widget _buildBottomActions(ProductModel product) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        color: AppColors.darkCard,
        border: Border(
          top: BorderSide(color: AppColors.darkBorder),
        ),
      ),
      child: SafeArea(
        child: Row(
          children: [
            // Quick Message Button
            Expanded(
              child: Container(
                height: 52,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppColors.accent,
                    width: 1.5,
                  ),
                ),
                child: ElevatedButton.icon(
                  onPressed: _sendQuickMessage,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    foregroundColor: AppColors.accent,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: const Icon(Icons.chat_bubble_outline, size: 20),
                  label: Text(
                    'سؤال',
                    style: GoogleFonts.cairo(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            // Chat Button (Primary)
            Expanded(
              flex: 2,
              child: Container(
                height: 52,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.accent.withOpacity(0.3),
                      blurRadius: 15,
                      spreadRadius: 1,
                    ),
                  ],
                ),
                child: ElevatedButton.icon(
                  onPressed: _openChat,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.accent,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: const Icon(Icons.chat_rounded, size: 20),
                  label: Text(
                    'مراسلة',
                    style: GoogleFonts.cairo(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}
