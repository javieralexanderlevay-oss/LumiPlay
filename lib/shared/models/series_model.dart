import 'package:isar/isar.dart';

part 'series_model.g.dart';

@collection
class Series {
  Id id = Isar.autoIncrement;

  late String titulo;
  late String descripcion;
  late String poster;
  late String banner;
  late int temporadas; // Número de temporadas

  Series();

  Series.create({
    required this.titulo,
    required this.descripcion,
    required this.poster,
    required this.banner,
    required this.temporadas,
  });
}
