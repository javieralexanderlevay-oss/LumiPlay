import 'package:isar/isar.dart';

part 'episode_model.g.dart';

@collection
class Episode {
  Id id = Isar.autoIncrement;

  late int serieId;
  late int numero;
  late String titulo;
  late String duracion;
  late String videoLocal;

  Episode();

  Episode.create({
    required this.serieId,
    required this.numero,
    required this.titulo,
    required this.duracion,
    required this.videoLocal,
  });
}
