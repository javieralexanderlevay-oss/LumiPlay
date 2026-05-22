import 'package:isar/isar.dart';

part 'history_model.g.dart';

@collection
class History {
  Id id = Isar.autoIncrement;

  late int userId;
  late int contenidoId;
  late double progreso; // Progreso en porcentaje (0.0 a 1.0)
  late int ultimoSegundo; // Último segundo reproducido
  late DateTime fecha;

  History();

  History.create({
    required this.userId,
    required this.contenidoId,
    required this.progreso,
    required this.ultimoSegundo,
    required this.fecha,
  });
}
