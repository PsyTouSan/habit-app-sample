import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// エミュレータのローカル時刻を変える。OS のアラームは Dart の clock を見ない。
///
/// アプリから `su` を起動すると、バイナリが無い端末では戻らず
/// 画面が "Test starting..." のままになる。計測プロセスのシェルで変える。
Future<void> setEmulatorLocalTime(DateTime local) async {
  await _shell('settings put global auto_time 0');
  await _shell('settings put global auto_time_zone 0');
  await _shell('cmd alarm set-time ${local.millisecondsSinceEpoch}');
  final String shown = await _shell('date +%Y%m%d%H%M');
  final String expected =
      '${local.year}${_two(local.month)}${_two(local.day)}'
      '${_two(local.hour)}${_two(local.minute)}';
  if (!shown.contains(expected)) {
    fail('エミュレータの時刻が $expected になっていません。\n$shown');
  }
}

/// 通知の許可を渡す。マニフェストに権限が無いあいだは、失敗しても先へ進む。
Future<void> tryGrantNotificationPermission() async {
  try {
    await _shell(
      'pm grant com.example.ayumion android.permission.POST_NOTIFICATIONS',
    );
  } on Object {
    // 権限の宣言は通知機能側で足す。
  }
}

const int _shellPort = 8099;

Future<String> _shell(String command) async {
  Socket? socket;
  try {
    socket = await Socket.connect(
      InternetAddress.loopbackIPv4,
      _shellPort,
      timeout: const Duration(seconds: 5),
    );
    socket.writeln(command);
    await socket.flush();
    final String response = await utf8.decoder
        .bind(socket)
        .join()
        .timeout(const Duration(seconds: 15));
    final int split = response.indexOf('\n');
    final String status = split < 0
        ? response.trim()
        : response.substring(0, split).trim();
    final String detail = split < 0 ? '' : response.substring(split + 1).trim();
    if (status != '0') {
      fail('エミュレータで $command を実行できません。\n$detail');
    }
    return detail;
  } on TestFailure {
    rethrow;
  } on Object catch (error) {
    fail(
      'エミュレータで $command を実行できません。'
      'patrol test の計測プロセスが $_shellPort 番で待っている必要があります。\n$error',
    );
  } finally {
    await socket?.close();
  }
}

String _two(int value) => value.toString().padLeft(2, '0');
