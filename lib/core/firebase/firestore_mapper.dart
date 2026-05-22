import 'package:cloud_firestore/cloud_firestore.dart';
import '../../features/tv/models/tv_channel_model.dart';
import '../../shared/models/episode_model.dart';
import '../../shared/models/favorite_model.dart';
import '../../shared/models/history_model.dart';
import '../../shared/models/movie_model.dart';
import '../../shared/models/notification_model.dart';
import '../../shared/models/series_model.dart';
import '../../shared/models/user_model.dart';
import '../../shared/models/watch_party_room_model.dart';

abstract final class FirestoreMapper {
  static int _idFromDoc(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>?;
    final legacy = data?['legacyId'];
    if (legacy is int) return legacy;
    return int.tryParse(doc.id) ?? doc.id.hashCode.abs() % 100000;
  }

  static Movie movieFromDoc(DocumentSnapshot doc) {
    final d = doc.data()! as Map<String, dynamic>;
    final m = Movie.create(
      titulo: d['titulo'] as String? ?? '',
      descripcion: d['descripcion'] as String? ?? '',
      poster: d['poster'] as String? ?? '',
      banner: d['banner'] as String? ?? '',
      duracion: d['duracion'] as String? ?? '',
      categoria: d['categoria'] as String? ?? 'General',
      rating: (d['rating'] as num?)?.toDouble() ?? 0,
      trailer: d['trailer'] as String? ?? '',
      videoLocal: d['streamUrl'] as String? ?? d['videoLocal'] as String? ?? '',
      fechaEstreno: (d['fechaEstreno'] as Timestamp?)?.toDate() ?? DateTime.now(),
      favorito: d['favorito'] as bool? ?? false,
    );
    m.id = _idFromDoc(doc);
    return m;
  }

  static Map<String, dynamic> movieToMap(Movie m) => {
        'legacyId': m.id,
        'titulo': m.titulo,
        'descripcion': m.descripcion,
        'poster': m.poster,
        'banner': m.banner,
        'duracion': m.duracion,
        'categoria': m.categoria,
        'rating': m.rating,
        'trailer': m.trailer,
        'streamUrl': m.videoLocal,
        'videoLocal': m.videoLocal,
        'fechaEstreno': Timestamp.fromDate(m.fechaEstreno),
        'favorito': m.favorito,
        'type': 'movie',
      };

  static Series seriesFromDoc(DocumentSnapshot doc) {
    final d = doc.data()! as Map<String, dynamic>;
    final s = Series.create(
      titulo: d['titulo'] as String? ?? '',
      descripcion: d['descripcion'] as String? ?? '',
      poster: d['poster'] as String? ?? '',
      banner: d['banner'] as String? ?? '',
      temporadas: (d['temporadas'] as num?)?.toInt() ?? 1,
    );
    s.id = _idFromDoc(doc);
    return s;
  }

  static Map<String, dynamic> seriesToMap(Series s) => {
        'legacyId': s.id,
        'titulo': s.titulo,
        'descripcion': s.descripcion,
        'poster': s.poster,
        'banner': s.banner,
        'temporadas': s.temporadas,
        'type': 'series',
      };

  static Episode episodeFromDoc(DocumentSnapshot doc) {
    final d = doc.data()! as Map<String, dynamic>;
    final e = Episode.create(
      serieId: (d['serieId'] as num?)?.toInt() ?? (d['seriesId'] as num?)?.toInt() ?? 0,
      numero: (d['numero'] as num?)?.toInt() ?? 1,
      titulo: d['titulo'] as String? ?? '',
      duracion: d['duracion'] as String? ?? '',
      videoLocal: d['streamUrl'] as String? ?? d['videoLocal'] as String? ?? '',
    );
    e.id = _idFromDoc(doc);
    return e;
  }

  static TvChannel tvFromDoc(DocumentSnapshot doc) {
    final d = doc.data()! as Map<String, dynamic>;
    return TvChannel(
      id: doc.id,
      name: d['name'] as String? ?? '',
      category: d['category'] as String? ?? 'General',
      logoUrl: d['logoUrl'] as String? ?? '',
      videoUrl: d['streamUrl'] as String? ?? d['videoUrl'] as String? ?? '',
      currentProgram: d['currentProgram'] as String? ?? '',
      nextProgram: d['nextProgram'] as String? ?? '',
      epgTime: d['epgTime'] as String? ?? '',
      isPremium: d['isPremium'] as bool? ?? false,
    );
  }

  static Map<String, dynamic> tvToMap(TvChannel c) => {
        'name': c.name,
        'category': c.category,
        'logoUrl': c.logoUrl,
        'streamUrl': c.videoUrl,
        'videoUrl': c.videoUrl,
        'isPremium': c.isPremium,
        'currentProgram': c.currentProgram,
        'nextProgram': c.nextProgram,
        'epgTime': c.epgTime,
      };

  static User userFromDoc(DocumentSnapshot doc) {
    final d = doc.data()! as Map<String, dynamic>;
    final u = User.create(
      nombre: d['nombre'] as String? ?? 'Usuario',
      email: d['email'] as String? ?? '',
      avatar: d['avatar'] as String? ?? '',
      plan: d['plan'] as String? ?? 'free',
      fechaRegistro: (d['fechaRegistro'] as Timestamp?)?.toDate() ?? DateTime.now(),
      ultimaConexion: (d['ultimaConexion'] as Timestamp?)?.toDate() ?? DateTime.now(),
      isAdmin: d['isAdmin'] as bool? ?? false,
    );
    u.id = _idFromDoc(doc);
    return u;
  }

  static Map<String, dynamic> userToMap(User u, {String? uid}) => {
        if (uid != null) 'authUid': uid,
        'legacyId': u.id,
        'nombre': u.nombre,
        'email': u.email,
        'avatar': u.avatar,
        'plan': u.plan,
        'fechaRegistro': Timestamp.fromDate(u.fechaRegistro),
        'ultimaConexion': Timestamp.fromDate(u.ultimaConexion),
        'isAdmin': u.isAdmin,
      };

  static Favorite favoriteFromDoc(DocumentSnapshot doc) {
    final d = doc.data()! as Map<String, dynamic>;
    final f = Favorite.create(
      userId: (d['userId'] as num?)?.toInt() ?? 0,
      contenidoId: (d['contenidoId'] as num?)?.toInt() ?? 0,
    );
    f.id = _idFromDoc(doc);
    return f;
  }

  static History historyFromDoc(DocumentSnapshot doc) {
    final d = doc.data()! as Map<String, dynamic>;
    final h = History.create(
      userId: (d['userId'] as num?)?.toInt() ?? 0,
      contenidoId: (d['contenidoId'] as num?)?.toInt() ?? 0,
      progreso: (d['progreso'] as num?)?.toDouble() ?? 0,
      ultimoSegundo: (d['ultimoSegundo'] as num?)?.toInt() ?? 0,
      fecha: (d['fecha'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
    h.id = _idFromDoc(doc);
    return h;
  }

  static Notification notificationFromDoc(DocumentSnapshot doc) {
    final d = doc.data()! as Map<String, dynamic>;
    final n = Notification.create(
      titulo: d['titulo'] as String? ?? '',
      mensaje: d['mensaje'] as String? ?? '',
      fecha: (d['fecha'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
    n.id = _idFromDoc(doc);
    return n;
  }

  static WatchPartyRoom roomFromDoc(DocumentSnapshot doc) {
    final d = doc.data()! as Map<String, dynamic>;
    return WatchPartyRoom(
      id: doc.id,
      name: d['name'] as String? ?? '',
      host: d['host'] as String? ?? '',
      movie: d['movie'] as String? ?? '',
      participants: (d['participants'] as num?)?.toInt() ?? 0,
      maxParticipants: (d['maxParticipants'] as num?)?.toInt() ?? 8,
      poster: d['poster'] as String? ?? '',
      isLive: d['isLive'] as bool? ?? false,
    );
  }
}
