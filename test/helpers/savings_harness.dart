import 'package:mizania/core/database/app_database.dart';
import 'package:mizania/features/savings/data/datasources/savings_local_data_source.dart';
import 'package:mizania/features/savings/data/repositories/savings_repository_impl.dart';
import 'package:mizania/features/savings/domain/entities/savings_pot.dart';
import 'package:mizania/features/savings/domain/usecases/savings_usecases.dart';
import 'package:mizania/features/savings/presentation/cubit/pots_cubit.dart';

/// A real PotsCubit on top of [db], with a fixed "now".
PotsCubit buildPotsCubit(AppDatabase db, PotKind kind, DateTime now) {
  final savings = SavingsRepositoryImpl(SavingsLocalDataSourceImpl(db));
  return PotsCubit(
    kind: kind,
    watchPots: WatchPots(savings),
    savePot: SavePot(savings, clock: () => now),
    moveMoney: MoveMoney(savings, clock: () => now),
    deletePot: DeletePot(savings),
    clock: () => now,
  );
}
