/// Calling list summary returned by `GET /list?userId={_id}`.
class CallList {
  final String id;
  final String name;
  final List<dynamic> agents;
  final String clientId;

  const CallList({
    required this.id,
    required this.name,
    required this.agents,
    required this.clientId,
  });

  factory CallList.fromJson(Map<String, dynamic> json) {
    return CallList(
      id: (json['_id'] ?? '').toString(),
      name: (json['name'] ?? 'Untitled List').toString(),
      agents: (json['agents'] as List<dynamic>?) ?? const [],
      clientId: (json['clientId'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'name': name,
      'agents': agents,
      'clientId': clientId,
    };
  }
}
