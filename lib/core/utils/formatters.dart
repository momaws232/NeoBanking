import 'package:intl/intl.dart';

/// Currency, date, and text formatters
class Formatters {
  Formatters._();

  /// Formats amount as EGP currency
  static String currency(double amount, {bool showSymbol = true}) {
    final formatter = NumberFormat.currency(
      locale: 'ar_EG',
      symbol: showSymbol ? 'EGP ' : '',
      decimalDigits: 2,
    );
    return formatter.format(amount);
  }

  /// Formats amount with compact notation (e.g., 10K, 1.5M)
  static String compactCurrency(double amount) {
    if (amount >= 1000000) {
      return '${(amount / 1000000).toStringAsFixed(1)}M EGP';
    } else if (amount >= 1000) {
      return '${(amount / 1000).toStringAsFixed(1)}K EGP';
    }
    return currency(amount);
  }

  /// Masks card number for display (e.g., •••• •••• •••• 1234)
  static String maskedCardNumber(String cardNumber) {
    final last4 = cardNumber.length >= 4 
        ? cardNumber.substring(cardNumber.length - 4) 
        : cardNumber;
    return '•••• •••• •••• $last4';
  }

  /// Formats card number with spaces (e.g., 1234 5678 9012 3456)
  static String formattedCardNumber(String cardNumber) {
    final cleaned = cardNumber.replaceAll(' ', '');
    final buffer = StringBuffer();
    for (int i = 0; i < cleaned.length; i++) {
      if (i > 0 && i % 4 == 0) {
        buffer.write(' ');
      }
      buffer.write(cleaned[i]);
    }
    return buffer.toString();
  }

  /// Formats date relative to now (e.g., "Today", "Yesterday", "Dec 24")
  static String relativeDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final inputDate = DateTime(date.year, date.month, date.day);

    if (inputDate == today) {
      return 'Today';
    } else if (inputDate == yesterday) {
      return 'Yesterday';
    } else if (now.difference(date).inDays < 7) {
      return DateFormat('EEEE').format(date); // e.g., "Monday"
    } else {
      return DateFormat('MMM d').format(date); // e.g., "Dec 24"
    }
  }

  /// Formats time (e.g., "2:30 PM")
  static String time(DateTime date) {
    return DateFormat('h:mm a').format(date);
  }

  /// Formats full date and time
  static String fullDateTime(DateTime date) {
    return DateFormat('MMM d, yyyy • h:mm a').format(date);
  }

  /// Formats percentage
  static String percentage(double value, {int decimals = 0}) {
    return '${(value * 100).toStringAsFixed(decimals)}%';
  }

  /// Masks National ID for privacy (e.g., 299****5678)
  static String maskedNationalId(String nationalId) {
    if (nationalId.length < 14) return nationalId;
    return '${nationalId.substring(0, 3)}****${nationalId.substring(nationalId.length - 4)}';
  }

  /// Formats phone number (e.g., +20 10 1234 5678)
  static String phoneNumber(String phone) {
    final cleaned = phone.replaceAll(RegExp(r'[^\d]'), '');
    if (cleaned.length == 11 && cleaned.startsWith('0')) {
      return '+20 ${cleaned.substring(1, 3)} ${cleaned.substring(3, 7)} ${cleaned.substring(7)}';
    } else if (cleaned.length == 12 && cleaned.startsWith('20')) {
      return '+20 ${cleaned.substring(2, 4)} ${cleaned.substring(4, 8)} ${cleaned.substring(8)}';
    }
    return phone;
  }

  /// Abbreviates name (e.g., "Ahmed Mohamed" -> "AM")
  static String initials(String fullName) {
    final parts = fullName.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    } else if (parts.isNotEmpty && parts[0].isNotEmpty) {
      return parts[0][0].toUpperCase();
    }
    return '?';
  }

  /// Truncates text with ellipsis
  static String truncate(String text, int maxLength) {
    if (text.length <= maxLength) return text;
    return '${text.substring(0, maxLength - 3)}...';
  }
}
