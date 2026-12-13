/// 端末からタイムゾーン文字列を読む。
abstract class TimezoneSource {
  String read();
}

/// 空白を含まない名前を優先し、なければ UTC オフセットにする。
String deviceTimezoneLabel({
  required String reportedName,
  required Duration offset,
}) {
  final String trimmed = reportedName.trim();
  if (trimmed.isNotEmpty && !RegExp(r'\s').hasMatch(trimmed)) {
    return trimmed;
  }
  return formatUtcOffset(offset);
}

/// `UTC+09:00` の形。空白を含まない。
String formatUtcOffset(Duration offset) {
  final int totalMinutes = offset.inMinutes;
  final String sign = totalMinutes < 0 ? '-' : '+';
  final int absolute = totalMinutes.abs();
  final String hours = (absolute ~/ 60).toString().padLeft(2, '0');
  final String minutes = (absolute % 60).toString().padLeft(2, '0');
  return 'UTC$sign$hours:$minutes';
}

final class DeviceTimezoneSource implements TimezoneSource {
  const DeviceTimezoneSource();

  @override
  String read() {
    final DateTime now = DateTime.now();
    return deviceTimezoneLabel(
      reportedName: now.timeZoneName,
      offset: now.timeZoneOffset,
    );
  }
}
