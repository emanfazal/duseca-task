class Community {
  final String id;
  final String name;
  final String? imageUrl;

  const Community({
    required this.id,
    required this.name,
    this.imageUrl,
  });
}