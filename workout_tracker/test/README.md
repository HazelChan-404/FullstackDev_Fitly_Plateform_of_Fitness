# Testing Structure Guide

This document outlines the testing structure for the Workout Tracker app, organized according to the Backend → Data Provider → UI testing paradigm.

## Directory Structure

```
test/
├── backend/              # Backend/Firebase integration tests
│   ├── api/              # API endpoint tests
│   └── contracts/        # Contract tests
├── data/                 # Data provider tests
│   ├── database/         # Database/DAO tests
│   ├── repositories/     # Repository pattern tests
│   └── models/           # Model validation tests
├── ui/                   # UI tests
│   ├── widgets/          # Widget tests
│   ├── screens/          # Screen integration tests
│   └── flows/            # Complete user flow tests
├── integration/          # Cross-layer integration tests
├── unit/                 # Pure unit tests (business logic, utilities)
├── performance/          # Performance tests
└── validation/           # Input validation tests
```

**Note**: Authentication and migration tests have been temporarily removed to focus on core functionality.

## Testing Layers

### 1. Backend Tests (`backend/`)
**Purpose**: Test Firebase integration, API contracts, and network operations.

**Examples**:
- API contract validation
- Data synchronization between mobile and backend
- Network error handling
- API response validation

**Key Files**:
- `backend/api/exercise_api_test.dart` - API endpoint testing
- `backend/contracts/` - Contract validation tests

### 2. Data Provider Tests (`data/`)
**Purpose**: Test local database operations, data access objects, and business logic.

**Sub-layers**:

#### Database Tests (`data/database/`)
Test Drift database operations, DAO methods, and database schema.

**Examples**:
- CRUD operations on exercises, workouts, sets
- Database transactions
- Query optimization
- Data integrity constraints

**Key Files**:
- `data/database/exercise_dao_test.dart` - Exercise DAO testing

#### Model Tests (`data/models/`)
Test data model validation, serialization, and business logic.

**Examples**:
- Model validation rules
- JSON serialization/deserialization
- Business logic methods
- Data transformation

**Repository Tests (`data/repositories/`)
Test repository pattern implementation and data flow.

**Examples**:
- Repository method testing
- Caching mechanisms
- Error handling
- Data transformation between layers

### 3. UI Tests (`ui/`)
**Purpose**: Test user interface components and user interactions.

#### Widget Tests (`ui/widgets/`)
Test individual widgets in isolation.

**Examples**:
- Widget rendering
- User interactions
- State management
- Accessibility

**Key Files**:
- `ui/widgets/exercise_search_dialog_test.dart` - Exercise search dialog testing

#### Screen Tests (`ui/screens/`)
Test complete screens with multiple widgets.

**Examples**:
- Screen navigation
- Widget composition
- Screen-specific state
- Integration between widgets

#### Flow Tests (`ui/flows/`)
Test complete user journeys across multiple screens.

**Examples**:
- Workout creation flow
- Exercise creation flow
- Complete workout session
- App integration flows

**Key Files**:
- `ui/flows/workout_creation_flow_test.dart` - Complete workout creation testing

## Testing Frameworks and Tools

### Core Testing Libraries
- **flutter_test**: Core Flutter testing framework
- **mocktail**: Mocking library for tests
- **integration_test**: End-to-end testing

### Database Testing
- **drift_test**: Drift database testing utilities
- **sqlite3**: In-memory SQLite for testing

### UI Testing
- **flutter_test**: Widget and integration testing
- **golden_toolkit**: Screenshot/golden testing
- **patrol**: Enhanced integration testing (optional)

## Testing Best Practices

### 1. Test Organization
- Group related tests using `group()` blocks
- Use descriptive test names that explain the scenario
- Follow Arrange-Act-Assert pattern
- Keep tests isolated and independent

### 2. Mocking Strategy
- Mock external dependencies (API, database)
- Use realistic mock data
- Verify mock interactions when necessary
- Avoid over-mocking

### 3. Test Coverage
- Aim for high coverage on business logic
- Test critical user flows
- Cover edge cases and error scenarios
- Test accessibility features

### 4. Performance Testing
- Monitor test execution time
- Use performance tests for critical paths
- Test memory usage for data-heavy operations
- Profile widget rendering performance

## Running Tests

### Run All Tests
```bash
flutter test
```

### Run Specific Test Files
```bash
flutter test test/data/database/exercise_dao_test.dart
```

### Run Test by Group
```bash
flutter test --name="ExerciseDao Tests"
```

### Run Integration Tests
```bash
flutter test integration_test/
```

### Generate Coverage Report
```bash
flutter test --coverage
genhtml coverage/lcov.info -o coverage/html
```

## Test Data Management

### Fixtures and Mock Data
- Store test data in `test/fixtures/` directory
- Use factory methods for creating test objects
- Maintain consistent mock data across tests
- Use realistic but simple test data

### Database Test Setup
- Use in-memory databases for isolation
- Clean up database state between tests
- Use transactions for test isolation
- Seed with known test data

## Continuous Integration

### GitHub Actions Configuration
```yaml
name: Tests
on: [push, pull_request]
jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v2
      - uses: subosito/flutter-action@v2
      - run: flutter test
      - run: flutter test --coverage
```

### Test Reporting
- Generate test reports for CI/CD
- Track test coverage over time
- Monitor test execution time
- Alert on test failures

## Future Enhancements

### Advanced Testing
- Golden testing for UI consistency
- Performance testing with benchmarks
- Accessibility testing automation
- Visual regression testing

### Additional Tools
- Patrol for advanced integration testing
- Very Good Analysis for code quality
- Firebase Test Lab for device testing
- Appium for cross-platform testing

## Test Maintenance

### Regular Updates
- Update test data when models change
- Review and refactor tests regularly
- Keep test dependencies updated
- Remove obsolete tests

### Documentation
- Document complex test scenarios
- Maintain testing guidelines
- Share testing best practices
- Train team members on testing approach
