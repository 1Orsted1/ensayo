import 'package:ensayo/application/logs/session_log_detail_bloc.dart';
import 'package:ensayo/domain/logs/session_log_detail_action_status.dart';
import 'package:ensayo/domain/session/piece_log.dart';
import 'package:ensayo/domain/session/piece_mood.dart';
import 'package:ensayo/i18n/strings.g.dart';
import 'package:ensayo/presentation/plan/widgets/section_label.dart';
import 'package:ensayo/presentation/session/widgets/mood_picker_field.dart';
import 'package:ensayo/presentation/theme/extensions/app_theme_extensions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:reactive_forms/reactive_forms.dart';

/// Edits only the saved mood of a finished log. Nothing is written until
/// Save; Remove mood just clears the selection.
class PieceMoodForm extends StatefulWidget {
  const PieceMoodForm({required this.log, super.key});

  final PieceLog log;

  static Future<void> show(BuildContext context, PieceLog log) {
    final bloc = context.read<SessionLogDetailBloc>();
    return showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      builder: (_) => BlocProvider.value(
        value: bloc,
        child: PieceMoodForm(log: log),
      ),
    );
  }

  @override
  State<PieceMoodForm> createState() => _PieceMoodFormState();
}

class _PieceMoodFormState extends State<PieceMoodForm> {
  static const _moodKey = 'mood';

  late final FormGroup _form = FormGroup({
    _moodKey: FormControl<PieceMood?>(value: widget.log.mood),
  });

  /// Lets the listener ignore saves this sheet didn't start.
  var _saving = false;
  var _saveFailed = false;

  FormControl<PieceMood?> get _mood =>
      _form.control(_moodKey) as FormControl<PieceMood?>;

  @override
  void dispose() {
    _form.dispose();
    super.dispose();
  }

  void _save() {
    final id = widget.log.id;
    if (_saving || id == null) return;
    setState(() {
      _saving = true;
      _saveFailed = false;
    });
    context.read<SessionLogDetailBloc>().add(
      SessionLogDetailEvent.moodSaved(logId: id, mood: _mood.value),
    );
  }

  void _onActionStatus(BuildContext context, SessionLogDetailState state) {
    if (!_saving) return;
    switch (state.actionStatus) {
      case SessionLogDetailActionStatus.inProgress:
        return;
      case SessionLogDetailActionStatus.idle:
        Navigator.of(context).pop();
      case SessionLogDetailActionStatus.failure:
        setState(() {
          _saving = false;
          _saveFailed = true;
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return BlocListener<SessionLogDetailBloc, SessionLogDetailState>(
      listenWhen: (previous, current) =>
          previous.actionStatus != current.actionStatus,
      listener: _onActionStatus,
      child: ReactiveForm(
        formGroup: _form,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            24,
            24,
            24,
            24 + MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(t.logs.editMood, style: context.textStyle.titleLarge),
              Text(
                widget.log.pieceTitle,
                style: context.textStyle.bodyMedium?.copyWith(
                  color: context.colorScheme.onSurfaceVariant,
                ),
              ),
              const Gap(24),
              SectionLabel(t.session.moodLabel),
              AbsorbPointer(
                absorbing: _saving,
                child: const MoodPickerField(formControlName: _moodKey),
              ),
              const Gap(8),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: ReactiveValueListenableBuilder<PieceMood?>(
                  formControlName: _moodKey,
                  builder: (context, control, _) => TextButton.icon(
                    key: const ValueKey('piece-mood-remove'),
                    onPressed: _saving || control.value == null
                        ? null
                        : () => setState(() {
                            control.value = null;
                            _saveFailed = false;
                          }),
                    icon: const Icon(Icons.close, size: 18),
                    label: Text(t.logs.removeMood),
                  ),
                ),
              ),
              if (_saveFailed) ...[
                const Gap(8),
                Text(
                  t.logs.moodSaveFailure,
                  key: const ValueKey('piece-mood-save-failure'),
                  style: context.textStyle.bodyMedium?.copyWith(
                    color: context.colorScheme.error,
                  ),
                ),
              ],
              const Gap(24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      key: const ValueKey('piece-mood-cancel'),
                      onPressed: _saving
                          ? null
                          : () => Navigator.of(context).pop(),
                      child: Text(t.logs.cancelMoodEdit),
                    ),
                  ),
                  const Gap(12),
                  Expanded(
                    child: FilledButton(
                      key: const ValueKey('piece-mood-save'),
                      onPressed: _saving ? null : _save,
                      child: Text(t.logs.saveMood),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
