import '../markup.dart';
import '../source_cursor.dart';
import '../source_mark.dart';
import '../span_decoration.dart';
import '../tone.dart';

bool clusterAt(SourceCursor cursor) =>
    cursor.peek == clusterChar &&
    DecorationAction.chars.contains(cursor.peekAt(1));

/// Reads the cluster at the cursor, if any, and returns [decoration] with it
/// applied.
SpanDecoration applyCluster(SourceCursor cursor, SpanDecoration decoration) {
  if (!clusterAt(cursor)) return decoration;
  final start = cursor.position;
  var result = decoration;
  cursor.take();
  while (true) {
    final action = DecorationAction.byChar[cursor.peek];
    if (action == null) break;
    cursor.take();
    result = result._apply(action);
  }
  cursor.mark(SourceMarkKind.cluster, start, cursor.position);

  final next = cursor.peekAt(1);
  final escapedDecoration =
      cursor.peek == escapeChar &&
      DecorationAction.chars.contains(next) &&
      next != clusterChar;
  if (escapedDecoration) cursor.takeAs(SourceMarkKind.escape);
  return result;
}

/// Where the cursor would be after the cluster at it, if any.
int afterCluster(SourceCursor cursor) {
  final ahead = cursor.copy();
  applyCluster(ahead, const SpanDecoration());
  return ahead.position;
}

extension on SpanDecoration {
  SpanDecoration _apply(DecorationAction action) => switch (action) {
    DecorationAction.larger => _copy(sizeOffset: sizeOffset + 1),
    DecorationAction.smaller => _copy(sizeOffset: sizeOffset - 1),
    DecorationAction.negative => _copy(tone: _toggle(Tone.negative)),
    DecorationAction.positive => _copy(tone: _toggle(Tone.positive)),
    DecorationAction.emphasis => _copy(isEmphasized: !isEmphasized),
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
