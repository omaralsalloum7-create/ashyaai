# TODO: Create Dark Theme Home Screen for "أشيائي" App

## Task Analysis
The user wants to create a Flutter home screen that matches their "أشيائي" app design with the following specifications:

### Color Theme
- Background: #1a1a1a (dark)
- Accent: #F97316 (orange)
- Text: white
- Secondary text: rgba(255,255,255,0.5)
- Cards: rgba(45,45,45,0.9)
- Borders: rgba(255,255,255,0.12)

### UI Components Required

1. **Header (AppBar)**
   - Semi-transparent with blur
   - Title "أشيائي" with Syrian flag on right
   - Circular settings/menu button on left

2. **Search Bar**
   - Rounded corners (radius 16)
   - Search icon
   - Orange camera button on left
   - Orange filter button

3. **Categories (Horizontal scroll)**
   - Categories: الكل، إلكترونيات، سيارات، عقارات، ملابس، أثاث، هواتف، رياضة، أخرى
   - Active: orange background
   - Inactive: transparent with border

4. **Sort Bar**
   - "X إعلان" text on right
   - Dropdown for sorting (الأحدث، الأقل سعراً، الأعلى تقييماً)

5. **Product Grid (2 columns)**
   - Square image (1:1) with corner badges (favorite heart, condition badge)
   - Product title (max 2 lines)
   - Price in SYP with orange color
   - Distance badge (small orange)
   - Location with pin icon
   - Star rating
   - Seller info with small circle image and verified checkmark ✓

6. **FAB Button**
   - "أضف إعلان +" bottom left
   - Orange color with shadow

7. **Bottom Navigation Bar**
   - 4 tabs: الرئيسية، بحث، الدردشة، حسابي
   - Active icon: orange inside light circle

8. **Add Ad Modal (Bottom Sheet)**
   - Product name field
   - Price field
   - Image upload area (up to 8 images)
   - Category selection
   - Interactive star rating
   - Description field
   - Location field
   - "نشر الإعلان" orange button

9. **Mock Data**
   - 6 sample ads with Syrian Arabic names and SYP prices

### Technical Notes
- Use Flutter with Material 3
- Full dark ThemeData
- Use Google Fonts (Cairo)
- All RTL text
- fadeUp animation on card appear
- Hover effect on cards (scale + shadow)
- Clean, extensible code
- Use Firestore to fetch ads from "ads" collection

---

## Plan

### Step 1: Update Theme
- Modify lib/app.dart to use dark theme colors
- Set background to #1a1a1a
- Set accent to #F97316

### Step 2: Create Dark Home Screen
- Create new file: lib/presentation/screens/home/dark_home_screen.dart
- Implement all UI components as specified
- Use mock data for testing

### Step 3: Add Mock Data
- Create sample ads with Syrian Arabic names

### Step 4: Update Navigation
- Update routes to use new dark home screen

---

## Files to Modify/Create

1. **lib/core/constants/app_colors.dart** - Add dark theme colors
2. **lib/app.dart** - Update theme
3. **lib/presentation/screens/home/dark_home_screen.dart** - NEW FILE

## Dependencies
- Ensure google_fonts package is available
- Ensure cached_network_image is available

---

## Follow-up Steps
After implementation:
1. Run flutter analyze to verify code
2. Test with flutter run -d chrome
