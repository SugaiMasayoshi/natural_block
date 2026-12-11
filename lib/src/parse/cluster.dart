import '../markup.dart';
import '../source_cursor.dart';
import '../source_mark.dart';
import 'run_style.dart';

bool clusterAt(SourceCursor cursor) =>
    cursor.peek == clusterChar &&
    DecorationAction.chars.contains(cursor.peekAt(1));

RunStyle applyCluster(SourceCursor cursor, RunStyle style) {
  final start = cursor.position;
  final (:end, style: result) = _readCluster(cursor.source, start, style);
  cursor.jumpTo(end);
  cursor.mark(SourceMarkKind.cluster, start, end);

  final next = cursor.peekAt(1);
  final escapedDecoration =
      cursor.peek == escapeChar &&
      DecorationAction.chars.contains(next) &&
      next != clusterChar;
  if (escapedDecoration) cursor.takeAs(SourceMarkKind.escape);
  return result;
}

/// Where the cluster at the cursor ends, when it closes the custom open in
/// [style]; null when no cluster is there or the custom stays open.
int? closingClusterEnd(SourceCursor cursor, RunStyle style) {
  if (!clusterAt(cursor)) return null;
  final (:end, style: after) = _readCluster(
    cursor.source,
    cursor.position,
    style,
  );
  return style.isCustom && !after.isCustom ? end : null;
}

({int end, RunStyle style}) _readCluster(
  String source,
  int start,
  RunStyle style,
) {
  var end = start + 1;
  var result = style;
  while (end < source.length) {
    final action = DecorationAction.byChar[source[end]];
    if (action == null) break;
    end++;
    result = result.apply(action);
  }
  return (end: end, style: result);
}
