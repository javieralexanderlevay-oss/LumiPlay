import 'package:isar/isar.dart';

part 'notification_model.g.dart';

@collection
class Notification {
  Id id = Isar.autoIncrement;

  late String titulo;
  late String mensaje;
  late DateTime fecha;

  Notification();

  Notification.create({
    required this.titulo,
    required this.mensaje,
    required this.fecha,
  });
}
