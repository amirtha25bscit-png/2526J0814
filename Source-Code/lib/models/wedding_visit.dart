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

enum VisitImportance {
  low,
  normal,
  high;

  String get label => switch (this) {
    VisitImportance.low => 'Low',
    VisitImportance.normal => 'Normal',
    VisitImportance.high => 'High',
  };

  static VisitImportance parse(String value) {
    for (final importance in values) {
      if (importance.name == value) return importance;
    }
    throw FormatException('Unknown visit importance: $value');
  }
}

class VisitChecklistItem {
  const VisitChecklistItem({
    required this.id,
    required this.label,
    required this.isDone,
  });

  final String id;
  final String label;
  final bool isDone;

  VisitChecklistItem copyWith({String? label, bool? isDone}) {
    return VisitChecklistItem(
      id: id,
      label: label ?? this.label,
      isDone: isDone ?? this.isDone,
    );
  }

  Map<String, dynamic> toJson() => {'id': id, 'label': label, 'isDone': isDone};

  factory VisitChecklistItem.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final label = json['label'];
    final isDone = json['isDone'];
    if (id is! String || label is! String || isDone is! bool) {
      throw const FormatException('Stored visit checklist item is invalid.');
    }
    return VisitChecklistItem(id: id, label: label, isDone: isDone);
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
    this.location = '',
    this.importance = VisitImportance.normal,
    this.checklist = const [],
  });

  final String id;
  final String place;
  final DateTime date;
  final String notes;
  final bool isFavorite;
  final VisitStatus status;
  final String location;
  final VisitImportance importance;
  final List<VisitChecklistItem> checklist;

  WeddingVisit copyWith({
    String? place,
    DateTime? date,
    String? notes,
    bool? isFavorite,
    VisitStatus? status,
    String? location,
    VisitImportance? importance,
    List<VisitChecklistItem>? checklist,
  }) {
    return WeddingVisit(
      id: id,
      place: place ?? this.place,
      date: date ?? this.date,
      notes: notes ?? this.notes,
      isFavorite: isFavorite ?? this.isFavorite,
      status: status ?? this.status,
      location: location ?? this.location,
      importance: importance ?? this.importance,
      checklist: checklist ?? this.checklist,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'place': place,
    'date': date.toIso8601String(),
    'notes': notes,
    'isFavorite': isFavorite,
    'status': status.name,
    'location': location,
    'importance': importance.name,
    'checklist': checklist.map((item) => item.toJson()).toList(),
  };

  factory WeddingVisit.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final place = json['place'];
    final date = json['date'];
    final notes = json['notes'];
    final isFavorite = json['isFavorite'];
    final status = json['status'];
    final location = json['location'];
    final importance = json['importance'];
    final rawChecklist = json['checklist'];
    if (id is! String ||
        place is! String ||
        date is! String ||
        notes is! String ||
        isFavorite is! bool ||
        status is! String ||
        (location != null && location is! String) ||
        (importance != null && importance is! String) ||
        (rawChecklist != null && rawChecklist is! List)) {
      throw const FormatException('Stored visit data is invalid.');
    }
    final checklist = (rawChecklist as List? ?? const []).map((item) {
      if (item is! Map<String, dynamic>) {
        throw const FormatException('Stored visit checklist item is invalid.');
      }
      return VisitChecklistItem.fromJson(item);
    }).toList();
    return WeddingVisit(
      id: id,
      place: place,
      date: DateTime.parse(date),
      notes: notes,
      isFavorite: isFavorite,
      status: VisitStatus.parse(status),
      location: location as String? ?? '',
      importance: VisitImportance.parse(importance as String? ?? 'normal'),
      checklist: checklist,
    );
  }
}
