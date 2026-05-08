# Bug Investigation - Missing ProductModel and Broken Tests

## Bug Summary
The core data model `ProductModel` is missing from the project. The file where it should be defined (`lib/data/models/product_model.dart`) instead contains test code that attempts to import the model itself. This has led to a total compilation failure across the project. Additionally, the project is missing the `fake_cloud_firestore` dependency used in those tests.

## Root Cause Analysis
1. **Model/Test Confusion**: The `ProductModel` class definition was replaced by unit tests intended for it.
2. **Circular Import**: The test code in `lib/data/models/product_model.dart` tries to import `package:ashyaai/data/models/product_model.dart`, which is the file itself, leading to further confusion for the compiler.
3. **Missing Dev Dependency**: The tests use `fake_cloud_firestore`, but it's not listed in `pubspec.yaml`.

## Affected Components
- `lib/data/models/product_model.dart`: Missing actual class implementation.
- `lib/data/repositories/product_repository.dart`: Depends on `ProductModel`.
- `lib/presentation/cubits/home_cubit.dart`: Depends on `ProductModel`.
- `lib/presentation/cubits/home_state.dart`: Depends on `ProductModel`.
- `test/widget_test.dart`: Depends on `ProductModel`.

## Implementation Notes
1. **ProductModel Restored**: Re-implemented the `ProductModel` class with all required fields and methods (`fromFirestore`, `toMap`, `copyWith`, `props`).
2. **Enums Defined**: Added `ProductCondition` and `ProductCategory` enums with `fromLabel` and helper getters (`label`, `emoji`).
3. **Tests Relocated**: Successfully moved unit and integration tests from the model file to `test/data/models/product_model_test.dart`.
4. **Dependency Added**: Included `fake_cloud_firestore` in `dev_dependencies` within `pubspec.yaml`.
5. **Verification**: All 36 tests (including model, cubit, and widget tests) are passing.

## Test Results
- Ran `flutter test test/data/models/product_model_test.dart`: All 11 tests passed.
- Ran `flutter test`: All 36 tests passed.
