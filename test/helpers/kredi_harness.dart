import 'package:mizania/core/database/app_database.dart';
import 'package:mizania/features/kredi/data/datasources/kredi_local_data_source.dart';
import 'package:mizania/features/kredi/data/repositories/kredi_repository_impl.dart';
import 'package:mizania/features/kredi/domain/usecases/kredi_usecases.dart';
import 'package:mizania/features/kredi/presentation/cubit/kredi_cubit.dart';

/// A real KrediCubit on top of [db], with a fixed "now".
KrediCubit buildKrediCubit(AppDatabase db, DateTime now) {
  final kredi = KrediRepositoryImpl(KrediLocalDataSourceImpl(db));
  return KrediCubit(
    watchKredi: WatchKredi(kredi),
    saveDebt: SaveDebt(kredi),
    markDebtPaid: MarkDebtPaid(kredi, clock: () => now),
    deleteDebt: DeleteDebt(kredi),
    clock: () => now,
  );
}
