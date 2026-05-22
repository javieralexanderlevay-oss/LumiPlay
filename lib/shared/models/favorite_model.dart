import 'package:isar/isar.dart';

part 'favorite_model.g.dart';

@collection
class Favorite {
  Id id = Isar.autoIncrement;

  late int userId;
  late int contenidoId; // ID de la película o serie favorita

  Favorite();

  Favorite.create({
    required this.userId,
    required this.contenidoId,
  });
}
