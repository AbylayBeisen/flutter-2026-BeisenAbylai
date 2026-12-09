class Mentor {
  final int id;
  final String fullName;
  final String specialty;
  final String department;
  final double rating;
  final String bio;
  final String? avatarUrl;

  const Mentor({
    required this.id,
    required this.fullName,
    required this.specialty,
    required this.department,
    required this.rating,
    required this.bio,
    this.avatarUrl,
  });

  factory Mentor.fromJson(Map<String, dynamic> json) {
    final rawId = json['id'];
    final id = rawId is int ? rawId : int.tryParse(rawId.toString()) ?? 0;
    final firstName = json['firstName'] as String? ?? '';
    final lastName = json['lastName'] as String? ?? '';
    final nameFromParts = '$firstName $lastName'.trim();
    final fullName = (json['fullName'] as String?)?.trim().isNotEmpty == true
        ? (json['fullName'] as String).trim()
        : (nameFromParts.isNotEmpty ? nameFromParts : 'Unknown Mentor');

    final company = json['company'] as Map<String, dynamic>?;
    final department = (json['department'] as String?)?.trim().isNotEmpty == true
        ? (json['department'] as String).trim()
        : ((company?['department'] as String?)?.trim().isNotEmpty == true
        ? (company!['department'] as String).trim()
        : 'General');

    final specialty = (json['specialty'] as String?)?.trim().isNotEmpty == true
        ? (json['specialty'] as String).trim()
        : ((company?['title'] as String?)?.trim().isNotEmpty == true
        ? (company!['title'] as String).trim()
        : 'Mentorship');

    final rawRating = json['rating'] ?? json['age'] ?? 4.5;
    final rating = rawRating is num
        ? (rawRating > 5 ? 4.8 : rawRating.toDouble())
        : double.tryParse(rawRating.toString()) ?? 4.5;

    final address = json['address'] as Map<String, dynamic>?;
    final city = address?['city'] as String?;
    final bio = (json['bio'] as String?)?.trim().isNotEmpty == true
        ? (json['bio'] as String).trim()
        : '$fullName mentors in $specialty within $department${city != null ? ' ($city)' : ''}.';

    final rawAvatar = json['avatarUrl'] ?? json['image'];
    final avatarUrl = rawAvatar is String && rawAvatar.trim().isNotEmpty ? rawAvatar.trim() : null;

    return Mentor(
      id: id,
      fullName: fullName,
      specialty: specialty,
      department: department,
      rating: rating,
      bio: bio,
      avatarUrl: avatarUrl,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'fullName': fullName,
      'specialty': specialty,
      'department': department,
      'rating': rating,
      'bio': bio,
      if (avatarUrl != null) 'avatarUrl': avatarUrl,
    };
  }
}

class MentorsPage {
  final List<Mentor> items;
  final int total;
  final bool fromCache;
  final DateTime? cachedAt;

  const MentorsPage({
    required this.items,
    required this.total,
    this.fromCache = false,
    this.cachedAt,
  });
}