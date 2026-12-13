import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 휴대폰 잠금화면 배경 바꾸기 (PRD 3.19). 테스트에서는 가짜로 바꾼다.
abstract interface class WallpaperBridge {
  /// 잠금화면 배경을 바꿀 수 있는 플랫폼인지 (Android만. iOS는 앱이 배경을 바꿀 수 없다).
  bool get supported;

  /// 지난번에 적용한 그림 값. 앱을 다시 켜도 같은 그림을 또 적용하지 않게 휴대폰에 남겨 둔다.
  Future<String?> lastKey();

  /// [png]를 잠금화면 배경으로 바꾸고 [key]를 남긴다. 휴대폰이 막아 두었으면 false.
  Future<bool> setLockWallpaper(Uint8List png, String key);

  /// 남겨 둔 값을 지운다 (끌 때. 다시 켜면 처음부터 적용).
  Future<void> clearKey();
}

/// Android 연결 (android/.../MainActivity.kt의 todopet/lock_wallpaper 채널).
class PlatformWallpaperBridge implements WallpaperBridge {
  static const _channel = MethodChannel('todopet/lock_wallpaper');

  @override
  bool get supported => Platform.isAndroid;

  @override
  Future<String?> lastKey() => _channel.invokeMethod<String>('lastKey');

  @override
  Future<bool> setLockWallpaper(Uint8List png, String key) async =>
      await _channel.invokeMethod<bool>('setLock', {'png': png, 'key': key}) ??
      false;

  @override
  Future<void> clearKey() => _channel.invokeMethod<void>('clearKey');
}

final wallpaperBridgeProvider = Provider<WallpaperBridge>(
  (ref) => PlatformWallpaperBridge(),
);
