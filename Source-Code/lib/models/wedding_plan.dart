class WeddingPlan {
  const WeddingPlan({
    required this.weddingDate,
    required this.culture,
    required this.role,
    required this.attire,
    required this.palette,
    required this.budget,
    required this.events,
  });

  final DateTime weddingDate;
  final String culture;
  final String role;
  final String attire;
  final String palette;
  final double budget;
  final List<String> events;

  Map<String, dynamic> toJson() => {
    'weddingDate': weddingDate.toIso8601String(),
    'culture': culture,
    'role': role,
    'attire': attire,
    'palette': palette,
    'budget': budget,
    'events': events,
  };

  factory WeddingPlan.fromJson(Map<String, dynamic> json) {
    final weddingDate = json['weddingDate'];
    final culture = json['culture'];
    final role = json['role'];
    final attire = json['attire'];
    final palette = json['palette'];
    final budget = json['budget'];
    final events = json['events'];
    if (weddingDate is! String ||
        culture is! String ||
        role is! String ||
        attire is! String ||
        palette is! String ||
        budget is! num ||
        events is! List ||
        events.any((event) => event is! String)) {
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
    );
  }
}
