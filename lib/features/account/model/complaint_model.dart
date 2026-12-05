class ComplaintModel {
  const ComplaintModel({
    required this.id,
    this.ticketId,
    required this.type,
    required this.message,
    required this.status,
    this.response,
    this.createdAt,
  });

  final String id;
  final String? ticketId;
  final String type;
  final String message;
  final String status;
  final String? response;
  final DateTime? createdAt;

  factory ComplaintModel.fromJson(Map<String, dynamic> json) {
    final rawCreatedAt = json['createdAt']?.toString();
    return ComplaintModel(
      id: (json['id'] ?? '').toString(),
      ticketId: json['ticketId']?.toString(),
      type: (json['type'] ?? '').toString(),
      message: (json['message'] ?? '').toString(),
      status: (json['status'] ?? '').toString(),
      response: json['response']?.toString(),
      createdAt:
          rawCreatedAt == null ? null : DateTime.tryParse(rawCreatedAt),
    );
  }
}

class SubmitComplaintRequest {
  const SubmitComplaintRequest({
    this.ticketId,
    required this.type,
    required this.message,
  });

  final String? ticketId;
  final String type;
  final String message;

  Map<String, dynamic> toJson() {
    final trimmedTicketId = ticketId?.trim();
    return {
      'ticketId': (trimmedTicketId != null && trimmedTicketId.isNotEmpty)
          ? trimmedTicketId
          : null,
      'type': type.trim(),
      'message': message.trim(),
    };
  }
}
