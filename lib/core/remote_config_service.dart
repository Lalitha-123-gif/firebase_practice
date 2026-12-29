import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class RemoteConfigService {
  final _rc = FirebaseRemoteConfig.instance;

  Future<void> init() async {
    await _rc.setConfigSettings(RemoteConfigSettings(
      fetchTimeout: const Duration(seconds: 10),
      // zero in debug so changes show immediately; 1 hour in release
      minimumFetchInterval:
          kDebugMode ? Duration.zero : const Duration(hours: 1),
    ));

    // Used when the console has no value or the fetch fails
    await _rc.setDefaults({
      'page_size': 10,
      'welcome_banner': '',
    });

    try {
      await _rc.fetchAndActivate();
    } catch (e) {
      debugPrint('Remote Config fetch failed: $e');
    }
  }

  int get pageSize => _rc.getInt('page_size');
  String get banner => _rc.getString('welcome_banner');
}

final remoteConfigProvider =
    Provider<RemoteConfigService>((ref) => RemoteConfigService());