import 'package:flutter/material.dart';

enum EventCategory {
  tech('Tech', Icons.computer),
  culture('Culture', Icons.palette),
  sports('Sports', Icons.sports_basketball),
  science('Science', Icons.science),
  career('Career', Icons.work);

  const EventCategory(this.label, this.icon);
  final String label;
  final IconData icon;
}

sealed class Countdown {
  const Countdown();
}

class Upcoming extends Countdown {
  const Upcoming(this.duration);
  final Duration duration;
}

class Started extends Countdown {
  const Started(this.duration);
  final Duration duration;
}

class Ended extends Countdown {
  const Ended();
}

class Event {
  const Event({
    required this.title,
    required this.category,
    required this.when,
    required this.location,
    required this.limit,
    List<String> attendees = const [],
    this.mode = false,
    this.description,
    this.favourite = false,
  }) : _attendees = attendees;

  Event.empty()
      : title = '',
        category = EventCategory.tech,
        when = DateTime.now().add(const Duration(days: 1)),
        location = '',
        limit = 40,
        _attendees = [],
        mode = false,
        description = null,
        favourite = false;

  final String title;
  final EventCategory category;
  final DateTime when;
  final String location;
  final int limit;
  final List<String> _attendees;
  final bool mode;
  final String? description;
  final bool favourite;

  List<String> get attendees => List.unmodifiable(_attendees);

  int get count => _attendees.length;

  ({int taken, int free}) get places {
    final taken = count;
    final free = limit - taken;
    return (taken: taken, free: free < 0 ? 0 : free);
  }

  bool get isFull => count >= limit;

  bool get isPast => DateTime.now().isAfter(when);

  bool containsUser(String name) => _attendees.contains(name);

  Countdown get countdown {
    final now = DateTime.now();
    if (now.isBefore(when)) {
      return Upcoming(when.difference(now));
    } else if (now.difference(when).inHours < 2) {
      return Started(now.difference(when));
    } else {
      return Ended();
    }
  }

  Event copyWith({
    String? title,
    EventCategory? category,
    DateTime? when,
    String? location,
    int? limit,
    List<String>? attendees,
    bool? mode,
    String? description,
    bool? favourite,
  }) {
    return Event(
      title: title ?? this.title,
      category: category ?? this.category,
      when: when ?? this.when,
      location: location ?? this.location,
      limit: limit ?? this.limit,
      attendees: attendees ?? _attendees,
      mode: mode ?? this.mode,
      description: description ?? this.description,
      favourite: favourite ?? this.favourite,
    );
  }
}

Color categoryColor(EventCategory category, ColorScheme colorScheme) {
  return switch (category) {
    EventCategory.tech => colorScheme.primary,
    EventCategory.culture => colorScheme.secondary,
    EventCategory.sports => colorScheme.tertiary,
    EventCategory.science => colorScheme.primaryContainer,
    EventCategory.career => colorScheme.secondaryContainer,
  };
}

final seedEvents = <Event>[
  Event(
    title: 'Flutter Hackathon 2026: Build the Future with Cross-Platform Mobile Applications',
    category: EventCategory.tech,
    when: DateTime.now().add(const Duration(days: 2, hours: 3)),
    location: 'https://kbtu.kz/hackathon',
    limit: 40,
    attendees: ['Aida Akhmetova', 'Dias Nurlanov'],
    mode: true,
    description: 'Annual student hackathon focusing on mobile engineering.',
    favourite: true,
  ),
  Event(
    title: 'Robotics Workshop',
    category: EventCategory.science,
    when: DateTime.now().add(const Duration(days: 5)),
    location: 'Lab 304',
    limit: 15,
    attendees: ['Alikhan Bekov'],
    mode: false,
    description: 'Hands-on session with microcontrollers.',
  ),
  Event(
    title: 'University Football Cup',
    category: EventCategory.sports,
    when: DateTime.now().subtract(const Duration(days: 1)),
    location: 'Main Stadium',
    limit: 22,
    attendees: ['Yerlan Sadyk', 'Arman Kairat'],
    mode: false,
    favourite: true,
  ),
  Event(
    title: 'Art & Design Exhibition',
    category: EventCategory.culture,
    when: DateTime.now().add(const Duration(days: 7)),
    location: 'Gallery Hall',
    limit: 50,
    attendees: [],
    mode: false,
  ),
  Event(
    title: 'Career Fair Spring 2026',
    category: EventCategory.career,
    when: DateTime.now().add(const Duration(days: 10)),
    location: 'https://career.kbtu.kz',
    limit: 100,
    attendees: ['Kamila Dosym'],
    mode: true,
    description: 'Meet leading tech companies and employers.',
  ),
  Event(
    title: 'AI & Machine Learning Meetup',
    category: EventCategory.tech,
    when: DateTime.now().add(const Duration(days: 3)),
    location: 'Auditorium 101',
    limit: 30,
    attendees: ['Aida Akhmetova', 'Dias Nurlanov', 'Alikhan Bekov'],
    mode: false,
  ),
  Event(
    title: 'Debate Club Tournament',
    category: EventCategory.culture,
    when: DateTime.now().add(const Duration(days: 4)),
    location: 'Conference Hall B',
    limit: 20,
    attendees: [],
    mode: false,
  ),
  Event(
    title: 'Physics Olympiad Prep',
    category: EventCategory.science,
    when: DateTime.now().subtract(const Duration(days: 3)),
    location: 'Room 205',
    limit: 10,
    attendees: ['Yerlan Sadyk'],
    mode: false,
  ),
  Event(
    title: 'Startup Pitch Night',
    category: EventCategory.career,
    when: DateTime.now().add(const Duration(days: 12)),
    location: 'https://zoom.us/startup',
    limit: 60,
    attendees: [],
    mode: true,
  ),
  Event(
    title: 'Basketball Friendly Match',
    category: EventCategory.sports,
    when: DateTime.now().add(const Duration(days: 6)),
    location: 'Sport Complex',
    limit: 12,
    attendees: ['Arman Kairat', 'Kamila Dosym'],
    mode: false,
  ),
  Event(
    title: 'Cybersecurity Intro',
    category: EventCategory.tech,
    when: DateTime.now().add(const Duration(days: 8)),
    location: 'Lab 402',
    limit: 25,
    attendees: [],
    mode: false,
  ),
  Event(
    title: 'Symphony Orchestra Concert',
    category: EventCategory.culture,
    when: DateTime.now().add(const Duration(days: 15)),
    location: 'City Concert Hall',
    limit: 150,
    attendees: ['Aida Akhmetova'],
    mode: false,
    description: 'Classical masterpieces performed by students and guests.',
  ),
];