class Category {
  final String id;
  final String name;
  final String image;
  final String description;

  Category({required this.id, required this.name, required this.image, required this.description});

  Category.fromJson(Map<String, dynamic> data)
    : id = data['idCategory'],
      name = data['strCategory'],
      image = data['strCategoryThumb'],
      description = data['strCategoryDescription'];
}
