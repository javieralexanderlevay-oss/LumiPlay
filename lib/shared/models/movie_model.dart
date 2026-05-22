import 'package:isar/isar.dart';

part 'movie_model.g.dart';

@collection
class Movie {
  Id id = Isar.autoIncrement;

  late String titulo;
  late String descripcion;
  late String poster;
  late String banner;
  late String duracion;
  late String categoria;
  late double rating;
  late String trailer;
  late String videoLocal;
  late DateTime fechaEstreno;
  late bool favorito;

  Movie();

  Movie.create({
    required this.titulo,
    required this.descripcion,
    required this.poster,
    required this.banner,
    required this.duracion,
    required this.categoria,
    required this.rating,
    required this.trailer,
    required this.videoLocal,
    required this.fechaEstreno,
    required this.favorito,
  });
}
