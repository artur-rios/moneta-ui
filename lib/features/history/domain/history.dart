import '../../reports/domain/reports.dart';

/// The kinds of record the change history holds (FR-RP-04), as the API names them.
const changeRecordKinds = [
  'PaymentAccount',
  'Member',
  'Product',
  'Price',
  'Coupon',
  'Subscription',
  'Refund',
  'ManualPixPayment',
  'Integration',
  'Settings',
  'SellerState',
];

/// One change: who made it, which record, and its values before and after, as JSON.
class HistoryEntry {
  const HistoryEntry({
    required this.at,
    required this.actor,
    required this.actorName,
    required this.actorEmail,
    required this.kind,
    required this.recordId,
    required this.before,
    required this.after,
  });

  final DateTime at;

  /// Their Heimdall identity.
  final String actor;

  /// Null for the platform admin and former members.
  final String? actorName;
  final String? actorEmail;
  final String kind;
  final String recordId;
  final String? before;
  final String? after;
}

/// UC-44 step 4: the matching entries, newest first; [more] when older ones were left out.
class History {
  const History({required this.entries, required this.more});

  final List<HistoryEntry> entries;
  final bool more;
}

/// What the member filters by (UC-44 step 3); null means any.
class HistoryFilter {
  const HistoryFilter({this.kind, this.member, this.period});

  final String? kind;
  final String? member;
  final ReportPeriod? period;

  @override
  bool operator ==(Object other) =>
      other is HistoryFilter &&
      other.kind == kind &&
      other.member == member &&
      other.period == period;

  @override
  int get hashCode => Object.hash(kind, member, period);
}

/// `/api/sellers/{sellerId}/history` (UC-44).
abstract interface class HistoryRepository {
  Future<History> list(String sellerId, HistoryFilter filter);
}
