import 'dart:io' show Platform;

import 'package:PiliPlus/build_config.dart';
import 'package:PiliPlus/common/constants.dart';
import 'package:PiliPlus/http/api.dart';
import 'package:PiliPlus/http/browser_ua.dart';
import 'package:PiliPlus/http/init.dart';
import 'package:PiliPlus/utils/accounts/account.dart';
import 'package:PiliPlus/utils/page_utils.dart';
import 'package:PiliPlus/utils/storage.dart';
import 'package:PiliPlus/utils/storage_key.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:material_ui/material_ui.dart';

abstract final class Update {
  static final _versionRegex = RegExp(r'(\d+)\.(\d+)\.(\d+)(?:\+(\d+))?');

  static bool _hasNewVersion(Map data) {
    final tag = '${data['tag_name'] ?? data['name'] ?? ''}';
    final match = _versionRegex.firstMatch(tag);
    if (match != null) {
      final current = _versionRegex.firstMatch(BuildConfig.versionName);
      if (current != null) {
        for (var i = 1; i <= 3; i++) {
          final remotePart = int.parse(match.group(i)!);
          final currentPart = int.parse(current.group(i)!);
          if (remotePart != currentPart) return remotePart > currentPart;
        }
        final remoteCode = int.tryParse(match.group(4) ?? '');
        if (remoteCode != null) return remoteCode > BuildConfig.versionCode;
        return false;
      }
    }
    // 兼容没有版本号格式的旧 tag，仅作为兜底
    final createdAt = DateTime.tryParse('${data['created_at']}');
    return createdAt != null &&
        createdAt.millisecondsSinceEpoch ~/ 1000 > BuildConfig.buildTime;
  }

  // 检查更新
  static Future<void> checkUpdate([bool isAuto = true]) async {
    if (kDebugMode) return;
    SmartDialog.dismiss();
    try {
      final res = await Request().get(
        '${Api.latestApp}/latest',
        options: Options(
          headers: {'user-agent': BrowserUa.mob},
          extra: {'account': const NoAccount()},
        ),
      );
      final data = res.data;
      if (data is! Map || (data['tag_name'] == null && data['name'] == null)) {
        if (!isAuto) {
          SmartDialog.showToast('检查更新失败，GitHub接口未返回数据，请检查网络');
        }
        return;
      }
      final tag = '${data['tag_name'] ?? data['name']}';
      // 已跳过该版本的自动提醒
      if (isAuto && GStorage.setting.get(SettingBoxKey.skipUpdateVersion) == tag) {
        return;
      }
      if (!_hasNewVersion(data)) {
        if (!isAuto) {
          SmartDialog.showToast('已是最新版本');
        }
      } else {
        SmartDialog.show(
          animationType: SmartAnimationType.centerFade_otherSlide,
          builder: (context) {
            final colorScheme = ColorScheme.of(context);
            Widget downloadBtn(String text, {String? ext}) => TextButton(
              onPressed: () => onDownload(data, ext: ext),
              child: Text(text),
            );
            return AlertDialog(
              title: const Text('🎉 发现新版本 '),
              content: SizedBox(
                height: 280,
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${data['tag_name']}',
                        style: const TextStyle(fontSize: 20),
                      ),
                      const SizedBox(height: 8),
                      Text('${data['body']}'),
                      TextButton(
                        onPressed: () => PageUtils.launchURL(
                          '${Constants.sourceCodeUrl}/commits/master',
                        ),
                        child: Text(
                          "点此查看完整更新(即commit)内容",
                          style: TextStyle(color: colorScheme.primary),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                if (isAuto) ...[
                  TextButton(
                    onPressed: () {
                      SmartDialog.dismiss();
                      GStorage.setting.put(SettingBoxKey.autoUpdate, false);
                    },
                    child: Text(
                      '不再提醒',
                      style: TextStyle(color: colorScheme.outline),
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      SmartDialog.dismiss();
                      GStorage.setting.put(
                        SettingBoxKey.skipUpdateVersion,
                        tag,
                      );
                    },
                    child: Text(
                      '跳过此版本',
                      style: TextStyle(color: colorScheme.outline),
                    ),
                  ),
                ],
                TextButton(
                  onPressed: SmartDialog.dismiss,
                  child: Text(
                    '取消',
                    style: TextStyle(color: colorScheme.outline),
                  ),
                ),
                if (Platform.isLinux) ...[
                  downloadBtn('deb', ext: '.deb'),
                  downloadBtn('AppImage', ext: '.AppImage'),
                ] else
                  downloadBtn('Github'),
              ],
            );
          },
        );
      }
    } catch (e) {
      if (kDebugMode) debugPrint('failed to check update: $e');
      if (!isAuto) {
        SmartDialog.showToast('检查更新失败，请检查网络');
      }
    }
  }

  // 下载适用于当前系统的安装包
  static Future<void> onDownload(Map data, {String? ext}) async {
    SmartDialog.dismiss();
    try {
      void download(String platform, {String? exclude, String? ext}) {
        final assets = data['assets'];
        if (assets is List && assets.isNotEmpty) {
          for (final item in assets) {
            if (item is! Map) continue;
            final name = '${item['name']}';
            if (name.contains(platform) &&
                (exclude == null || !name.contains(exclude)) &&
                (ext == null || ext.isEmpty || name.endsWith(ext))) {
              PageUtils.launchURL('${item['browser_download_url']}');
              return;
            }
          }
          throw UnsupportedError('platform not found: $platform');
        }
      }

      if (Platform.isAndroid) {
        final androidInfo = await DeviceInfoPlugin().androidInfo;
        final abi = androidInfo.supportedAbis.first;
        download(abi, exclude: abi == 'pink' ? null : 'pink');
      } else {
        download(Platform.operatingSystem, ext: ext);
      }
    } catch (e) {
      if (kDebugMode) debugPrint('download error: $e');
      PageUtils.launchURL('${Constants.sourceCodeUrl}/releases/latest');
    }
  }
}
