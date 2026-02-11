class Layout {
  const Layout({
    this.id,
    required this.name,
    required this.aisles,
  });

  final String? id;
  final String name;
  final List<Aisle> aisles;
}

class Aisle{
  const Aisle({required this.name, required this.categories});

  final String name;
  final List<String> categories;
}