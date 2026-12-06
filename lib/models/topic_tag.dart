class TopicTag {
  final String name;
  final String domain;

  const TopicTag({
    required this.name,
    this.domain = 'Umum',
  });

  String get normalizedName => name.trim().toLowerCase();

  Map<String, dynamic> toJson() => {
        'name': name,
        'domain': domain,
      };

  factory TopicTag.fromJson(Map<String, dynamic> json) {
    return TopicTag(
      name: (json['name'] ?? '').toString(),
      domain: (json['domain'] ?? 'Umum').toString(),
    );
  }
}
