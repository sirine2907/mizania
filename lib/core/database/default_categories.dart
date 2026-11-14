import 'package:drift/drift.dart';

import 'app_database.dart';

/// Categories created on first launch. The expense ones are the chips from
/// the Quick add screen in Figma.
List<CategoriesCompanion> defaultCategories() {
  CategoriesCompanion category(
    String id,
    String name,
    String emoji,
    String tone,
    String kind,
    int position,
  ) {
    return CategoriesCompanion.insert(
      id: id,
      name: name,
      emoji: emoji,
      tone: tone,
      kind: kind,
      position: position,
    );
  }

  return [
    category('cafe', 'Café', '☕', 'coral', 'expense', 0),
    category('transport', 'Transport', '🚕', 'sky', 'expense', 1),
    category('marche', 'Marché', '🥕', 'mint', 'expense', 2),
    category('steg', 'STEG', '💡', 'yellow', 'expense', 3),
    category('recharge', 'Recharge', '📱', 'violet', 'expense', 4),
    category('pharmacie', 'Pharmacie', '💊', 'coral', 'expense', 5),
    // The salary itself is set in onboarding, these are extras on top of it
    category('bonus', 'Bonus', '🎉', 'yellow', 'income', 0),
    category('side_gig', 'Side gig', '💻', 'sky', 'income', 1),
    category('gift', 'Gift', '🎁', 'coral', 'income', 2),
    category('refund', 'Refund', '🔁', 'mint', 'income', 3),
  ];
}

Future<void> insertDefaultCategories(AppDatabase db) async {
  await db.batch((batch) {
    batch.insertAll(
      db.categories,
      defaultCategories(),
      mode: InsertMode.insertOrIgnore,
    );
  });
}
