class SyrianGovernorates {
  SyrianGovernorates._();

  static const List<Map<String, String>> governorates = [
    {'name': 'الكل', 'emoji': '🗺️'},
    {'name': 'دمشق', 'emoji': '🏙️'},
    {'name': 'ريف دمشق', 'emoji': '🌿'},
    {'name': 'حلب', 'emoji': '🕌'},
    {'name': 'حمص', 'emoji': '🏛️'},
    {'name': 'حماة', 'emoji': '🌊'},
    {'name': 'اللاذقية', 'emoji': '⚓'},
    {'name': 'طرطوس', 'emoji': '🌊'},
    {'name': 'إدلب', 'emoji': '🏔️'},
    {'name': 'دير الزور', 'emoji': '🌅'},
    {'name': 'الرقة', 'emoji': '🏜️'},
    {'name': 'الحسكة', 'emoji': '🌾'},
    {'name': 'درعا', 'emoji': '🌄'},
    {'name': 'السويداء', 'emoji': '🗻'},
    {'name': 'القنيطرة', 'emoji': '🏕️'},
  ];

  static List<String> get names =>
      governorates.map((g) => g['name']!).toList();

  static String emojiFor(String name) {
    return governorates.firstWhere(
          (g) => g['name'] == name,
          orElse: () => {'emoji': '📍'},
        )['emoji'] ??
        '📍';
  }
}
