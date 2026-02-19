import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:meta/meta.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:statsig/statsig.dart' as _base;

export 'package:statsig/statsig.dart' hide Statsig;

/// Drop-in replacement for [_base.Statsig] that automatically collects
/// device metadata via `device_info_plus` and `package_info_plus`
/// before initialization.
///
/// All other methods delegate directly to the base SDK.
class Statsig {
  static Future<void> initialize(
    String sdkKey, [
    _base.StatsigUser? user,
    _base.StatsigOptions? options,
  ]) async {
    await _collectDeviceMetadata();
    await _base.Statsig.initialize(sdkKey, user, options);
  }

  static Future shutdown() => _base.Statsig.shutdown();

  static Future flush() => _base.Statsig.flush();

  static Future updateUser(_base.StatsigUser user) =>
      _base.Statsig.updateUser(user);

  static bool checkGate(String gateName, [bool defaultValue = false]) =>
      _base.Statsig.checkGate(gateName, defaultValue);

  static _base.FeatureGate getFeatureGate(
    String gateName, [
    bool defaultValue = false,
    bool disableExposureLogging = false,
  ]) =>
      _base.Statsig.getFeatureGate(
        gateName,
        defaultValue,
        disableExposureLogging,
      );

  static _base.DynamicConfig getConfig(
    String configName, {
    bool? disableExposureLogging,
  }) =>
      _base.Statsig.getConfig(
        configName,
        disableExposureLogging: disableExposureLogging,
      );

  static _base.DynamicConfig getExperiment(
    String experimentName, {
    bool? disableExposureLogging,
  }) =>
      _base.Statsig.getExperiment(
        experimentName,
        disableExposureLogging: disableExposureLogging,
      );

  static _base.Layer getLayer(
    String layerName, {
    bool? disableExposureLogging,
  }) =>
      _base.Statsig.getLayer(
        layerName,
        disableExposureLogging: disableExposureLogging,
      );

  static _base.ParameterStore getParameterStore(
    String parameterStoreName, {
    bool? disableExposureLogging,
  }) =>
      _base.Statsig.getParameterStore(
        parameterStoreName,
        disableExposureLogging: disableExposureLogging,
      );

  static void logEvent(
    String eventName, {
    String? stringValue,
    double? doubleValue,
    Map<String, String>? metadata,
  }) =>
      _base.Statsig.logEvent(
        eventName,
        stringValue: stringValue,
        doubleValue: doubleValue,
        metadata: metadata,
      );

  @visibleForTesting
  static void reset() => _base.Statsig.reset();

  static Future<void> _collectDeviceMetadata() async {
    final overrides = <String, String>{};

    final packageInfo = await PackageInfo.fromPlatform();
    overrides['appVersion'] = packageInfo.version;
    overrides['appIdentifier'] = packageInfo.packageName;

    final deviceInfo = DeviceInfoPlugin();
    if (Platform.isAndroid) {
      final android = await deviceInfo.androidInfo;
      overrides['systemVersion'] = android.version.release;
      overrides['deviceModel'] = android.model;
      overrides['deviceManufacturer'] = android.manufacturer;
    } else if (Platform.isIOS) {
      final ios = await deviceInfo.iosInfo;
      overrides['systemVersion'] = ios.systemVersion;
      overrides['deviceModel'] = ios.utsname.machine;
    } else if (Platform.isMacOS) {
      final macos = await deviceInfo.macOsInfo;
      overrides['systemVersion'] =
          '${macos.majorVersion}.${macos.minorVersion}.${macos.patchVersion}';
      overrides['deviceModel'] = macos.model;
    } else if (Platform.isLinux) {
      final linux = await deviceInfo.linuxInfo;
      if (linux.versionId != null) {
        overrides['systemVersion'] = linux.versionId!;
      }
    } else if (Platform.isWindows) {
      final windows = await deviceInfo.windowsInfo;
      overrides['systemVersion'] =
          '${windows.majorVersion}.${windows.minorVersion}.${windows.buildNumber}';
    }

    _base.StatsigMetadata.setOverrides(overrides);
  }
}
