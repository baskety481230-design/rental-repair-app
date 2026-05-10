import 'package:intl/intl.dart';

class Formatters {
  Formatters._();

  static final _yen = NumberFormat.currency(locale: 'ja_JP', symbol: '¥', decimalDigits: 0);
  static final _date = DateFormat('yyyy/MM/dd', 'ja_JP');
  static final _dateTime = DateFormat('yyyy/MM/dd HH:mm', 'ja_JP');
  static final _time = DateFormat('HH:mm', 'ja_JP');
  static final _md = DateFormat('M月d日', 'ja_JP');

  static String yen(num value) => _yen.format(value);
  static String date(DateTime d) => _date.format(d);
  static String dateTime(DateTime d) => _dateTime.format(d);
  static String time(DateTime d) => _time.format(d);
  static String monthDay(DateTime d) => _md.format(d);

  static String relative(DateTime d) {
    final diff = DateTime.now().difference(d);
    if (diff.inSeconds < 60) return 'たった今';
    if (diff.inMinutes < 60) return '${diff.inMinutes}分前';
    if (diff.inHours < 24) return '${diff.inHours}時間前';
    if (diff.inDays < 7) return '${diff.inDays}日前';
    if (diff.inDays < 30) return '${(diff.inDays / 7).floor()}週間前';
    return _date.format(d);
  }

  static String fileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}
