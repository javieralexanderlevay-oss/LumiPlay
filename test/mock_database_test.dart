import 'package:flutter_test/flutter_test.dart';
import 'package:cineverse/core/database/mock_database_service.dart';

void main() {
  late MockDatabaseService db;

  setUp(() {
    db = MockDatabaseService();
  });

  test('getMovies devuelve catálogo mock', () async {
    final movies = await db.getMovies();
    expect(movies.length, greaterThan(0));
    expect(movies.first.titulo, isNotEmpty);
  });

  test('getSeries devuelve series mock', () async {
    final series = await db.getSeries();
    expect(series.length, greaterThan(0));
  });

  test('getWatchPartyRooms devuelve salas', () async {
    final rooms = await db.getWatchPartyRooms();
    expect(rooms.length, greaterThanOrEqualTo(3));
  });

  test('login mock: usuario premium existe', () async {
    final users = await db.getUsers();
    expect(
      users.any((u) => u.email == 'premium@cineverse.com'),
      isTrue,
    );
  });
}
