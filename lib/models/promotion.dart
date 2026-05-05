class Promotion {
  final String id;
  final String title;
  final String description;
  final String? imageUrl;
  final String garageName; // Optional: Link promotion to a specific garage

  Promotion({
    required this.id,
    required this.title,
    required this.description,
    this.imageUrl,
    required this.garageName,
  });
}
