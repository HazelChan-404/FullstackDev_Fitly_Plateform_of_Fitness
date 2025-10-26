# AGENTS.md - Development Guidelines

## Build/Lint/Test Commands

### Flutter (workout_tracker/)
- **Build**: `flutter build apk` / `flutter build ios`
- **Format**: `dart format .`
- **Analyze**: `flutter analyze`
- **Test all**: `flutter test`
- **Test single**: `flutter test test/unit/workout/workout_test.dart`
- **Test with coverage**: `flutter test --coverage`
- **Run**: `flutter run`

### Python Backend (backend/)
- **Install**: `pip install -r requirements-dev.txt`
- **Format**: `black app/`
- **Lint**: `flake8 app/`
- **Type check**: `mypy app/`
- **Test all**: `python -m pytest`
- **Test single**: `python -m pytest tests/test_auth.py -v`
- **Test with coverage**: `python -m pytest --cov=app`

## Code Style Guidelines

### Dart/Flutter
- Use `flutter_lints` package rules
- CamelCase for types, snake_case for variables/functions
- Prefer `const` constructors where possible
- Use Riverpod providers for state management
- Follow freezed annotation patterns for immutable models
- Import order: dart > flutter > third-party > local

### Python
- Black formatter with 88-character line length
- Type hints required for all functions
- Pydantic models for data validation
- Async/await for I/O operations
- Use dependency injection pattern
- Import order: stdlib > third-party > local

### Error Handling
- Flutter: Use try/catch with proper error types
- Python: Use specific exception classes, never bare except
- Log errors appropriately for debugging
- Provide user-friendly error messages