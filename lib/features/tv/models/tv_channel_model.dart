class TvChannel {
  final String id;
  final String name;
  final String category;
  final String logoUrl;
  final String videoUrl;
  final String currentProgram;
  final String nextProgram;
  final String epgTime;
  final bool isPremium;

  TvChannel({
    required this.id,
    required this.name,
    required this.category,
    required this.logoUrl,
    required this.videoUrl,
    required this.currentProgram,
    required this.nextProgram,
    required this.epgTime,
    required this.isPremium,
  });
}
