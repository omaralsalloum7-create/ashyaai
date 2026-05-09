// ignore_for_file: prefer_const_constructors, prefer_const_literals_to_create_immutables, deprecated_member_use, inference_failure_on_function_invocation

import 'dart:ui';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:geolocator/geolocator.dart';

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
  final List<String> _categories = [
    'الكل',
    'إلكترونيات',
    'سيارات',
    'عقارات',
    'ملابس',
    'أثاث',
    'هواتف',
    'رياضة',
    'أخرى',
  ];

  String _activeCategory = 'الكل';
  String _sortBy = 'الأحدث';

  // بيانات تجريبية محلية (Fallback)
  static const List<Map<String, dynamic>> _sampleAds = [
    {
      'id': 'a1',
      'title': 'ثلاجة نوفرست 14 قدم',
      'price': 125000,
      'location': 'دمشق',
      'distance': '3 كم',
      'image': '',
      'seller': {
        'name': 'أحمد',
        'avatar': 'https://i.pravatar.cc/100?img=1',
        'verified': true
      },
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
      'seller': {
        'name': 'سارة',
        'avatar': 'https://i.pravatar.cc/100?img=2',
        'verified': false
      },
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
      'seller': {
        'name': 'مجد',
        'avatar': 'https://i.pravatar.cc/100?img=3',
        'verified': true
      },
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
      'seller': {
        'name': 'ليلى',
        'avatar': 'https://i.pravatar.cc/100?img=4',
        'verified': false
      },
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
      'seller': {
        'name': 'خالد',
        'avatar': 'https://i.pravatar.cc/100?img=5',
        'verified': true
      },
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
      'seller': {
        'name': 'نهى',
        'avatar': 'https://i.pravatar.cc/100?img=6',
        'verified': false
      },
      'rating': 4.1,
      'condition': 'جديد'
    },
  ];

  late final AnimationController _animController;
  final List<Map<String, dynamic>> _ads = [
    {
      'title': 'آيفون 14 برو',
      'price': '450,000',
      'location': 'دمشق',
      'category': 'هواتف',
      'image': '',
      'distance': '2 كم',
      'seller': {'name': 'علي', 'avatar': null, 'verified': true},
      'rating': 4.5,
      'condition': 'مستعمل'
    },
    {
      'title': 'لابتوب Dell',
      'price': '320,000',
      'location': 'حلب',
      'category': 'إلكترونيات',
      'image': '',
      'distance': '5 كم',
      'seller': {'name': 'منى', 'avatar': null, 'verified': false},
      'rating': 4.0,
      'condition': 'جديد'
    },
    {
      'title': 'سيارة كيا',
      'price': '12,000,000',
      'location': 'حمص',
      'category': 'سيارات',
      'image': '',
      'distance': '15 كم',
      'seller': {'name': 'خالد', 'avatar': null, 'verified': true},
      'rating': 4.7,
      'condition': 'مستعمل'
    },
    {
      'title': 'شقة للبيع',
      'price': '25,000,000',
      'location': 'اللاذقية',
      'category': 'عقارات',
      'image': '',
      'distance': '8 كم',
      'seller': {'name': 'ليلى', 'avatar': null, 'verified': false},
      'rating': 4.3,
      'condition': 'جديد'
    },
  ];
  final List<XFile> _pickedImages = [];
  final _picker = ImagePicker();
  final TextEditingController _locationController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _isModalOpen = false;
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  Stream<List<Map<String, dynamic>>> _adsStream() async* {
    try {
      final q = _firestore
          .collection('ads')
          .where('is_active', isEqualTo: true)
          .orderBy('created_at', descending: true)
          .limit(20);

      await for (final snap in q.snapshots()) {
        if (snap.docs.isEmpty) {
          yield _sampleAds;
          continue;
        }
        final list = snap.docs.map((d) {
          final data = d.data();
          return {
            'id': d.id,
            'title': data['title'] ?? 'إعلان',
            'price': data['price'] ?? 0,
            'location': data['location'] ?? '',
            'distance': data['distance'] ?? '',
            'image': data['image'] ?? 'https://picsum.photos/400',
            'seller': data['seller'] ??
                {'name': 'بائع', 'avatar': null, 'verified': false},
            'rating': data['rating'] ?? 0.0,
            'condition': data['condition'] ?? 'مستعمل',
          };
        }).toList();
        yield list;
      }
    } catch (_) {
      yield _sampleAds;
    }
  }

  void _openAddModal() {
    if (_isModalOpen) return;
    _isModalOpen = true;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.darkCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom,
            top: 16,
            left: 16,
            right: 16),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('نشر إعلان',
                  style: TextStyle(
                      color: AppColors.darkTextPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              TextField(
                  decoration: InputDecoration(
                      labelText: 'اسم المنتج',
                      labelStyle:
                          TextStyle(color: AppColors.darkTextSecondary)),
                  style: const TextStyle(color: Colors.white)),
              const SizedBox(height: 8),
              TextField(
                  decoration: InputDecoration(
                      labelText: 'السعر',
                      labelStyle:
                          TextStyle(color: AppColors.darkTextSecondary)),
                  keyboardType: TextInputType.number,
                  style: const TextStyle(color: Colors.white)),
              const SizedBox(height: 8),
              // Upload images area
              Row(children: [
                ElevatedButton.icon(
                  onPressed: _pickImages,
                  icon: const Icon(Icons.camera_alt),
                  label: const Text('إضافة صور'),
                  style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.darkAccent),
                ),
                const SizedBox(width: 12),
                Expanded(
                    child: Text('${_pickedImages.length}/8 صور',
                        style: TextStyle(color: AppColors.darkTextSecondary))),
              ]),
              const SizedBox(height: 8),
              if (_pickedImages.isNotEmpty)
                SizedBox(
                  height: 80,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: _pickedImages.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (context, i) => Stack(
                      children: [
                        ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.network(_pickedImages[i].path,
                                width: 80, height: 80, fit: BoxFit.cover)),
                        Positioned(
                            top: 2,
                            right: 2,
                            child: GestureDetector(
                                onTap: () =>
                                    setState(() => _pickedImages.removeAt(i)),
                                child: const CircleAvatar(
                                    radius: 10,
                                    backgroundColor: Colors.black54,
                                    child: Icon(Icons.close, size: 12)))),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 8),
              Row(children: [
                Expanded(
                    child: TextField(
                        controller: _locationController,
                        decoration: InputDecoration(
                            labelText: 'الموقع',
                            labelStyle:
                                TextStyle(color: AppColors.darkTextSecondary)),
                        style: const TextStyle(color: Colors.white))),
                const SizedBox(width: 8),
                ElevatedButton.icon(
                  onPressed: _fillLocation,
                  icon: const Icon(Icons.my_location),
                  label: const Text('تحديد موقعي'),
                  style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.darkAccent),
                )
              ]),
              const SizedBox(height: 12),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.darkAccent),
                onPressed: () {
                  Navigator.of(context).pop();
                },
                child: const Text('نشر الإعلان'),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    ).whenComplete(() {
      setState(() {
        _isModalOpen = false;
        _pickedImages.clear();
        _locationController.clear();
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
      setState(() {
        _locationController.text =
            '${pos.latitude.toStringAsFixed(5)}, ${pos.longitude.toStringAsFixed(5)}';
      });
    } catch (e) {
      // ignore
    }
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
              // left settings
              CircleAvatar(
                backgroundColor: AppColors.darkAccent.withOpacity(0.12),
                child: Icon(Icons.menu, color: AppColors.darkAccent),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text('أشيائي',
                    style: TextStyle(
                        color: AppColors.darkTextPrimary,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        fontFamily: GoogleFonts.cairo().fontFamily)),
              ),
              // Syrian flag placeholder
              Row(
                children: [
                  const SizedBox(width: 8),
                  Container(
                    width: 34,
                    height: 22,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(4),
                      boxShadow: [
                        BoxShadow(color: Colors.black45, blurRadius: 4)
                      ],
                    ),
                    clipBehavior: Clip.hardEdge,
                    child: Stack(
                      children: [
                        Column(
                          children: [
                            Expanded(
                                child: Container(
                                    color: Color(0xFF007A3D))), // أخضر
                            Expanded(
                                child: Container(
                                    color: Color(0xFFFFFFFF))), // أبيض
                            Expanded(
                                child: Container(
                                    color: Color(0xFF000000))), // أسود
                          ],
                        ),
                        // ثلاث نجوم حمراء على الجزء الأبيض
                        Positioned.fill(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              Padding(
                                padding: EdgeInsets.only(top: 7),
                                child: Icon(Icons.star,
                                    color: Color(0xFFCC0000), size: 6),
                              ),
                              Padding(
                                padding: EdgeInsets.only(top: 7),
                                child: Icon(Icons.star,
                                    color: Color(0xFFCC0000), size: 6),
                              ),
                              Padding(
                                padding: EdgeInsets.only(top: 7),
                                child: Icon(Icons.star,
                                    color: Color(0xFFCC0000), size: 6),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.darkCard,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.darkBorder),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                Icon(Icons.search, color: AppColors.darkTextSecondary),
                const SizedBox(width: 8),
                Expanded(
                    child: TextField(
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration.collapsed(
                            hintText: 'ابحث عن منتج...',
                            hintStyle: TextStyle(
                                color: AppColors.darkTextSecondary)))),
                const SizedBox(width: 8),
                Container(
                  margin: const EdgeInsets.only(right: 8),
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                        shape: const CircleBorder(),
                        backgroundColor: AppColors.darkAccent),
                    onPressed: () {},
                    child: const Icon(Icons.camera_alt, color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 8),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.darkAccent,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12))),
          onPressed: () {},
          child: const Icon(Icons.filter_list, color: Colors.white),
        )
      ],
    );
  }

  Widget _buildCategories() {
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final cat = _categories[index];
          final active = cat == _activeCategory;
          return GestureDetector(
            onTap: () => setState(() => _activeCategory = cat),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: active ? AppColors.darkAccent : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
                border: active ? null : Border.all(color: AppColors.darkBorder),
              ),
              child: Center(
                  child: Text(cat,
                      style: TextStyle(
                          color: active
                              ? Colors.white
                              : AppColors.darkTextPrimary))),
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
                color: AppColors.darkTextPrimary, fontWeight: FontWeight.w600)),
        const Spacer(),
        DropdownButton<String>(
          dropdownColor: AppColors.darkCard,
          value: _sortBy,
          items: const [
            DropdownMenuItem(value: 'الأحدث', child: Text('الأحدث')),
            DropdownMenuItem(value: 'الأقل سعراً', child: Text('الأقل سعراً')),
            DropdownMenuItem(
                value: 'الأعلى تقييماً', child: Text('الأعلى تقييماً'))
          ],
          onChanged: (v) => setState(() => _sortBy = v ?? _sortBy),
          underline: const SizedBox.shrink(),
          style: const TextStyle(color: Colors.white),
        ),
      ],
    );
  }

  Widget _buildAdCard(Map<String, dynamic> ad, int index) {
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
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.darkBorder)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Stack(
                  children: [
                    AspectRatio(
                      aspectRatio: 1,
                      child: ClipRRect(
                        borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(12)),
                        child: (ad['image'] as String).isEmpty
                            ? Container(
                                color: AppColors.darkCard,
                                child: const Center(
                                    child: Icon(Icons.all_inbox_outlined,
                                        color: Colors.white70, size: 36)),
                              )
                            : Image.network(ad['image'] as String,
                                fit: BoxFit.cover),
                      ),
                    ),
                    Positioned(
                        right: 8,
                        top: 8,
                        child: CircleAvatar(
                            backgroundColor: Colors.black45,
                            child: Icon(Icons.favorite_border,
                                color: Colors.white))),
                    Positioned(
                        left: 8,
                        top: 8,
                        child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                                color: AppColors.darkAccent,
                                borderRadius: BorderRadius.circular(8)),
                            child: Text(ad['condition'] as String,
                                style: const TextStyle(
                                    color: Colors.white, fontSize: 12)))),
                  ],
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(ad['title'] as String,
                              style: const TextStyle(color: Colors.white),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis),
                          const SizedBox(height: 6),
                          Row(children: [
                            Text('${ad['price'].toString()} ل.س',
                                style: TextStyle(
                                    color: AppColors.darkAccent,
                                    fontWeight: FontWeight.bold)),
                            const Spacer(),
                            Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                    color: AppColors.darkAccent,
                                    borderRadius: BorderRadius.circular(12)),
                                child: Text(ad['distance'] as String,
                                    style: const TextStyle(
                                        color: Colors.white, fontSize: 12))),
                          ]),
                          const SizedBox(height: 6),
                          Row(children: [
                            Icon(Icons.location_on,
                                color: AppColors.darkTextSecondary, size: 16),
                            const SizedBox(width: 4),
                            Expanded(
                                child: Text(ad['location'] as String,
                                    style: TextStyle(
                                        color: AppColors.darkTextSecondary,
                                        fontSize: 13))),
                          ]),
                          const SizedBox(height: 8),
                          Row(children: [
                            _buildStars(ad['rating']),
                            const SizedBox(width: 8),
                            CircleAvatar(
                                radius: 12,
                                backgroundImage: NetworkImage((ad['seller']
                                        ['avatar'] ??
                                    'https://i.pravatar.cc/100') as String)),
                            const SizedBox(width: 6),
                            Text(ad['seller']['name'] as String,
                                style: TextStyle(
                                    color: AppColors.darkTextPrimary)),
                            if (ad['seller']['verified'] == true)
                              const SizedBox(width: 4),
                            if (ad['seller']['verified'] == true)
                              const Icon(Icons.verified,
                                  color: Colors.blueAccent, size: 16),
                          ])
                        ]),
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
    final full = v.floor();
    final half = (v - full) >= 0.5;
    return Row(
        children: List.generate(5, (i) {
      if (i < full)
        return const Icon(Icons.star, color: Colors.amber, size: 14);
      if (i == full && half)
        return const Icon(Icons.star_half, color: Colors.amber, size: 14);
      return const Icon(Icons.star_border, color: Colors.amber, size: 14);
    }));
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.darkBg,
        appBar: PreferredSize(
            preferredSize: const Size.fromHeight(64),
            child: SafeArea(child: _buildHeader())),
        body: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildSearchBar(),
              const SizedBox(height: 12),
              _buildCategories(),
              const SizedBox(height: 12),
              Expanded(
                child: Column(
                  children: [
                    _buildSortBar(_ads.length),
                    const SizedBox(height: 8),
                    Expanded(
                      child: GridView.builder(
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                childAspectRatio: 0.72,
                                crossAxisSpacing: 12,
                                mainAxisSpacing: 12),
                        itemCount: _ads.length,
                        itemBuilder: (context, i) => _buildAdCard(_ads[i], i),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        floatingActionButton: Padding(
          padding:
              const EdgeInsets.only(bottom: kBottomNavigationBarHeight + 16),
          child: FloatingActionButton.extended(
            onPressed: _openAddModal,
            backgroundColor: AppColors.darkAccent,
            label: const Text('أضف إعلان +'),
          ),
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.startFloat,
      ),
    );
  }
}
