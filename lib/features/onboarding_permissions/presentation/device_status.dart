import 'package:ascend/core/providers.dart';
import 'package:ascend/platform/device_platform.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final deviceStatusProvider = FutureProvider.autoDispose<DeviceStatus>(
  (ref) => ref.watch(servicesProvider).device.status(),
);
