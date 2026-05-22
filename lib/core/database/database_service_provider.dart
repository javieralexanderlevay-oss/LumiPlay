import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../firebase/firebase_auth_service.dart';
import '../firebase/firestore_service.dart';
import 'database_service.dart';
import 'hybrid_database_service.dart';

final firestoreServiceProvider = Provider<FirestoreService>((ref) {
  return FirestoreService();
});

final databaseServiceProvider = Provider<DatabaseService>((ref) {
  final firestore = ref.watch(firestoreServiceProvider);
  return HybridDatabaseService(firestore: firestore);
});

final firebaseAuthServiceProvider = Provider<FirebaseAuthService>((ref) {
  return FirebaseAuthService(ref.watch(firestoreServiceProvider));
});

final hybridDatabaseProvider = Provider<HybridDatabaseService>((ref) {
  return ref.watch(databaseServiceProvider) as HybridDatabaseService;
});
