import 'package:calley_app/core/utils/validators.dart';
import 'package:calley_app/models/call_list.dart';
import 'package:calley_app/models/list_details.dart';
import 'package:calley_app/screens/auth/language_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Validators', () {
    test('validates email format', () {
      expect(Validators.email(''), isNotNull);
      expect(Validators.email('invalid-email'), isNotNull);
      expect(Validators.email('swati@cstech.in'), isNull);
    });

    test('validates phone numbers', () {
      expect(Validators.phone('12345'), isNotNull);
      expect(Validators.phone('9871125588'), isNull);
    });
  });

  group('Models', () {
    test('parses CallList from API json', () {
      final list = CallList.fromJson({
        '_id': '68626fb697757cb741f449b9',
        'name': 'Test List',
        'agents': [],
        'clientId': '68626f9497757cb741f449b0',
      });
      expect(list.id, '68626fb697757cb741f449b9');
      expect(list.name, 'Test List');
    });

    test('parses ListDetails with nullable call fields', () {
      final details = ListDetails.fromJson({
        'pending': 27,
        'called': 23,
        'rescheduled': 11,
        'calls': [
          {
            'FirstName': 'Sherri',
            'LastName': 'Walter',
            'Phone': 1000000002,
            'Email': 'pfoster@thomas-taylor.net',
            'Company': 'King, Tran and Dunlap',
            'status': 'pending',
            'calledAt': null,
            'duration': null,
            'feedback': null,
          },
        ],
      });

      expect(details.totalCalls, 61);
      expect(details.calls.length, 1);
      expect(details.calls.first.phone, '1000000002');
      expect(details.calls.first.duration, isNull);
      expect(details.calls.first.feedback, isNull);
    });
  });

  testWidgets('LanguageScreen renders language options and Select button',
      (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: LanguageScreen()),
      ),
    );

    expect(find.text('Choose Your Language'), findsOneWidget);
    expect(find.text('English'), findsOneWidget);
    expect(find.text('Select'), findsOneWidget);
  });
}
