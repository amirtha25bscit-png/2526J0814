enum VisitStatus {
  planned,
  visited,
  rescheduled;

  String get label => switch (this) {
    VisitStatus.planned => 'Planned',
    VisitStatus.visited => 'Visited',
    VisitStatus.rescheduled => 'Rescheduled',
  };

  static VisitStatus parse(String value) {
    for (final status in values) {
      if (status.name == value) return status;
    }
    throw FormatException('Unknown visit status: $value');
  }
}

class WeddingVisit {
  const WeddingVisit({
    required this.id,
    required this.place,
    required this.date,
    required this.notes,
    required this.isFavorite,
    required this.status,
  });

  final String id;
  final String place;
  final DateTime date;
  final String notes;
  final bool isFavorite;
  final VisitStatus status;

  WeddingVisit copyWith({
    String? place,
    DateTime? date,
    String? notes,
    bool? isFavorite,
    VisitStatus? status,
  }) {
    return WeddingVisit(
      id: id,
      place: place ?? this.place,
      date: date ?? this.date,
      notes: notes ?? this.notes,
      isFavorite: isFavorite ?? this.isFavorite,
      status: status ?? this.status,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'place': place,
    'date': date.toIso8601String(),
    'notes': notes,
    'isFavorite': isFavorite,
    'status': status.name,
  };

  factory WeddingVisit.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final place = json['place'];
    final date = json['date'];
    final notes = json['notes'];
    final isFavorite = json['isFavorite'];
    final status = json['status'];
    if (id is! String ||
        place is! String ||
        date is! String ||
        notes is! String ||
        isFavorite is! bool ||
        status is! String) {
      throw const FormatException('Stored visit data is invalid.');
    }
    return WeddingVisit(
      id: id,
      place: place,
      date: DateTime.parse(date),
      notes: notes,
      isFavorite: isFavorite,
      status: VisitStatus.parse(status),
    );
  }
}
