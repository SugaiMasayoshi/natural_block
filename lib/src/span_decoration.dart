import 'tone.dart';

/// What the source said about a run of text.
class SpanDecoration {
  /// Size steps: one per `:+`, minus one per `:-`.
  final int sizeOffset;

  final Tone tone;
  final bool isEmphasized;

  const SpanDecoration({
    this.sizeOffset = 0,
    this.tone = Tone.none,
    this.isEmphasized = false,
  });

  @override
  String toString() =>
      'SpanDecoration(sizeOffset: $sizeOffset, tone: $tone, '
      'isEmphasized: $isEmphasized)';

  @override
  bool operator ==(Object other) =>
      other is SpanDecoration &&
      sizeOffset == other.sizeOffset &&
      tone == other.tone &&
      isEmphasized == other.isEmphasized;

  @override
  int get hashCode => Object.hash(sizeOffset, tone, isEmphasized);
}
