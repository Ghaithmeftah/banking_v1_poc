import '../../../core/money.dart';

class AccountTransaction {
  const AccountTransaction({
    required this.id,
    required this.accountId,
    required this.description,
    required this.amount,
    required this.bookedAt,
  });

  final String id;
  final String accountId;
  final String description;

  /// Negative for debits, positive for credits.
  final Money amount;
  final DateTime bookedAt;

  bool get isDebit => amount.minorUnits < 0;
}

/// Inclusive calendar-day range used to filter history.
class DateRange {
  DateRange(this.start, this.end) {
    if (end.isBefore(start)) throw ArgumentError('end is before start');
  }

  final DateTime start;
  final DateTime end;

  bool contains(DateTime t) {
    final day = DateTime(t.year, t.month, t.day);
    final from = DateTime(start.year, start.month, start.day);
    final to = DateTime(end.year, end.month, end.day);
    return !day.isBefore(from) && !day.isAfter(to);
  }
}

class TransactionPage {
  const TransactionPage({required this.items, required this.hasMore});

  final List<AccountTransaction> items;
  final bool hasMore;
}
