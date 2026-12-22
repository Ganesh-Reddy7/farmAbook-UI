import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/parcel_service.dart';
import '../models/parcel.dart';

final parcelServiceProvider = Provider((ref) => ParcelService());

final parcelsProvider = FutureProvider.autoDispose<List<Parcel>>(
    (ref) => ref.watch(parcelServiceProvider).getParcels());
