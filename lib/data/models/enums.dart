enum ProfileMode {
  friend('friend'),
  date('date'),
  both('both');

  const ProfileMode(this.dbValue);

  final String dbValue;

  static ProfileMode fromDbValue(Object? raw) {
    if (raw is String) {
      switch (raw.trim().toLowerCase()) {
        case 'friend':
          return ProfileMode.friend;
        case 'date':
          return ProfileMode.date;
        case 'both':
          return ProfileMode.both;
      }
    }
    return ProfileMode.both;
  }
}

enum DecisionType {
  like('like'),
  pass('pass');

  const DecisionType(this.dbValue);

  final String dbValue;

  static DecisionType? fromDbValue(Object? raw) {
    if (raw is String) {
      switch (raw.trim().toLowerCase()) {
        case 'like':
          return DecisionType.like;
        case 'pass':
          return DecisionType.pass;
      }
    }
    return null;
  }
}

enum ReportReason {
  spam('spam'),
  fake('fake'),
  harassment('harassment'),
  inappropriatePhoto('inappropriate_photo'),
  underage('underage'),
  other('other');

  const ReportReason(this.dbValue);

  final String dbValue;

  static ReportReason fromDbValue(Object? raw) {
    if (raw is String) {
      for (final r in ReportReason.values) {
        if (r.dbValue == raw.trim().toLowerCase()) return r;
      }
    }
    return ReportReason.other;
  }
}
