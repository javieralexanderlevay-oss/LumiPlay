import 'package:isar/isar.dart';

part 'user_model.g.dart';

@collection
class User {
  Id id = Isar.autoIncrement;

  late String nombre;
  late String email;
  late String avatar;
  late String plan; // E.g., 'free', 'premium'
  late DateTime fechaRegistro;
  late DateTime ultimaConexion;
  bool isAdmin = false;

  User();

  User.create({
    required this.nombre,
    required this.email,
    required this.avatar,
    required this.plan,
    required this.fechaRegistro,
    required this.ultimaConexion,
    this.isAdmin = false,
  });
}
