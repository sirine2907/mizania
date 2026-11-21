import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/widgets/category_chip.dart';
import '../../../../../core/widgets/mizania_button.dart';
import '../../../../../injection_container.dart';
import '../../../domain/entities/category.dart';
import '../../../domain/entities/transaction.dart';
import '../../utils/category_tone_colors.dart';
import '../cubit/quick_add_cubit.dart';
import '../widgets/amount_display.dart';
import '../widgets/keypad.dart';
import '../widgets/kind_toggle.dart';

/// Light end of the Quick add background gradient. It's only in this
/// frame, not one of the Figma variables.
const _gradientEnd = Color(0xFF8F5BFF);

/// What Quick add closed with: the saved transaction, or the one that was
/// deleted while editing.
class QuickAddResult {
  final Transaction transaction;
  final bool deleted;

  const QuickAddResult.saved(this.transaction) : deleted = false;

  const QuickAddResult.deleted(this.transaction) : deleted = true;
}

class QuickAddPage extends StatelessWidget {
  final String? initialCategoryId;
  final Transaction? editing;

  const QuickAddPage({super.key, this.initialCategoryId, this.editing});

  /// Opens Quick add, empty or filled with [editing]. Pops with a
  /// [QuickAddResult], or null if closed.
  static Route<QuickAddResult> route({
    String? categoryId,
    Transaction? editing,
  }) {
    return MaterialPageRoute<QuickAddResult>(
      fullscreenDialog: true,
      builder: (_) =>
          QuickAddPage(initialCategoryId: categoryId, editing: editing),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          sl<QuickAddCubit>(param1: initialCategoryId, param2: editing)..load(),
      child: const QuickAddView(),
    );
  }
}

class QuickAddView extends StatelessWidget {
  const QuickAddView({super.key});

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: BlocConsumer<QuickAddCubit, QuickAddState>(
        listenWhen: (before, now) => before.status != now.status,
        listener: (context, state) {
          final saved = state.saved;
          if (state.status == QuickAddStatus.saved && saved != null) {
            Navigator.of(context).pop(QuickAddResult.saved(saved));
          }
          final editing = context.read<QuickAddCubit>().editing;
          if (state.status == QuickAddStatus.deleted && editing != null) {
            Navigator.of(context).pop(QuickAddResult.deleted(editing));
          }
          if (state.status == QuickAddStatus.failure) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("Couldn't save it. Try again.")),
            );
          }
        },
        builder: (context, state) {
          return Scaffold(
            body: DecoratedBox(
              decoration: const BoxDecoration(
                // 109deg CSS gradient of the Figma frame
                gradient: LinearGradient(
                  begin: Alignment(-1.56, -0.25),
                  end: Alignment(1.56, 0.25),
                  colors: [AppColors.violet, _gradientEnd],
                  stops: [0, 0.714],
                ),
              ),
              child: SafeArea(
                bottom: false,
                child: Column(
                  children: [
                    _Header(state: state),
                    Expanded(child: _Sheet(state: state)),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Violet top part: close, title, expense/income switch and the amount.
class _Header extends StatelessWidget {
  final QuickAddState state;

  const _Header({required this.state});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<QuickAddCubit>();
    final isExpense = state.kind == CategoryKind.expense;
    const white = AppColors.surface;

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 18),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Semantics(
                button: true,
                label: 'Close',
                excludeSemantics: true,
                child: InkResponse(
                  onTap: () => Navigator.of(context).pop(),
                  radius: 24,
                  child: Text(
                    '✕',
                    style: AppTextStyles.h2.copyWith(color: white),
                  ),
                ),
              ),
              Text(
                _title(cubit.isEditing, isExpense),
                style: AppTextStyles.labelSemiBold.copyWith(
                  fontSize: 16,
                  color: white,
                ),
              ),
              if (cubit.isEditing)
                Semantics(
                  button: true,
                  child: InkResponse(
                    onTap: () => _confirmDelete(context),
                    radius: 28,
                    child: Text(
                      'Delete',
                      style: AppTextStyles.labelSemiBold.copyWith(color: white),
                    ),
                  ),
                )
              else
                const SizedBox(width: 18),
            ],
          ),
          const SizedBox(height: 18),
          KindToggle(value: state.kind, onChanged: cubit.kindChanged),
          const SizedBox(height: 18),
          AmountDisplay(amount: state.amount),
          const SizedBox(height: 2),
          _NoteAndDate(state: state),
        ],
      ),
    );
  }
}

String _title(bool editing, bool isExpense) {
  if (editing) return isExpense ? 'Edit expense' : 'Edit income';
  return isExpense ? 'New expense' : 'New income';
}

Future<void> _confirmDelete(BuildContext context) async {
  final cubit = context.read<QuickAddCubit>();
  final yes = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Delete this one?'),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: const Text('Keep it'),
        ),
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: const Text('Delete'),
        ),
      ],
    ),
  );
  if (yes == true) await cubit.delete();
}

/// "Marché Central · Today". Both parts can be tapped to change them.
class _NoteAndDate extends StatelessWidget {
  final QuickAddState state;

  const _NoteAndDate({required this.state});

  @override
  Widget build(BuildContext context) {
    final style = AppTextStyles.captionMedium.copyWith(
      color: AppColors.surface,
    );
    final hasNote = state.note.trim().isNotEmpty;
    // The cubit clock, so a test with a fixed date still says "Today"
    final dateLabel = _dateLabel(
      state.date,
      context.read<QuickAddCubit>().clock(),
    );

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: Semantics(
            button: true,
            label: hasNote ? 'Note: ${state.note}' : 'Add a note',
            excludeSemantics: true,
            child: GestureDetector(
              onTap: () => _editNote(context),
              child: Text(
                hasNote ? state.note.trim() : 'Add a note',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: hasNote
                    ? style
                    : style.copyWith(
                        color: AppColors.surface.withValues(alpha: 0.7),
                      ),
              ),
            ),
          ),
        ),
        Text(' · ', style: style),
        Semantics(
          button: true,
          label: 'Date: $dateLabel',
          excludeSemantics: true,
          child: GestureDetector(
            onTap: () => _pickDate(context),
            child: Text(dateLabel, style: style),
          ),
        ),
      ],
    );
  }

  String _dateLabel(DateTime date, DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(date.year, date.month, date.day);
    final daysAgo = (today.difference(day).inHours / 24).round();
    if (daysAgo == 0) return 'Today';
    if (daysAgo == 1) return 'Yesterday';
    return DateFormat('d MMM').format(date);
  }

  Future<void> _editNote(BuildContext context) async {
    final cubit = context.read<QuickAddCubit>();
    final note = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      builder: (_) => _NoteSheet(initial: state.note),
    );
    if (note != null) cubit.noteChanged(note);
  }

  Future<void> _pickDate(BuildContext context) async {
    final cubit = context.read<QuickAddCubit>();
    final now = cubit.clock();
    final picked = await showDatePicker(
      context: context,
      initialDate: state.date,
      firstDate: DateTime(now.year - 1, now.month, now.day),
      lastDate: now,
    );
    if (picked != null) cubit.dateChanged(picked);
  }
}

class _NoteSheet extends StatefulWidget {
  final String initial;

  const _NoteSheet({required this.initial});

  @override
  State<_NoteSheet> createState() => _NoteSheetState();
}

class _NoteSheetState extends State<_NoteSheet> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initial,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        24,
        22,
        24,
        24 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Note',
            style: AppTextStyles.labelSemiBold.copyWith(color: AppColors.muted),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _controller,
            autofocus: true,
            maxLength: 40,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.done,
            style: AppTextStyles.bodyMedium.copyWith(color: AppColors.ink),
            decoration: InputDecoration(
              hintText: 'Marché Central, Café Mestiri...',
              filled: true,
              fillColor: AppColors.background,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
            ),
            onSubmitted: (value) => Navigator.of(context).pop(value),
          ),
          const SizedBox(height: 8),
          MizaniaButton(
            label: 'Done',
            onPressed: () => Navigator.of(context).pop(_controller.text),
          ),
        ],
      ),
    );
  }
}

/// White part: categories, keypad and the save button.
class _Sheet extends StatelessWidget {
  final QuickAddState state;

  const _Sheet({required this.state});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<QuickAddCubit>();
    final isExpense = state.kind == CategoryKind.expense;
    final bottom = MediaQuery.paddingOf(context).bottom;

    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(24, 22, 24, 28 + bottom),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Category',
              style: AppTextStyles.labelSemiBold.copyWith(
                color: AppColors.muted,
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final category in state.categories)
                  CategoryChip(
                    emoji: category.emoji,
                    label: category.name,
                    selected: category == state.category,
                    color: category == state.category
                        ? category.tone.brand
                        : category.tone.tint,
                    onTap: () => cubit.categorySelected(category),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Keypad(
              onDigit: cubit.digitPressed,
              onComma: cubit.commaPressed,
              onBackspace: cubit.backspacePressed,
              onClear: cubit.amountCleared,
            ),
            const SizedBox(height: 16),
            MizaniaButton(
              label: cubit.isEditing
                  ? 'Save changes'
                  : (isExpense ? 'Save expense' : 'Save income'),
              variant: isExpense ? ButtonVariant.coral : ButtonVariant.primary,
              isLoading: state.status == QuickAddStatus.saving,
              onPressed: state.canSave ? cubit.save : null,
            ),
          ],
        ),
      ),
    );
  }
}
