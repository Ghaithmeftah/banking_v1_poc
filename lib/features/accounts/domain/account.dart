import '../../../core/money.dart';

class Account {
  const Account({
    required this.id,
    required this.name,
    required this.iban,
    required this.balance,
  });

  final String id;
  final String name;
  final String iban;
  final Money balance;

  /// Only the last 4 characters are shown in lists.
  String get maskedIban => '•••• ${iban.substring(iban.length - 4)}';
}
