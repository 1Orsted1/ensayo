import 'package:ensayo/domain/plan/piece_validation.dart';
import 'package:ensayo/i18n/strings.g.dart';
import 'package:ensayo/presentation/session/session_labels.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:reactive_forms/reactive_forms.dart';

class TempoStepperField extends StatelessWidget {
  const TempoStepperField({required this.formControlName, super.key});

  final String formControlName;

  @override
  Widget build(BuildContext context) {
    return ReactiveValueListenableBuilder<String>(
      formControlName: formControlName,
      builder: (context, control, child) {
        void changeBy(int amount) {
          final current = int.tryParse(control.value ?? '') ?? minTargetBpm;
          control.value = (current + amount)
              .clamp(minTargetBpm, maxTargetBpm)
              .toString();
        }

        final colors = Theme.of(context).colorScheme;
        final text = Theme.of(context).textTheme;
        const none = OutlineInputBorder(borderSide: BorderSide.none);
        // A pill holding −, the typed tempo and +; errors still show below.
        return DecoratedBox(
          decoration: ShapeDecoration(
            color: colors.surfaceContainerLowest,
            shape: const StadiumBorder(),
          ),
          child: Padding(
            padding: const EdgeInsets.all(6),
            child: Row(
              children: [
                IconButton.filledTonal(
                  key: const ValueKey('tempo-decrease'),
                  onPressed: () => changeBy(-1),
                  icon: const Icon(Icons.remove),
                ),
                Expanded(
                  child: ReactiveTextField<String>(
                    key: const ValueKey('piece-tempo-input'),
                    formControlName: formControlName,
                    validationMessages: pieceLogValidationMessages(context.t),
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    textAlign: TextAlign.center,
                    style: text.headlineSmall,
                    decoration: InputDecoration(
                      suffixText: context.t.plan.bpmUnit,
                      border: none,
                      enabledBorder: none,
                      focusedBorder: none,
                      errorBorder: none,
                      focusedErrorBorder: none,
                      contentPadding: const EdgeInsets.symmetric(vertical: 8),
                    ),
                  ),
                ),
                IconButton.filledTonal(
                  key: const ValueKey('tempo-increase'),
                  onPressed: () => changeBy(1),
                  icon: const Icon(Icons.add),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
