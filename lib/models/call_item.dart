/// Individual contact call record inside `GET /list/{listId}`.
class CallItem {
  final String firstName;
  final String lastName;
  final String phone;
  final String email;
  final String company;
  final String status;
  final String? calledAt;
  final int? duration;
  final String? feedback;
  final String? rescheduledAt;
  final String? notes;

  const CallItem({
    required this.firstName,
    required this.lastName,
    required this.phone,
    required this.email,
    required this.company,
    required this.status,
    this.calledAt,
    this.duration,
    this.feedback,
    this.rescheduledAt,
    this.notes,
  });

  String get fullName {
    final combined = '$firstName $lastName'.trim();
    return combined.isEmpty ? 'Unknown Contact' : combined;
  }

  factory CallItem.fromJson(Map<String, dynamic> json) {
    final rawDuration = json['duration'];
    final parsedDuration = rawDuration is int
        ? rawDuration
        : int.tryParse(rawDuration?.toString() ?? '');

    return CallItem(
      firstName: (json['FirstName'] ?? '').toString(),
      lastName: (json['LastName'] ?? '').toString(),
      phone: (json['Phone'] ?? '').toString(),
      email: (json['Email'] ?? '').toString(),
      company: (json['Company'] ?? '').toString(),
      status: (json['status'] ?? 'pending').toString().toLowerCase(),
      calledAt: json['calledAt']?.toString(),
      duration: parsedDuration,
      feedback: json['feedback']?.toString(),
      rescheduledAt: json['rescheduledAt']?.toString(),
      notes: json['Notes']?.toString(),
    );
  }
}
