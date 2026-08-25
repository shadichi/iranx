// Project imports:
import 'category.dart';

class Module {
  final String name;
  final String slug;
  final List<Category> categories;
  final String id;

  const Module({
    required this.id,
    required this.name,
    required this.slug,
    required this.categories,
  });
}
