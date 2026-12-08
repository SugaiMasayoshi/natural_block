import '../markup.dart';
import '../span_decoration.dart';
import '../tone.dart';

/// What is in effect while a line is read: the decoration its runs take, and
/// whether a custom is open, which the tree tells by the kind of run.
final class RunStyle {
  final SpanDecoration decoration;
  final bool isCustom;

  const RunStyle({
    this.decoration = const SpanDecoration(),
    this.isCustom = false,
  });

  RunStyle apply(DecorationAction action) => RunStyle(
    decoration: decoration._apply(action),
    isCustom: switch (action) {
      DecorationAction.custom => !isCustom,
      DecorationAction.reset => false,
      _ => isCustom,
    },
  );
}

extension on SpanDecoration {
  SpanDecoration _apply(DecorationAction action) => switch (action) {
    DecorationAction.larger => _copy(sizeOffset: sizeOffset + 1),
    DecorationAction.smaller => _copy(sizeOffset: sizeOffset - 1),
    DecorationAction.negative => _copy(tone: _toggle(Tone.negative)),
    DecorationAction.positive => _copy(tone: _toggle(Tone.positive)),
    DecorationAction.emphasis => _copy(isEmphasized: !isEmphasized),
    DecorationAction.custom => this,
    DecorationAction.reset => _copy(tone: Tone.none, isEmphasized: false),
  };

  Tone _toggle(Tone next) => tone == next ? Tone.none : next;

  SpanDecoration _copy({int? sizeOffset, Tone? tone, bool? isEmphasized}) =>
      SpanDecoration(
        sizeOffset: sizeOffset ?? this.sizeOffset,
        tone: tone ?? this.tone,
        isEmphasized: isEmphasized ?? this.isEmphasized,
      );
}
