import 'package:cpma/features/profile/data/models/profile_model.dart';
import 'package:cpma/features/profile/domain/usecases/update_profile.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ProfileModel JSON Deserialization', () {
    test('parses Driver profile JSON correctly', () {
      final json = {
        'id': 5,
        'name': 'Ramesh Kumar',
        'emp_id': 'DRV-001',
        'mobile_number': '+919876543210',
        'mobile_number_2': '+919876543211',
        'license_number': 'DL-HP-2020-001',
        'license_expiry_date': '2028-06-30T00:00:00.000000Z',
        'aadhaar_number': '123456789012',
        'emergency_contact': '+919876543999',
        'address': 'VPO Sanjay, Distt Shimla, HP',
        'joining_date': '2025-05-16T00:00:00.000000Z',
        'status': 'active',
        'role_id': 3,
        'role': {'id': 3, 'name': 'Driver'},
        'profile_photo_url': 'http://example.com/photo.jpg',
      };

      final model = ProfileModel.fromJson(json);

      expect(model.id, equals(5));
      expect(model.name, equals('Ramesh Kumar'));
      expect(model.empId, equals('DRV-001'));
      expect(model.mobileNumber, equals('+919876543210'));
      expect(model.mobileNumber2, equals('+919876543211'));
      expect(model.licenseNumber, equals('DL-HP-2020-001'));
      expect(model.licenseExpiryDate, equals('2028-06-30T00:00:00.000000Z'));
      expect(model.aadhaarNumber, equals('123456789012'));
      expect(model.emergencyContact, equals('+919876543999'));
      expect(model.address, equals('VPO Sanjay, Distt Shimla, HP'));
      expect(model.status, equals('active'));
      expect(model.role, equals('Driver'));
      expect(model.isDriver, isTrue);
      expect(model.isConductor, isFalse);
    });

    test(
      'parses Conductor profile JSON correctly and omits license fields',
      () {
        final json = {
          'id': 6,
          'name': 'Suresh Verma',
          'emp_id': 'CON-001',
          'mobile_number': '+919816002001',
          'mobile_number_2': null,
          'aadhaar_number': '987654321098',
          'emergency_contact': '+919816002999',
          'address': 'VPO Kangra, Distt Kangra, HP',
          'status': 'active',
          'role_id': 4,
          'role': {'id': 4, 'name': 'Conductor'},
          'profile_photo_url': null,
        };

        final model = ProfileModel.fromJson(json);

        expect(model.id, equals(6));
        expect(model.name, equals('Suresh Verma'));
        expect(model.empId, equals('CON-001'));
        expect(model.licenseNumber, isNull);
        expect(model.licenseExpiryDate, isNull);
        expect(model.role, equals('Conductor'));
        expect(model.isConductor, isTrue);
        expect(model.isDriver, isFalse);
      },
    );
  });

  group('UpdateProfileParams JSON Serialization', () {
    test('includes license fields when updating Driver profile', () {
      const params = UpdateProfileParams(
        mobileNumber2: '+919816099999',
        licenseNumber: 'DL-HP-2020-001-RENEWED',
        licenseExpiryDate: '2031-12-31',
        isDriver: true,
      );

      final json = params.toJson();

      expect(json['mobile_number_2'], equals('+919816099999'));
      expect(json['license_number'], equals('DL-HP-2020-001-RENEWED'));
      expect(json['license_expiry_date'], equals('2031-12-31'));
    });

    test(
      'prohibits license fields when updating Conductor profile (prevents 422)',
      () {
        const params = UpdateProfileParams(
          mobileNumber2: '+919816088888',
          licenseNumber: 'PROHIBITED-VALUE',
          licenseExpiryDate: '2031-12-31',
          isDriver: false,
        );

        final json = params.toJson();

        expect(json['mobile_number_2'], equals('+919816088888'));
        expect(json.containsKey('license_number'), isFalse);
        expect(json.containsKey('license_expiry_date'), isFalse);
      },
    );
  });
}
