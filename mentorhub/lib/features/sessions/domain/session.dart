class MentorshipSession {
  final String id;
  final int mentorId;
  final String topic;
  final String scheduledDate;
  final String status;
  final String? notes;
  final String? photoPath;

  const MentorshipSession({
    required this.id,
    required this.mentorId,
    required this.topic,
    required this.scheduledDate,
    required this.status,
    this.notes,
    this.photoPath,
  });

  factory MentorshipSession.fromJson(Map<String, dynamic> json) {
    final rawId = json['id'] ?? '';
    final rawMentorId = json['mentorId'];
    final mentorId = rawMentorId is int
        ? rawMentorId
        : int.tryParse(rawMentorId.toString()) ?? 0;
    return MentorshipSession(
      id: rawId.toString(),
      mentorId: mentorId,
      topic: (json['topic'] as String? ?? '').trim(),
      scheduledDate: (json['scheduledDate'] as String? ?? '').trim(),
      status: (json['status'] as String? ?? 'planned').trim(),
      notes: (json['notes'] as String?)?.trim().isNotEmpty == true
          ? (json['notes'] as String).trim()
          : null,
      photoPath: (json['photoPath'] as String?)?.trim().isNotEmpty == true
          ? (json['photoPath'] as String).trim()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'mentorId': mentorId,
      'topic': topic,
      'scheduledDate': scheduledDate,
      'status': status,
      if (notes != null) 'notes': notes,
      if (photoPath != null) 'photoPath': photoPath,
    };
  }

  MentorshipSession copyWith({
    String? id,
    int? mentorId,
    String? topic,
    String? scheduledDate,
    String? status,
    String? notes,
    bool clearNotes = false,
    String? photoPath,
    bool clearPhoto = false,
  }) {
    return MentorshipSession(
      id: id ?? this.id,
      mentorId: mentorId ?? this.mentorId,
      topic: topic ?? this.topic,
      scheduledDate: scheduledDate ?? this.scheduledDate,
      status: status ?? this.status,
      notes: clearNotes ? null : (notes ?? this.notes),
      photoPath: clearPhoto ? null : (photoPath ?? this.photoPath),
    );
  }
}