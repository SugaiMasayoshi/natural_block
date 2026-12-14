import '../markup.dart';
import '../nodes.dart';
import '../source_cursor.dart';
import '../source_mark.dart';
import '../span_decoration.dart';
import 'cluster.dart';
import 'raw.dart';

/// Whether a custom opens at [index]: an `@` right before a fence.
bool customAt(String source, int index) =>
    index + 1 < source.length &&
    source[index] == customChar &&
    source[index + 1] == rawChar;

/// Whether a custom block opens at the cursor, the start of a line or a
/// cell: a raw block's fence, after any decoration, with `@` right before it.
bool customBlockAt(SourceCursor cursor) {
  final at = afterCluster(cursor);
  return customAt(cursor.source, at) && blockFenceAt(cursor.source, at + 1);
}

/// A custom block, at the start of a line or a cell: the decoration before
/// its `@`, then a raw block.
CustomNode parseCustomNode(SourceCursor cursor) {
  final start = cursor.position;
  final decoration = applyCluster(cursor, const SpanDecoration());
  cursor.takeAs(SourceMarkKind.fence);
  final (:info, :text) = readRawBlock(
    cursor,
    SourceMarkKind.custom,
    decoration,
  );
  return CustomNode(
    payload: info,
    text: text,
    decoration: decoration,
    start: start,
    end: cursor.position,
  );
}

/// A custom inside a line, from its `@` at the cursor, in the [decoration]
/// in effect around it.
CustomSpanNode? parseCustomSpanNode(
  SourceCursor cursor,
  SpanDecoration decoration,
) {
  final start = cursor.position;
  cursor.takeAs(SourceMarkKind.fence);
  final text = readRawSpan(cursor, SourceMarkKind.custom, decoration);
  if (text.isEmpty) return null;
  return CustomSpanNode(
    text: text,
    decoration: decoration,
    start: start,
    end: cursor.position,
  );
}
