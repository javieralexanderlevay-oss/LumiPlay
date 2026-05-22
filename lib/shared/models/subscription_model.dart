import 'package:isar/isar.dart';

part 'subscription_model.g.dart';

@collection
class Subscription {
  Id id = Isar.autoIncrement;

  late String tipo; // E.g., 'free', 'premium'
  late String estado; // E.g., 'active', 'expired', 'canceled'

  Subscription();

  Subscription.create({
    required this.tipo,
    required this.estado,
  });
}
