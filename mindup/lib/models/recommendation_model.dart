class Recommendation {
  final String title;
  final String description;
  final String? category;
  final String? priority;
  final String? icon; // free-text key, mapped to an icon in the UI
  final String? action;
  final bool isMock;

  const Recommendation({
    required this.title,
    required this.description,
    this.category,
    this.priority,
    this.icon,
    this.action,
    this.isMock = false,
  });

  /// Expected keys: title, description (required); category, priority, icon,
  /// action (optional).
  factory Recommendation.fromJson(Map<String, dynamic> j) {
    final title = j['title'];
    final description = j['description'];
    if (title is! String || description is! String) {
      throw const FormatException('Recommendation needs title and description');
    }
    return Recommendation(
      title: title,
      description: description,
      category: j['category'] as String?,
      priority: j['priority']?.toString(),
      icon: j['icon'] as String?,
      action: j['action'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'title': title,
        'description': description,
        'category': category,
        'priority': priority,
      };
}
