import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';

class DarkHomeScreen extends StatelessWidget {
  const DarkHomeScreen({super.key});

  static const List<Map<String, String>> _items = [
    {
      'title': 'خزانة ملابس خشبية',
      'price': '1200 SYP',
      'location': 'حلب',
      'time': 'منذ ساعة'
    },
    {
      'title': 'هاتف ذكي مستعمل',
      'price': '45000 SYP',
      'location': 'دمشق',
      'time': 'منذ يوم'
    },
    {
      'title': 'دراجة هوائية',
      'price': '8000 SYP',
      'location': 'حمص',
      'time': 'منذ أسبوع'
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.darkBg,
      appBar: AppBar(
        backgroundColor: AppColors.darkAccent,
        elevation: 0,
        title: const Text('الصفحة الرئيسية (داكن)'),
        titleTextStyle: const TextStyle(
          color: AppColors.darkTextPrimary,
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),
        iconTheme: const IconThemeData(color: AppColors.darkTextPrimary),
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: ListView.separated(
          itemCount: _items.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final item = _items[index];
            return Card(
              color: AppColors.darkCard,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: const BorderSide(color: AppColors.darkBorder),
              ),
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(
                    vertical: 8.0, horizontal: 12.0),
                leading: CircleAvatar(
                  backgroundColor: AppColors.darkAccent,
                  child: Text(
                    item['title']!.substring(0, 1),
                    style: const TextStyle(color: AppColors.darkTextPrimary),
                  ),
                ),
                title: Text(
                  item['title']!,
                  style: const TextStyle(color: AppColors.darkTextPrimary),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 4),
                    Text(
                      item['location']!,
                      style: const TextStyle(color: AppColors.darkTextSecondary),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      item['time']!,
                      style: const TextStyle(color: AppColors.darkTextSecondary, fontSize: 12),
                    ),
                  ],
                ),
                trailing: Text(
                  item['price']!,
                  style: const TextStyle(
                      color: AppColors.darkAccent, fontWeight: FontWeight.w600),
                ),
                onTap: () {},
              ),
            );
          },
        ),
      ),
    );
  }
}
