# Ashyaai Application Improvement Plan

## Workflow Steps

### [x] Step: Initial Bug Fix (ProductModel Restoration)
*Completed in previous phase.*

### [x] Step: Global Audit and Strategic Planning
Analyze the entire codebase to identify existing bugs, performance bottlenecks, and UI inconsistencies.

1. **Audit lib/ directory for potential bugs and resource leaks.**
   - *Status: Completed.*
   - *Findings:*
     - Lack of pagination in `ProductRepository`.
     - Inconsistent field naming (snake_case vs camelCase) in Firestore mapping.
     - Missing error handling for network requests in repositories.
     - Hardcoded Arabic strings throughout the app (lack of localization system).
2. **Identify performance bottlenecks in data fetching and UI rendering.**
   - *Status: Completed.*
   - *Findings:*
     - In-memory filtering of large product lists in `HomeCubit` and `AdminCubit`.
     - Non-debounced search input in `HomeScreen`.
     - Frequent and potentially expensive Firestore count queries in `AdminCubit`.
3. **Review UI against modern standards and RTL requirements.**
   - *Status: Completed.*
   - *Findings:*
     - Basic design with manual RTL handling (should use global `Directionality`).
     - Hardcoded colors and styles instead of a centralized Theme.
     - Spacing and typography could be more modern and consistent.
4. **Document findings and create a detailed action plan.**
   - *Status: Completed.*

### [x] Step: Comprehensive Bug Fixing and Stability
Address all technical issues identified during the audit.

1. **Fix logical errors and resource leaks.**
   - *Status: Completed.*
   - Implement Firestore pagination in `ProductRepository`.
   - Standardize Firestore field mapping in `ProductModel`.
   - Add robust try-catch blocks and error states to all repository methods.
2. **Implement robust error handling and crash reporting placeholders.**
   - *Status: Completed.*
   - Create a global error handling utility.
3. **Refactor fragile code sections for better stability.**
   - *Status: Completed.*
   - Standardize Enum storage (store English keys, translate in UI).

### [x] Step: Performance Optimization
Enhance the application's responsiveness and efficiency.

1. **Optimize state management and widget rebuilds.**
   - *Status: Completed.*
   - Debounce search inputs in `HomeScreen` and `AdminDashboard`.
   - Move product filtering to the database level (where possible) or optimize in-memory logic.
2. **Improve data caching and network request efficiency.**
   - *Status: Completed.*
   - Implement basic local caching for products.
3. **Reduce memory footprint and asset sizes.**
   - *Status: Completed.*
   - Add error handling to `ImageCompressor`.

### [ ] Step: UI/UX Modernization (RTL Focus)
Redesign the interface to be modern, intuitive, and perfectly RTL-compliant.

1. **Update the design system while preserving core colors (Orange, Navy, Black).**
   - Centralize colors and styles in a `ThemeData`.
   - Implement `flutter_localizations` for global RTL support.
2. **Improve layout consistency and spacing.**
   - Refactor `HomeScreen` and `ProductCard` for a more modern look.
3. **Ensure full RTL support and high-quality Arabic typography.**
   - Integrate a high-quality Arabic font (e.g., Cairo or Tajawal).
