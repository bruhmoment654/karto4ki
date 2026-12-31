import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Прозрачный PNG 1×1.
const _transparentPixel =
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA'
    '60e6kgAAAABJRU5ErkJggg==';

/// Подменяет анимированные GIF прозрачной заглушкой.
///
/// Анимированная картинка (`SkeletonGif` в шапке с «назад») планирует кадры
/// бесконечно, и `zolotoTest` не дожидается `pumpAndSettle`. `TickerMode`
/// её не останавливает. На снимке место GIF остаётся пустым.
Widget withStaticGifs(Widget child) =>
    DefaultAssetBundle(bundle: _StaticGifBundle(), child: child);

class _StaticGifBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async {
    if (!key.endsWith('.gif')) return rootBundle.load(key);

    return ByteData.sublistView(base64Decode(_transparentPixel));
  }
}
