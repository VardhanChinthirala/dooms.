import 'package:flutter_test/flutter_test.dart';
import 'package:dooms_app/services/notification_listener_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Indian UPI Regular Expression Matrix & Transaction Ingestion Tests', () {
    final service = NotificationListenerService();

    test('Parses "Paid ₹650 on Swiggy via PhonePe UPI" correctly', () {
      const text = 'Paid ₹650 on Swiggy via PhonePe UPI';
      expect(service.isTransactionalNotification(text), isTrue);

      final details = service.extractTransactionDetails(text);
      expect(details, isNotNull);
      expect(details!.amount, equals(650.0));
      expect(details.handle, anyOf(equals('PhonePe'), equals('Swiggy')));
      expect(details.isDebit, isTrue);
    });

    test('Parses "Sent 140 rupees on Paytm to my friend" correctly', () {
      const text = 'Sent 140 rupees on Paytm to my friend';
      expect(service.isTransactionalNotification(text), isTrue);

      final details = service.extractTransactionDetails(text);
      expect(details, isNotNull);
      expect(details!.amount, equals(140.0));
      expect(details.handle, equals('Paytm'));
      expect(details.isDebit, isTrue);
    });

    test('Parses "Debited by INR 1,250.00 for Zomato order via GPay" correctly', () {
      const text = 'Debited by INR 1,250.00 for Zomato order via GPay';
      expect(service.isTransactionalNotification(text), isTrue);

      final details = service.extractTransactionDetails(text);
      expect(details, isNotNull);
      expect(details!.amount, equals(1250.0));
      expect(details.handle, anyOf(equals('GPay'), equals('Zomato')));
      expect(details.isDebit, isTrue);
    });

    test('Parses "Transferred Rs. 499 to Blinkit via Cred UPI" correctly', () {
      const text = 'Transferred Rs. 499 to Blinkit via Cred UPI';
      expect(service.isTransactionalNotification(text), isTrue);

      final details = service.extractTransactionDetails(text);
      expect(details, isNotNull);
      expect(details!.amount, equals(499.0));
      expect(details.handle, anyOf(equals('Cred'), equals('Blinkit')));
      expect(details.isDebit, isTrue);
    });

    test('Parses "Received ₹10,000 from Client via BHIM UPI" correctly as credit', () {
      const text = 'Received ₹10,000 from Client via BHIM UPI';
      expect(service.isTransactionalNotification(text), isTrue);

      final details = service.extractTransactionDetails(text);
      expect(details, isNotNull);
      expect(details!.amount, equals(10000.0));
      expect(details.handle, equals('BHIM'));
      expect(details.isDebit, isFalse);
    });

    test('Parses "Paid 350 rs to Ramesh tapri via Paytm" correctly', () {
      const text = 'Paid 350 rs to Ramesh tapri via Paytm';
      expect(service.isTransactionalNotification(text), isTrue);

      final details = service.extractTransactionDetails(text);
      expect(details, isNotNull);
      expect(details!.amount, equals(350.0));
      expect(details.handle, equals('Paytm'));
      expect(details.isDebit, isTrue);
    });

    test('Parses "₹890 spent on Zepto quick commerce via Mobikwik" correctly', () {
      const text = '₹890 spent on Zepto quick commerce via Mobikwik';
      expect(service.isTransactionalNotification(text), isTrue);

      final details = service.extractTransactionDetails(text);
      expect(details, isNotNull);
      expect(details!.amount, equals(890.0));
      expect(details.handle, anyOf(equals('Mobikwik'), equals('Zepto')));
      expect(details.isDebit, isTrue);
    });

    test('Rejects non-transactional notifications', () {
      const texts = [
        'Your OTP for login is 492019. Do not share.',
        'Swiggy: Your delivery partner is arriving in 5 mins!',
        'Hey bro, are we meeting at the cafe today?',
        'Weather update: Heavy rain predicted in Mumbai.',
      ];

      for (final text in texts) {
        expect(service.isTransactionalNotification(text), isFalse);
        expect(service.extractTransactionDetails(text), isNull);
      }
    });
  });
}
