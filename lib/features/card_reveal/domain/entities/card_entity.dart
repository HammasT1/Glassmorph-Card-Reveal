class GlassCardEntity {
  final String title;
  final String subtitle;
  final String description;
  final List<String> tags;
  final String imageUrl;
  final int accentColor;

  const GlassCardEntity({
    required this.title,
    required this.subtitle,
    required this.description,
    required this.tags,
    required this.imageUrl,
    required this.accentColor,
  });
}
