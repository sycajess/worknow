import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/providers/auth_providers.dart';
import '../../data/repositories/firebase_geo_discovery_repository.dart';
import '../../domain/repositories/geo_discovery_repository.dart';

final geoDiscoveryRepositoryProvider = Provider<GeoDiscoveryRepository>(
  (ref) => FirebaseGeoDiscoveryRepository(ref.watch(firebaseFirestoreProvider)),
);

