class WatchPartyRoom {
  late String id;
  late String name;
  late String host;
  late String movie;
  late int participants;
  late int maxParticipants;
  late String poster;
  late bool isLive;

  WatchPartyRoom({
    required this.id,
    required this.name,
    required this.host,
    required this.movie,
    required this.participants,
    required this.maxParticipants,
    required this.poster,
    required this.isLive,
  });

  WatchPartyRoom.create({
    required this.name,
    required this.host,
    required this.movie,
    required this.participants,
    required this.maxParticipants,
    required this.poster,
    required this.isLive,
  }) {
    id = name.toLowerCase().replaceAll(' ', '_') + '_' + DateTime.now().millisecondsSinceEpoch.toString();
  }
}
