import '../../../core/money.dart';

class Account {
  const Account({required this.id, required this.name, required this.balance});

  final String id;
  final String name;
  final Money balance;

  Account copyWith({Money? balance}) =>
      Account(id: id, name: name, balance: balance ?? this.balance);
}
