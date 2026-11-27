import 'dart:io' show Platform;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';

/// App-level view of "can we read the device's music?". Every state maps to a
/// specific UI (explanation, retry, open settings); the app keeps working with
/// whatever content is already imported in every state.
enum MediaAccess {
  granted,
  denied, // can ask again
  permanentlyDenied, // only the system settings can fix this
  restricted, // iOS parental controls / MDM
  unknown,
}

abstract class MediaPermissionService {
  Future<MediaAccess> status();
  Future<MediaAccess> request();
  Future<bool> openSystemSettings();
}

/// Phase 1 implementation on top of permission_handler.
///
/// Android: READ_MEDIA_AUDIO on 13+, READ_EXTERNAL_STORAGE (maxSdk 32) below.
/// permission_handler exposes both as [Permission.audio] and
/// [Permission.storage]; we treat the library as accessible when either is
/// granted, because exactly one is meaningful on a given OS version.
/// This pairing MUST be verified on real API 26-32 and 33+ devices in Phase 2
/// (see docs/PHASE1_REPORT.md). The doc allows swapping to a thin custom
/// channel if permission_handler misbehaves with SAF/MediaStore specifics.
///
/// iOS: [Permission.mediaLibrary] (NSAppleMusicUsageDescription).
class PermissionHandlerMediaService implements MediaPermissionService {
  List<Permission> get _permissions => Platform.isIOS
      ? [Permission.mediaLibrary]
      : [Permission.audio, Permission.storage];

  @override
  Future<MediaAccess> status() async {
    final statuses = [for (final p in _permissions) await p.status];
    return _combine(statuses);
  }

  @override
  Future<MediaAccess> request() async {
    final results = await _permissions.request();
    return _combine(results.values.toList());
  }

  @override
  Future<bool> openSystemSettings() => openAppSettings();

  static MediaAccess _combine(List<PermissionStatus> statuses) {
    if (statuses.any((s) => s.isGranted || s.isLimited)) {
      return MediaAccess.granted;
    }
    if (statuses.any((s) => s.isRestricted)) return MediaAccess.restricted;
    // On Android only one of the two permissions applies; the other reports
    // permanentlyDenied unconditionally, so require *all* to be permanent.
    if (statuses.isNotEmpty && statuses.every((s) => s.isPermanentlyDenied)) {
      return MediaAccess.permanentlyDenied;
    }
    if (statuses.any((s) => s.isDenied)) return MediaAccess.denied;
    return MediaAccess.unknown;
  }
}

final mediaPermissionServiceProvider = Provider<MediaPermissionService>(
  (ref) => PermissionHandlerMediaService(),
);

class MediaAccessNotifier extends AsyncNotifier<MediaAccess> {
  @override
  Future<MediaAccess> build() => ref.read(mediaPermissionServiceProvider).status();

  Future<void> request() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(mediaPermissionServiceProvider).request(),
    );
  }

  Future<void> refresh() async {
    state = await AsyncValue.guard(
      () => ref.read(mediaPermissionServiceProvider).status(),
    );
  }
}

final mediaAccessProvider =
    AsyncNotifierProvider<MediaAccessNotifier, MediaAccess>(
  MediaAccessNotifier.new,
);
