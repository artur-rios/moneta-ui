import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:moneta_api_client/api.dart' as api;

import '../../../shared/api.dart';
import '../../reports/data/api_reports_repository.dart';
import '../domain/history.dart';

final historyRepositoryProvider = Provider<HistoryRepository>(
  (ref) => ApiHistoryRepository(ref.watch(apiProvider)),
);

/// [HistoryRepository] over the generated client.
class ApiHistoryRepository implements HistoryRepository {
  ApiHistoryRepository(this._api);

  final api.Api _api;

  @override
  Future<History> list(String sellerId, HistoryFilter filter) async {
    final period = filter.period;
    final history = (await _api.sellerHistory.sellerHistoryList(
      sellerId: sellerId,
      kind: filter.kind,
      member: filter.member,
      from: period == null ? null : ApiReportsRepository.day(period.from),
      to: period == null ? null : ApiReportsRepository.day(period.to),
    )).data;
    return History(
      entries: [
        for (final entry
            in history?.entries ?? const <api.ChangeHistoryEntry>[])
          HistoryEntry(
            at: entry.at ?? DateTime.utc(1970),
            actor: entry.actor ?? '',
            actorName: entry.actorName,
            actorEmail: entry.actorEmail,
            kind: entry.recordKind?.toJson() ?? '',
            recordId: entry.recordId ?? '',
            before: entry.before,
            after: entry.after,
          ),
      ],
      more: history?.more ?? false,
    );
  }
}
