class WeddingPlan {
  const WeddingPlan({
    required this.weddingDate,
    required this.culture,
    required this.role,
    required this.attire,
    required this.palette,
    required this.budget,
    required this.events,
    this.milestones = const [],
  });

  final DateTime weddingDate;
  final String culture;
  final String role;
  final String attire;
  final String palette;
  final double budget;
  final List<String> events;
  final List<WeddingMilestone> milestones;

  Map<String, dynamic> toJson() => {
    'weddingDate': weddingDate.toIso8601String(),
    'culture': culture,
    'role': role,
    'attire': attire,
    'palette': palette,
    'budget': budget,
    'events': events,
    'milestones': milestones.map((milestone) => milestone.toJson()).toList(),
  };

  factory WeddingPlan.fromJson(Map<String, dynamic> json) {
    final weddingDate = json['weddingDate'];
    final culture = json['culture'];
    final role = json['role'];
    final attire = json['attire'];
    final palette = json['palette'];
    final budget = json['budget'];
    final events = json['events'];
    final milestones = json['milestones'] ?? const [];
    if (weddingDate is! String ||
        culture is! String ||
        role is! String ||
        attire is! String ||
        palette is! String ||
        budget is! num ||
        events is! List ||
        events.any((event) => event is! String) ||
        milestones is! List ||
        milestones.any((milestone) => milestone is! Map<String, dynamic>)) {
      throw const FormatException('Stored wedding plan is invalid.');
    }
    return WeddingPlan(
      weddingDate: DateTime.parse(weddingDate),
      culture: culture,
      role: role,
      attire: attire,
      palette: palette,
      budget: budget.toDouble(),
      events: events.cast<String>(),
      milestones: milestones
          .cast<Map<String, dynamic>>()
          .map(WeddingMilestone.fromJson)
          .toList(),
    );
  }
}

enum WeddingMilestonePriority { low, medium, high }

class WeddingMilestone {
  const WeddingMilestone({
    required this.title,
    required this.dueDate,
    required this.priority,
    this.isCompleted = false,
  });

  final String title;
  final DateTime dueDate;
  final WeddingMilestonePriority priority;
  final bool isCompleted;

  WeddingMilestone copyWith({bool? isCompleted}) => WeddingMilestone(
    title: title,
    dueDate: dueDate,
    priority: priority,
    isCompleted: isCompleted ?? this.isCompleted,
  );

  Map<String, dynamic> toJson() => {
    'title': title,
    'dueDate': dueDate.toIso8601String(),
    'priority': priority.name,
    'isCompleted': isCompleted,
  };

  factory WeddingMilestone.fromJson(Map<String, dynamic> json) {
    final title = json['title'];
    final dueDate = json['dueDate'];
    final priority = json['priority'];
    final isCompleted = json['isCompleted'];
    if (title is! String ||
        dueDate is! String ||
        priority is! String ||
        isCompleted is! bool) {
      throw const FormatException('Stored wedding milestone is invalid.');
    }
    final parsedPriority = WeddingMilestonePriority.values
        .where((value) => value.name == priority)
        .firstOrNull;
    if (parsedPriority == null) {
      throw const FormatException(
        'Stored wedding milestone priority is invalid.',
      );
    }
    return WeddingMilestone(
      title: title,
      dueDate: DateTime.parse(dueDate),
      priority: parsedPriority,
      isCompleted: isCompleted,
    );
  }
}
