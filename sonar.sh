#!/bin/bash

# Run Flutter tests with coverage
flutter test --coverage

# Generate lcov.info file
genhtml coverage/lcov.info -o coverage/html

# Run Flutter analyze and generate report
flutter analyze --format=json > build/reports/lint/lint-report.json

# Run SonarQube scanner
sonar-scanner 