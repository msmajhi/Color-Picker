import 'package:hive/hive.dart';

part 'palette_model.g.dart';

@HiveType(typeId: 0)
class Palette extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  List<int> colors;

  Palette({required this.id, required this.name, required this.colors});
}
