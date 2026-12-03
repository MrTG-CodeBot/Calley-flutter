import 'call_item.dart';

/// Detailed calling list metrics and call entries from `GET /list/{listId}`.
class ListDetails {
  final int pending;
  final int called;
  final int rescheduled;
  final List<CallItem> calls;

  const ListDetails({
    required this.pending,
    required this.called,
    required this.rescheduled,
    required this.calls,
  });

  int get totalCalls => pending + called + rescheduled;

  factory ListDetails.fromJson(Map<String, dynamic> json) {
    final rawCalls = (json['calls'] as List<dynamic>?) ?? const [];
    return ListDetails(
      pending: _toInt(json['pending']),
      called: _toInt(json['called']),
      rescheduled: _toInt(json['rescheduled']),
      calls: rawCalls
          .whereType<Map<String, dynamic>>()
          .map(CallItem.fromJson)
          .toList(),
    );
  }

  static int _toInt(dynamic value) {
    if (value is int) return value;
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }
}
