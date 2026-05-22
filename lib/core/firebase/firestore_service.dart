import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../../features/tv/models/tv_channel_model.dart';
import '../../shared/models/episode_model.dart';
import '../../shared/models/favorite_model.dart';
import '../../shared/models/history_model.dart';
import '../../shared/models/movie_model.dart';
import '../../shared/models/notification_model.dart';
import '../../shared/models/series_model.dart';
import '../../shared/models/user_model.dart';
import '../../shared/models/watch_party_room_model.dart';
import 'firebase_bootstrap.dart';
import 'firestore_mapper.dart';
import 'firestore_paths.dart';

class FirestoreService {
  FirestoreService({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  bool get available => FirebaseBootstrap.isReady;

  CollectionReference<Map<String, dynamic>> _col(String path) =>
      _db.collection(path);

  Future<List<Movie>> getMovies() async {
    final snap = await _col(FirestorePaths.movies).orderBy('legacyId').get();
    return snap.docs.map(FirestoreMapper.movieFromDoc).toList();
  }

  Future<Movie?> getMovie(int id) async {
    final q = await _col(FirestorePaths.movies)
        .where('legacyId', isEqualTo: id)
        .limit(1)
        .get();
    if (q.docs.isEmpty) return null;
    return FirestoreMapper.movieFromDoc(q.docs.first);
  }

  Future<void> saveMovie(Movie movie) async {
    await _col(FirestorePaths.movies)
        .doc('movie_${movie.id}')
        .set(FirestoreMapper.movieToMap(movie), SetOptions(merge: true));
  }

  Future<List<Series>> getSeries() async {
    final snap = await _col(FirestorePaths.series).orderBy('legacyId').get();
    return snap.docs.map(FirestoreMapper.seriesFromDoc).toList();
  }

  Future<Series?> getSeriesById(int id) async {
    final q = await _col(FirestorePaths.series)
        .where('legacyId', isEqualTo: id)
        .limit(1)
        .get();
    if (q.docs.isEmpty) return null;
    return FirestoreMapper.seriesFromDoc(q.docs.first);
  }

  Future<List<Episode>> getEpisodes(int seriesId) async {
    final snap = await _col(FirestorePaths.episodes)
        .where('serieId', isEqualTo: seriesId)
        .orderBy('numero')
        .get();
    return snap.docs.map(FirestoreMapper.episodeFromDoc).toList();
  }

  Future<List<TvChannel>> getTvChannels() async {
    final snap = await _col(FirestorePaths.tvChannels).get();
    return snap.docs.map(FirestoreMapper.tvFromDoc).toList();
  }

  Future<List<User>> getUsers() async {
    final snap = await _col(FirestorePaths.users).get();
    return snap.docs.map(FirestoreMapper.userFromDoc).toList();
  }

  Future<User?> getUserByAuthUid(String uid) async {
    final q = await _col(FirestorePaths.users)
        .where('authUid', isEqualTo: uid)
        .limit(1)
        .get();
    if (q.docs.isEmpty) return null;
    return FirestoreMapper.userFromDoc(q.docs.first);
  }

  Future<void> saveUser(User user, {required String authUid}) async {
    await _col(FirestorePaths.users)
        .doc(authUid)
        .set(FirestoreMapper.userToMap(user, uid: authUid), SetOptions(merge: true));
  }

  Future<List<Favorite>> getFavorites(int userId) async {
    final snap = await _col(FirestorePaths.favorites)
        .where('userId', isEqualTo: userId)
        .get();
    return snap.docs.map(FirestoreMapper.favoriteFromDoc).toList();
  }

  Future<List<History>> getHistory(int userId) async {
    final snap = await _col(FirestorePaths.history)
        .where('userId', isEqualTo: userId)
        .orderBy('fecha', descending: true)
        .get();
    return snap.docs.map(FirestoreMapper.historyFromDoc).toList();
  }

  Future<List<Notification>> getNotifications() async {
    final snap = await _col(FirestorePaths.notifications)
        .orderBy('fecha', descending: true)
        .get();
    return snap.docs.map(FirestoreMapper.notificationFromDoc).toList();
  }

  Future<List<WatchPartyRoom>> getWatchPartyRooms() async {
    final snap = await _col(FirestorePaths.watchPartyRooms).get();
    return snap.docs.map(FirestoreMapper.roomFromDoc).toList();
  }

  Future<bool> isSeeded() async {
    final doc = await _db
        .collection(FirestorePaths.appMeta)
        .doc(FirestorePaths.seedFlag)
        .get();
    return doc.exists;
  }

  Future<void> markSeeded() async {
    await _db.collection(FirestorePaths.appMeta).doc(FirestorePaths.seedFlag).set({
      'at': FieldValue.serverTimestamp(),
      'version': 1,
    });
  }

  Future<void> seedFromMock({
    required List<Movie> movies,
    required List<Series> series,
    required List<Episode> episodes,
    required List<TvChannel> channels,
    required List<User> users,
    required List<Notification> notifications,
    required List<WatchPartyRoom> rooms,
  }) async {
    if (!available) return;
    if (await isSeeded()) return;

    final batch = _db.batch();
    for (final m in movies) {
      batch.set(
        _col(FirestorePaths.movies).doc('movie_${m.id}'),
        FirestoreMapper.movieToMap(m),
      );
    }
    for (final s in series) {
      batch.set(
        _col(FirestorePaths.series).doc('series_${s.id}'),
        FirestoreMapper.seriesToMap(s),
      );
    }
    for (final e in episodes) {
      batch.set(
        _col(FirestorePaths.episodes).doc('ep_${e.serieId}_${e.numero}'),
        {
          'legacyId': e.id,
          'serieId': e.serieId,
          'numero': e.numero,
          'titulo': e.titulo,
          'duracion': e.duracion,
          'streamUrl': e.videoLocal,
          'videoLocal': e.videoLocal,
        },
      );
    }
    for (final c in channels) {
      batch.set(
        _col(FirestorePaths.tvChannels).doc(c.id),
        FirestoreMapper.tvToMap(c),
      );
    }
    for (final u in users) {
      batch.set(
        _col(FirestorePaths.users).doc('user_${u.id}'),
        FirestoreMapper.userToMap(u),
      );
    }
    for (final n in notifications) {
      batch.set(
        _col(FirestorePaths.notifications).doc('notif_${n.id}'),
        {
          'legacyId': n.id,
          'titulo': n.titulo,
          'mensaje': n.mensaje,
          'fecha': Timestamp.fromDate(n.fecha),
        },
      );
    }
    for (final r in rooms) {
      batch.set(
        _col(FirestorePaths.watchPartyRooms).doc(r.id),
        {
          'name': r.name,
          'host': r.host,
          'movie': r.movie,
          'participants': r.participants,
          'maxParticipants': r.maxParticipants,
          'poster': r.poster,
          'isLive': r.isLive,
        },
      );
    }
    await batch.commit();
    await markSeeded();
    if (kDebugMode) debugPrint('[CineVerse] Firestore sembrado con catálogo demo');
  }
}
