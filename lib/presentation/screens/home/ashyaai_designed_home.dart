// ignore_for_file: prefer_const_constructors, prefer_const_literals_to_create_immutables, deprecated_member_use, inference_failure_on_function_invocation

import 'dart:io' as io;
import 'dart:ui';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../../../core/constants/app_colors.dart';

class AshyaaiDesignedHome extends StatefulWidget {
  const AshyaaiDesignedHome({super.key});

  @override
  State<AshyaaiDesignedHome> createState() => _AshyaaiDesignedHomeState();
}

class _AshyaaiDesignedHomeState extends State<AshyaaiDesignedHome>
    with SingleTickerProviderStateMixin {
  bool _isModalOpen = false;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // الفئات مع أيقونات (Icon + Label)
  final List<Map<String, dynamic>> _categories = [
    {'label': 'الكل', 'icon': Icons.grid_view_rounded},
    {'label': 'إلكترونيات', 'icon': Icons.phone_android_rounded},
    {'label': 'سيارات', 'icon': Icons.directions_car_rounded},
    {'label': 'عقارات', 'icon': Icons.home_work_rounded},
    {'label': 'ملابس', 'icon': Icons.checkroom_rounded},
    {'label': 'أثاث', 'icon': Icons.chair_rounded},
    {'label': 'هواتف', 'icon': Icons.smartphone_rounded},
    {'label': 'رياضة', 'icon': Icons.sports_soccer_rounded},
    {'label': 'أخرى', 'icon': Icons.more_horiz_rounded},
  ];

  String _activeCategory = 'الكل';
  String _sortBy = 'الأحدث';
  final TextEditingController _searchController = TextEditingController();

  // بيانات تجريبية محلية (Fallback)
  static const List<Map<String, dynamic>> _sampleAds = [
    {
      'id': 'a1',
      'title': 'ثلاجة نوفرست 14 قدم',
      'price': 125000,
      'location': 'دمشق',
      'distance': '3 كم',
      'image': '',
      'images': 3,
      'category': 'أخرى',
      'seller': {'name': 'أحمد', 'avatar': '', 'verified': true},
      'rating': 4.5,
      'condition': 'مستعمل'
    },
    {
      'id': 'a2',
      'title': 'مروحة سقف حديثة',
      'price': 22000,
      'location': 'حلب',
      'distance': '12 كم',
      'image': '',
      'images': 5,
      'category': 'أخرى',
      'seller': {'name': 'سارة', 'avatar': '', 'verified': false},
      'rating': 4.0,
      'condition': 'جديد'
    },
    {
      'id': 'a3',
      'title': 'هاتف سامسونج جالاكسي',
      'price': 68000,
      'location': 'السويداء',
      'distance': '7 كم',
      'image': '',
      'images': 2,
      'category': 'هواتف',
      'seller': {'name': 'مجد', 'avatar': '', 'verified': true},
      'rating': 4.8,
      'condition': 'مستعمل'
    },
    {
      'id': 'a4',
      'title': 'طاولة خشب أنيقة',
      'price': 30000,
      'location': 'حماة',
      'distance': '20 كم',
      'image': '',
      'images': 4,
      'category': 'أثاث',
      'seller': {'name': 'ليلى', 'avatar': '', 'verified': false},
      'rating': 4.2,
      'condition': 'جديد'
    },
    {
      'id': 'a5',
      'title': 'دراجة هوائية جبلية',
      'price': 47000,
      'location': 'اللاذقية',
      'distance': '4 كم',
      'image': '',
      'images': 6,
      'category': 'أخرى',
      'seller': {'name': 'خالد', 'avatar': '', 'verified': true},
      'rating': 4.6,
      'condition': 'مستعمل'
    },
    {
      'id': 'a6',
      'title': 'جاكيت شتوي صناعة يدوية',
      'price': 15000,
      'location': 'درعا',
      'distance': '9 كم',
      'image': '',
      'images': 1,
      'category': 'ملابس',
      'seller': {'name': 'نهى', 'avatar': '', 'verified': false},
      'rating': 4.1,
      'condition': 'جديد'
    },
  ];

  late final AnimationController _animController;
  late final Stream<List<Map<String, dynamic>>> _firestoreStream;
  final List<XFile> _pickedImages = [];
  final _picker = ImagePicker();
  final TextEditingController _locationController = TextEditingController();
  final TextEditingController _titlePublishController = TextEditingController();
  final TextEditingController _pricePublishController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _isModalOpen = false;
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _animController.forward();
    _searchController.addListener(() {
      setState(() {});
    });
    _firestoreStream = _firestore
        .collection('ads')
        .where('is_active', isEqualTo: true)
        .orderBy('created_at', descending: true)
        .limit(40)
        .snapshots()
        .map((snap) => snap.docs.map((d) {
              final data = d.data();
              return {
                'id': d.id,
                'title': data['title'] ?? 'إعلان',
                'price': data['price'] ?? 0,
                'location': data['location'] ?? '',
                'distance': data['distance'] ?? '',
                'image': data['image'] ?? '',
                'category': data['category'] ?? '',
                'images': data['images'] ?? 1,
                'seller': data['seller'] ??
                    {'name': 'بائع', 'avatar': null, 'verified': false},
                'rating': data['rating'] ?? 0.0,
                'condition': data['condition'] ?? 'مستعمل',
              };
            }).toList());
  }

  @override
  void dispose() {
    _animController.dispose();
    _locationController.dispose();
    _searchController.dispose();
    _titlePublishController.dispose();
    _pricePublishController.dispose();
    super.dispose();
  }

  Stream<List<Map<String, dynamic>>> _adsStream() async* {
    try {
      Query q = _firestore.collection('ads').where('is_active', isEqualTo: true);

      if (_activeCategory != 'الكل') {
        q = q.where('category', isEqualTo: _activeCategory);
      }

      q = q.orderBy('created_at', descending: true).limit(40);

      await for (final snap in q.snapshots()) {
        if (snap.docs.isEmpty) {
          yield _sampleAds.where((ad) {
            final matchesCat =
                _activeCategory == 'الكل' || ad['category'] == _activeCategory;
            final matchesSearch = _searchController.text.isEmpty ||
                ad['title']
                    .toString()
                    .toLowerCase()
                    .contains(_searchController.text.toLowerCase());
            return matchesCat && matchesSearch;
          }).toList();
          continue;
        }
        var list = snap.docs.map((d) {
          final data = d.data() as Map<String, dynamic>;
          return {
            'id': d.id,
            'title': data['title'] ?? 'إعلان',
            'price': data['price'] ?? 0,
            'location': data['location'] ?? '',
            'distance': data['distance'] ?? '',
            'image': data['image'] ?? '',
            'category': data['category'] ?? '',
            'images': data['images'] ?? 1,
            'seller': data['seller'] ??
                {'name': 'بائع', 'avatar': null, 'verified': false},
            'rating': data['rating'] ?? 0.0,
            'condition': data['condition'] ?? 'مستعمل',
          };
        }).toList();

        if (_searchController.text.isNotEmpty) {
          list = list
              .where((ad) => ad['title']
                  .toString()
                  .toLowerCase()
                  .contains(_searchController.text.toLowerCase()))
              .toList();
        }
        yield list;
      }
    } catch (_) {
      yield _sampleAds;
    }
  }

  Widget _buildModalTextField({
    required TextEditingController controller,
    required String label,
    TextInputType keyboardType = TextInputType.text,
    bool readOnly = false,
    VoidCallback? onTap,
    Widget? suffixIcon,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      readOnly: readOnly,
      onTap: onTap,
      style: const TextStyle(color: Colors.white, fontSize: 14),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: AppColors.darkTextSecondary, fontSize: 13),
        filled: true,
        fillColor: const Color(0xFF1E1E1E),
        suffixIcon: suffixIcon,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(color: AppColors.darkBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: Colors.orange, width: 1.5),
        ),
      ),
    );
  }

  void _openAddModal() {
    if (_isModalOpen) return;
    setState(() {
      _isModalOpen = true;
    });
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.darkCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Container(
          decoration: BoxDecoration(
            color: AppColors.darkBg,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: EdgeInsets.only(
              bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
              top: 20,
              left: 20,
              right: 20),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey[800],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text('نشر إعلان جديد',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        color: AppColors.darkTextPrimary,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        fontFamily: GoogleFonts.cairo().fontFamily)),
                const SizedBox(height: 24),
                _buildModalTextField(
                  controller: _titlePublishController,
                  label: 'اسم المنتج (مثلاً: ثلاجة ال جي)',
                ),
                const SizedBox(height: 16),
                _buildModalTextField(
                  controller: _pricePublishController,
                  label: 'السعر (ل.س)',
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 16),
                // Location Field with dynamic text
                _buildModalTextField(
                  controller: _locationController,
                  label: 'الموقع',
                  readOnly: true,
                  onTap: () async {
                    await _fillLocation();
                    setModalState(() {});
                  },
                  suffixIcon: Icon(Icons.my_location, color: Colors.orange),
                ),
                if (_locationController.text.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 8, right: 8),
                    child: Row(
                      children: [
                        Icon(Icons.check_circle, color: Colors.green, size: 14),
                        const SizedBox(width: 4),
                        Text('تم تحديد الموقع بنجاح',
                            style: TextStyle(color: Colors.green, fontSize: 11)),
                      ],
                    ),
                  ),
                const SizedBox(height: 24),
                // Add Images Button (Full Width + Neon)
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(15),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.orange.withOpacity(0.2),
                        blurRadius: 10,
                        spreadRadius: 1,
                      ),
                    ],
                  ),
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      await _pickImages();
                      setModalState(() {});
                    },
                    icon: const Icon(Icons.add_a_photo_rounded, color: Colors.white),
                    label: Text(
                        _pickedImages.isEmpty
                            ? 'إضافة صور المنتج'
                            : 'إضافة المزيد (${_pickedImages.length}/8)',
                        style: const TextStyle(
                            color: Colors.white, fontWeight: FontWeight.bold)),
                    style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15))),
                  ),
                ),
                const SizedBox(height: 16),
                if (_pickedImages.isNotEmpty)
                  SizedBox(
                    height: 100,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: _pickedImages.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 12),
                      itemBuilder: (context, i) => Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.orange.withOpacity(0.3)),
                            ),
                            child: ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: kIsWeb
                                    ? Image.network(_pickedImages[i].path,
                                        width: 90, height: 90, fit: BoxFit.cover)
                                    : Image.file(io.File(_pickedImages[i].path),
                                        width: 90,
                                        height: 90,
                                        fit: BoxFit.cover)),
                          ),
                          Positioned(
                              top: -8,
                              right: -8,
                              child: GestureDetector(
                                  onTap: () => setModalState(
                                      () => _pickedImages.removeAt(i)),
                                  child: Container(
                                      padding: const EdgeInsets.all(4),
                                      decoration: const BoxDecoration(
                                          color: Colors.red,
                                          shape: BoxShape.circle),
                                      child: const Icon(Icons.close,
                                          size: 14, color: Colors.white)))),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: 32),
                // Final Publish Button (Full Width + Strong Neon)
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(15),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.orange.withOpacity(0.4),
                        blurRadius: 15,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15))),
                    onPressed: () async {
                      if (_titlePublishController.text.isEmpty) return;
                      await _firestore.collection('ads').add({
                        'title': _titlePublishController.text.trim(),
                        'price':
                            double.tryParse(_pricePublishController.text) ?? 0,
                        'location': _locationController.text.trim(),
                        'is_active': true,
                        'category': 'أخرى',
                        'images': _pickedImages.length,
                        'created_at': FieldValue.serverTimestamp(),
                      });
                      Navigator.of(context).pop();
                    },
                    child: const Text('نشر الإعلان الآن',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ).whenComplete(() {
      setState(() {
        _isModalOpen = false;
        _pickedImages.clear();
        _locationController.clear();
        _titlePublishController.clear();
        _pricePublishController.clear();
      });
    });
  }

  Future<void> _pickImages() async {
    try {
      final imgs = await _picker.pickMultiImage();
      setState(() {
        final available = 8 - _pickedImages.length;
        _pickedImages.addAll(imgs.take(available));
      });
    } catch (e) {
      // ignore
    }
  }

  Future<void> _fillLocation() async {
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) return;
      }
      if (permission == LocationPermission.deniedForever) return;
      final pos = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high);

      String locationName =
          '${pos.latitude.toStringAsFixed(5)}, ${pos.longitude.toStringAsFixed(5)}';
      try {
        final placemarks =
            await placemarkFromCoordinates(pos.latitude, pos.longitude);
        if (placemarks.isNotEmpty) {
          final p = placemarks.first;
          final nameParts = [p.locality, p.administrativeArea]
              .where((s) => s != null && s.isNotEmpty)
              .join('، ');
          if (nameParts.isNotEmpty) {
            locationName = nameParts;
          }
        }
      } catch (_) {
        // use coordinates if geocoding fails
      }

      setState(() {
        _locationController.text = locationName;
      });
    } catch (e) {
      // ignore
    }
  }

  Widget _buildSyrianFlag() {
    return Container(
      width: 36,
      height: 24,
      clipBehavior: Clip.hardEdge,
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(4)),
      child: Stack(
        children: [
          Column(children: [
            Expanded(child: Container(color: Color(0xFF007A3D))),
            Expanded(child: Container(color: Color(0xFFFFFFFF))),
            Expanded(child: Container(color: Color(0xFF000000))),
          ]),
          Align(
            alignment: Alignment.center,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: List.generate(3,
                  (_) => Icon(Icons.star, color: Color(0xFFCC0000), size: 6)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          color: AppColors.darkCard.withOpacity(0.2),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: AppColors.darkAccent.withOpacity(0.12),
                child: Icon(Icons.menu, color: AppColors.darkAccent),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Center(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('أشيائي',
                          style: TextStyle(
                              color: AppColors.darkTextPrimary,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              fontFamily: GoogleFonts.cairo().fontFamily)),
                      const SizedBox(width: 8),
                      _buildSyrianFlag(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      height: 48,
      decoration: BoxDecoration(
        color: AppColors.darkCard,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: AppColors.darkBorder),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          // أيقونة الفلتر على اليسار
          GestureDetector(
            onTap: () {},
            child: Icon(Icons.tune_rounded,
                color: AppColors.darkTextSecondary, size: 22),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: _searchController,
              textAlign: TextAlign.right,
              style: const TextStyle(color: Colors.white, fontSize: 14),
              decoration: InputDecoration.collapsed(
                hintText: 'ابحث عن منتج...',
                hintStyle: TextStyle(
                  color: AppColors.darkTextSecondary,
                  fontSize: 14,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          // أيقونة البحث على اليمين
          Icon(Icons.search, color: AppColors.darkTextSecondary, size: 20),
        ],
      ),
    );
  }

  Widget _buildCategories() {
    return SizedBox(
      height: 82,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 4),
        itemCount: _categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 6),
        itemBuilder: (context, index) {
          final cat = _categories[index];
          final label = cat['label'] as String;
          final icon = cat['icon'] as IconData;
          final active = label == _activeCategory;
          return GestureDetector(
            onTap: () => setState(() => _activeCategory = label),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 68,
              padding: const EdgeInsets.symmetric(vertical: 6),
              decoration: BoxDecoration(
                color: active
                    ? AppColors.darkAccent.withOpacity(0.15)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: active ? AppColors.darkAccent : Colors.grey[850],
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      icon,
                      color:
                          active ? Colors.white : AppColors.darkTextSecondary,
                      size: 18,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: active
                          ? AppColors.darkAccent
                          : AppColors.darkTextSecondary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSortBar(int count) {
    return Row(
      children: [
        Text('$count إعلان',
            style: TextStyle(
                color: AppColors.darkTextPrimary,
                fontWeight: FontWeight.w700,
                fontSize: 14)),
        const Spacer(),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          decoration: BoxDecoration(
            color: AppColors.darkCard,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.darkBorder),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              dropdownColor: AppColors.darkCard,
              value: _sortBy,
              items: const [
                DropdownMenuItem(value: 'الأحدث', child: Text('الأحدث')),
                DropdownMenuItem(
                    value: 'الأقل سعراً', child: Text('الأقل سعراً')),
                DropdownMenuItem(
                    value: 'الأعلى تقييماً', child: Text('الأعلى تقييماً')),
              ],
              onChanged: (v) => setState(() => _sortBy = v ?? _sortBy),
              style: TextStyle(
                  color: AppColors.darkTextPrimary,
                  fontSize: 13,
                  fontWeight: FontWeight.w600),
              icon: Icon(Icons.keyboard_arrow_down_rounded,
                  color: AppColors.darkAccent, size: 20),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAdCard(Map<String, dynamic> ad, int index) {
    final imageCount = ad['images'] as int? ?? 1;
    return GestureDetector(
      onTap: () {},
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: AnimatedBuilder(
          animation: _animController,
          builder: (context, child) {
            final anim = Curves.easeOut.transform(
                (_animController.value - (index * 0.05)).clamp(0.0, 1.0));
            return Opacity(
                opacity: anim,
                child: Transform.translate(
                    offset: Offset(0, 20 * (1 - anim)), child: child));
          },
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.darkCard,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.darkBorder),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.12),
                  blurRadius: 15,
                  spreadRadius: -2,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Image section - reduced height
                Stack(
                  children: [
                    ClipRRect(
                      borderRadius:
                          const BorderRadius.vertical(top: Radius.circular(19)),
                      child: AspectRatio(
                        aspectRatio: 1.2, // Wider aspect ratio
                        child: (ad['image'] as String).isEmpty
                            ? Container(
                                color: AppColors.darkCard,
                                child: Center(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(12),
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: Colors.orange.withOpacity(0.05),
                                          boxShadow: [
                                            BoxShadow(
                                              color: Colors.orange.withOpacity(0.1),
                                              blurRadius: 20,
                                              spreadRadius: 2,
                                            )
                                          ],
                                        ),
                                        child: Icon(
                                          Icons.shopping_bag_outlined,
                                          color: Colors.orange.withOpacity(0.5),
                                          size: 32,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              )
                            : CachedNetworkImage(
                                imageUrl: ad['image'] as String,
                                fit: BoxFit.cover,
                                placeholder: (_, __) => Container(
                                  color: AppColors.darkCard.withOpacity(0.5),
                                  child: Center(
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        SizedBox(
                                          width: 30,
                                          height: 30,
                                          child: CircularProgressIndicator(
                                            color: Colors.orange.withOpacity(0.5),
                                            strokeWidth: 2,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                errorWidget: (_, __, ___) => Container(
                                  color: AppColors.darkCard,
                                  child: Icon(Icons.broken_image,
                                      color: AppColors.darkTextSecondary,
                                      size: 30),
                                ),
                              ),
                      ),
                    ),
                    // Image count badge (1/5) - smaller
                    Positioned(
                      right: 6,
                      top: 6,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 5, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.black54,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Directionality(
                          textDirection: TextDirection.ltr,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.photo_camera_outlined,
                                  color: Colors.white70, size: 9),
                              const SizedBox(width: 2),
                              Text(
                                '1/$imageCount',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 9,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    // Condition badge - smaller
                    Positioned(
                      left: 6,
                      top: 6,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 5, vertical: 2),
                        decoration: BoxDecoration(
                          color: ad['condition'] == 'جديد'
                              ? Colors.green.withOpacity(0.85)
                              : AppColors.darkAccent.withOpacity(0.85),
                          borderRadius: BorderRadius.circular(5),
                        ),
                        child: Text(
                          ad['condition'] as String,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 8,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                    // Favorite button - smaller
                    Positioned(
                      left: 6,
                      bottom: 6,
                      child: Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          color: Colors.black38,
                          shape: BoxShape.circle,
                        ),
                        child: IconButton(
                          padding: EdgeInsets.zero,
                          icon: Icon(Icons.favorite_border,
                              color: Colors.white, size: 12),
                          onPressed: () {},
                        ),
                      ),
                    ),
                  ],
                ),
                // Content section - use Expanded to prevent overflow
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(6),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        Flexible(
                          child: Text(
                            ad['title'] as String,
                            style: TextStyle(
                              color: AppColors.darkTextPrimary,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              fontFamily: GoogleFonts.cairo().fontFamily,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        // Price row
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '${ad['price'].toString()} ل.س',
                                style: TextStyle(
                                  color: AppColors.darkAccent,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w900,
                                  fontFamily: GoogleFonts.cairo().fontFamily,
                                ),
                              ),
                              const SizedBox(width: 4),
                              _buildStars(ad['rating']),
                            ],
                          ),
                        ),
                        // Location - compact
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 5, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.darkAccent.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.location_on,
                                  color: AppColors.darkAccent, size: 10),
                              const SizedBox(width: 2),
                              Flexible(
                                child: Text(
                                  ad['location'] as String,
                                  style: TextStyle(
                                    color: AppColors.darkTextSecondary,
                                    fontSize: 9,
                                    fontWeight: FontWeight.w600,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStars(dynamic value) {
    final v = (value is num) ? value.toDouble() : 0.0;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          v.toStringAsFixed(1),
          style: TextStyle(
            color: AppColors.darkTextPrimary,
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(width: 2),
        Icon(Icons.star, color: Colors.amber, size: 14),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        backgroundColor: AppColors.darkBg,
        appBar: PreferredSize(
            preferredSize: const Size.fromHeight(64),
            child: SafeArea(child: _buildHeader())),
        body: SafeArea(
          child: StreamBuilder<List<Map<String, dynamic>>>(
            stream: _firestoreStream,
            builder: (context, snapshot) {
              var ads = snapshot.data ?? _sampleAds;

              // Apply filtering
              if (_activeCategory != 'الكل') {
                ads = ads
                    .where((ad) => ad['category'] == _activeCategory)
                    .toList();
              }
              if (_searchController.text.isNotEmpty) {
                ads = ads
                    .where((ad) => ad['title']
                        .toString()
                        .toLowerCase()
                        .contains(_searchController.text.toLowerCase()))
                    .toList();
              }

              return CustomScrollView(
                slivers: [
                  // Padding for search + categories + sort
                  SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                          child: _buildSearchBar(),
                        ),
                        const SizedBox(height: 6),
                        _buildCategories(),
                        const SizedBox(height: 4),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: _buildSortBar(ads.length),
                        ),
                        const SizedBox(height: 4),
                      ],
                    ),
                  ),
                  // Ads grid
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    sliver: SliverGrid(
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        childAspectRatio: 0.75,
                        crossAxisSpacing: 10,
                        mainAxisSpacing: 10,
                      ),
                      delegate: SliverChildBuilderDelegate(
                        (context, i) => _buildAdCard(ads[i], i),
                        childCount: ads.length,
                      ),
                    ),
                  ),
                  // Bottom padding for nav bar
                  SliverToBoxAdapter(
                    child: SizedBox(height: kBottomNavigationBarHeight + 80),
                  ),
                ],
              );
            },
          ),
        ),
        floatingActionButton: Padding(
          padding: const EdgeInsets.only(bottom: 40.0),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(30),
              boxShadow: [
                BoxShadow(
                  color: Colors.orange.withOpacity(0.5),
                  blurRadius: 15,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: FloatingActionButton.extended(
              onPressed: _openAddModal,
              label: const Text("أضف إعلان +",
                  style: TextStyle(fontWeight: FontWeight.bold)),
              backgroundColor: Colors.orange,
              elevation: 0,
              highlightElevation: 0,
            ),
          ),
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      ),
    );
  }
}
