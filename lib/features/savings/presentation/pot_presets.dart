import 'package:intl/intl.dart';

import '../../transactions/domain/entities/category.dart';
import '../domain/entities/savings_pot.dart';

/// An emoji to pick for a pot, with the tint that goes with it.
class PotIcon {
  final String emoji;
  final CategoryTone tone;

  const PotIcon(this.emoji, this.tone);
}

const List<PotIcon> goalIcons = [
  PotIcon('🏖️', CategoryTone.yellow),
  PotIcon('📱', CategoryTone.violet),
  PotIcon('💻', CategoryTone.sky),
  PotIcon('🛡️', CategoryTone.mint),
  PotIcon('🚗', CategoryTone.coral),
  PotIcon('🏠', CategoryTone.mint),
  PotIcon('💍', CategoryTone.coral),
  PotIcon('🎓', CategoryTone.sky),
];

const List<PotIcon> seasonalIcons = [
  PotIcon('🌙', CategoryTone.violet),
  PotIcon('🐑', CategoryTone.mint),
  PotIcon('🎒', CategoryTone.sky),
  PotIcon('☀️', CategoryTone.yellow),
  PotIcon('💒', CategoryTone.coral),
  PotIcon('🎁', CategoryTone.coral),
];

/// The months that wreck budgets in Tunisia, offered when the Seasonal
/// screen is empty. Only the name, icon and length, the dates move every
/// year so they're picked by hand.
const List<SavingsPot> seasonalTemplates = [
  SavingsPot(
    kind: PotKind.seasonal,
    name: 'Ramadan',
    emoji: '🌙',
    tone: CategoryTone.violet,
    target: 900000,
    days: 30,
  ),
  SavingsPot(
    kind: PotKind.seasonal,
    name: 'Aïd el-Kebir',
    emoji: '🐑',
    tone: CategoryTone.mint,
    target: 1200000,
  ),
  SavingsPot(
    kind: PotKind.seasonal,
    name: 'Rentrée scolaire',
    emoji: '🎒',
    tone: CategoryTone.sky,
    target: 450000,
  ),
  SavingsPot(
    kind: PotKind.seasonal,
    name: 'Summer & weddings',
    emoji: '☀️',
    tone: CategoryTone.yellow,
    target: 800000,
    days: 62,
  ),
];

/// Texts under the name of a pot.
class PotLabels {
  PotLabels._();

  /// Whole months from [from] to [to], not counting an unfinished one.
  static int monthsBetween(DateTime from, DateTime to) {
    var months = (to.year - from.year) * 12 + to.month - from.month;
    if (to.day < from.day) months--;
    return months;
  }

  /// "Starts in 4 months · 30 days", "Happening now"...
  static String seasonal(SavingsPot pot, DateTime now) {
    final start = pot.date;
    final days = pot.days;
    final length = days == null ? '' : ' · $days days';
    if (start == null) return days == null ? 'No date yet' : '$days days';

    final today = DateTime(now.year, now.month, now.day);
    if (start.isAfter(today)) {
      final months = monthsBetween(today, start);
      if (months >= 1) {
        return 'Starts in ${_plural(months, 'month')}$length';
      }
      final daysLeft = (start.difference(today).inHours / 24).round();
      if (daysLeft == 1) return 'Starts tomorrow$length';
      return 'Starts in $daysLeft days$length';
    }

    if (days != null) {
      final end = DateTime(start.year, start.month, start.day + days);
      if (today.isBefore(end)) return 'Happening now';
    }
    return DateFormat('MMMM yyyy').format(start);
  }

  /// "by Jun 2027", "Reached 🎉" or "No deadline".
  static String goal(SavingsPot pot) {
    if (pot.isReached) return 'Reached 🎉';
    final deadline = pot.date;
    if (deadline == null) return 'No deadline';
    return 'by ${DateFormat('MMM yyyy').format(deadline)}';
  }

  static String _plural(int count, String word) {
    return count == 1 ? '1 $word' : '$count ${word}s';
  }
}
