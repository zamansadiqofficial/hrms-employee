import 'package:flutter_test/flutter_test.dart';
import 'package:hrms_employeeside/app/features/profile/models/profile_model.dart';

void main() {
  group('MyProfile.fromJson', () {
    test('parses experience_years when the API sends a numeric string', () {
      final profile = MyProfile.fromJson({
        'id': '1',
        'employee_code': 'E-100',
        'full_name': 'Jane Doe',
        'email': 'jane@example.com',
        'experience_years': '5.5',
      });

      expect(profile.experienceYears, 5.5);
    });

    test('parses experience_years when the API sends a number', () {
      final profile = MyProfile.fromJson({
        'id': '1',
        'employee_code': 'E-100',
        'full_name': 'Jane Doe',
        'email': 'jane@example.com',
        'experience_years': 7,
      });

      expect(profile.experienceYears, 7.0);
    });
  });
}
