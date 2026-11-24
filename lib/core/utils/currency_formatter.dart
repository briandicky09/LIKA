import 'package:intl/intl.dart';

/// Formats integer Rupiah values cleanly for Indonesian locale.
abstract final class CurrencyFormatter {
  static final NumberFormat _decimalFormat = NumberFormat.decimalPattern('id_ID');

  static String formatRp(int amount) {
    return 'Rp ${_decimalFormat.format(amount)}';
  }

  static String formatRpCompact(int amount) {
    return 'Rp${_decimalFormat.format(amount)}';
  }

  static String formatIdr(int amount) {
    return 'IDR ${_decimalFormat.format(amount)}';
  }
}
