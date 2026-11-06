import 'package:cpma/features/duty/data/models/assignment_model.dart';
import 'package:cpma/features/duty/domain/entities/assignment.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AssignmentModel JSON Deserialization', () {
    test(
      'parses complete assignment JSON with cash and expenses correctly',
      () {
        final json = {
          'id': 12,
          'bus': {'id': 3, 'registration_number': 'HP-01-A-1234'},
          'route': {
            'id': 2,
            'name': 'Pathankot to Mandi',
            'route_fares': [
              {
                'id': 1,
                'from_stop_id': 10,
                'to_stop_id': 14,
                'fare_paise': 15000,
              },
            ],
            'stops': [
              {
                'id': 10,
                'stop_name': 'Pathankot',
                'sequence_order': 1,
                'distance_from_start': 0,
              },
              {
                'id': 14,
                'stop_name': 'Mandi',
                'sequence_order': 2,
                'distance_from_start': 280,
              },
            ],
          },
          'assignment_date': '2026-08-21',
          'status': 'completed',
          'has_cash_submitted': true,
          'cash_collection': {
            'id': 18,
            'amount_paise': 425000,
            'amount_inr': 4250,
            'status': 'pending',
            'denomination_mismatch': false,
            'denominations': [
              {'denomination': 500, 'count': 8},
              {'denomination': 100, 'count': 2},
              {'denomination': 50, 'count': 1},
            ],
            'notes': 'Evening shift cash deposit',
            'created_at': '2026-08-21T18:00:00.000000Z',
            'updated_at': '2026-08-21T18:00:00.000000Z',
          },
          'has_expenses_submitted': true,
          'expenses': [
            {
              'id': 45,
              'expense_type_id': 1,
              'expense_type': 'Diesel / Fuel',
              'amount_paise': 45000,
              'amount_inr': 450,
              'description': 'Diesel refill at HP pump',
              'receipt_url':
                  'http://165.22.214.182/storage/expenses/receipt_45.jpg',
              'status': 'pending',
              'created_at': '2026-08-21T10:30:00.000000Z',
              'updated_at': '2026-08-21T10:30:00.000000Z',
            },
          ],
        };

        final model = AssignmentModel.fromJson(json);

        expect(model.id, equals(12));
        expect(model.date, equals('2026-08-21'));
        expect(model.status, equals(DutyStatus.completed));
        expect(model.bus.registrationNumber, equals('HP-01-A-1234'));

        // Route checks
        expect(model.route.id, equals(2));
        expect(model.route.name, equals('Pathankot to Mandi'));
        expect(model.route.startLocation, equals('Pathankot'));
        expect(model.route.endLocation, equals('Mandi'));
        expect(model.route.totalKm, equals('280'));
        expect(model.route.stops.length, equals(2));
        expect(model.route.routeFares.length, equals(1));
        expect(model.route.routeFares.first.fareInr, equals(150.0));

        // Finance checks
        expect(model.hasCashSubmitted, isTrue);
        expect(model.cashCollection, isNotNull);
        expect(model.cashCollection!.id, equals(18));
        expect(model.cashCollection!.amount, equals(4250.0));
        expect(model.cashCollection!.status, equals('pending'));
        expect(
          model.cashCollection!.notes,
          equals('Evening shift cash deposit'),
        );
        expect(model.cashCollection!.denominations.length, equals(3));

        expect(model.hasExpensesSubmitted, isTrue);
        expect(model.expenses.length, equals(1));
        expect(model.expenses.first.id, equals(45));
        expect(model.expenses.first.expenseTypeName, equals('Diesel / Fuel'));
        expect(model.expenses.first.amount, equals(450.0));
        expect(
          model.expenses.first.receiptUrl,
          equals('http://165.22.214.182/storage/expenses/receipt_45.jpg'),
        );
        expect(model.expenses.first.status, equals('pending'));
      },
    );
  });
}
