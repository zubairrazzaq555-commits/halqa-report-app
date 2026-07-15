/// Holds the complete state of a monthly report draft.
///
/// This is a local-only model used for form state management.
/// Firestore submission will be implemented in a later milestone.
class ReportDraft {
  final String monthYear;
  final Map<String, Map<String, int>> manpower;
  final Map<String, Map<String, int>> activities;
  final Map<String, int> statistics;
  final Map<String, String> comments;

  const ReportDraft({
    required this.monthYear,
    required this.manpower,
    required this.activities,
    required this.statistics,
    required this.comments,
  });

  /// Create an empty draft initialized with zeros for the given month.
  factory ReportDraft.empty(String monthYear) {
    return ReportDraft(
      monthYear: monthYear,
      manpower: {
        'ruqafa': {'total': 0, 'increase': 0, 'decrease': 0},
        'karkunan': {'total': 0, 'increase': 0, 'decrease': 0},
        'circle_karkunan': {'total': 0, 'increase': 0, 'decrease': 0},
      },
      activities: {
        'circle_meeting': {'planned': 0, 'held': 0, 'attendance_circle': 0},
        'dars_e_quran': {'planned': 0, 'held': 0, 'attendance_circle': 0},
        'rawabit_party': {'planned': 0, 'held': 0, 'attendance_circle': 0},
      },
      statistics: {
        'rawabit_total': 0,
        'rawabit_increase': 0,
        'ijtima_aam_attendance': 0,
        'library_books': 0,
      },
      comments: {
        'programs_attended': '',
        'general_comments': '',
      },
    );
  }

  // ── Manpower helpers ────────────────────────────────────────

  /// Returns a new draft with a single manpower field updated.
  ReportDraft withManpower(String category, String field, int value) {
    final updated = Map<String, Map<String, int>>.from(
      manpower.map((k, v) => MapEntry(k, Map<String, int>.from(v))),
    );
    if (updated.containsKey(category)) {
      updated[category]![field] = value;
    }
    return copyWith(manpower: updated);
  }

  // ── Activity helpers ────────────────────────────────────────

  /// Returns a new draft with a single activity field updated.
  ReportDraft withActivity(String category, String field, int value) {
    final updated = Map<String, Map<String, int>>.from(
      activities.map((k, v) => MapEntry(k, Map<String, int>.from(v))),
    );
    if (updated.containsKey(category)) {
      updated[category]![field] = value;
    }
    return copyWith(activities: updated);
  }

  // ── Statistic helpers ───────────────────────────────────────

  /// Returns a new draft with a single statistic field updated.
  ReportDraft withStatistic(String field, int value) {
    final updated = Map<String, int>.from(statistics);
    updated[field] = value;
    return copyWith(statistics: updated);
  }

  // ── Comment helpers ─────────────────────────────────────────

  /// Returns a new draft with a single comment field updated.
  ReportDraft withComment(String field, String value) {
    final updated = Map<String, String>.from(comments);
    updated[field] = value;
    return copyWith(comments: updated);
  }

  // ── copyWith ────────────────────────────────────────────────

  ReportDraft copyWith({
    String? monthYear,
    Map<String, Map<String, int>>? manpower,
    Map<String, Map<String, int>>? activities,
    Map<String, int>? statistics,
    Map<String, String>? comments,
  }) {
    return ReportDraft(
      monthYear: monthYear ?? this.monthYear,
      manpower: manpower ?? this.manpower,
      activities: activities ?? this.activities,
      statistics: statistics ?? this.statistics,
      comments: comments ?? this.comments,
    );
  }

  /// Converts the draft to a flat map for debugging / console output.
  Map<String, dynamic> toDebugMap() {
    return {
      'monthYear': monthYear,
      'manpower': manpower,
      'activities': activities,
      'statistics': statistics,
      'comments': comments,
    };
  }

  @override
  String toString() => 'ReportDraft($monthYear)';
}
