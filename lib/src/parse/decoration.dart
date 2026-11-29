import '../markup.dart';
import '../source_cursor.dart';
import '../source_mark.dart';
import '../span_decoration.dart';
import 'span_decoration.dart';

bool clusterAt(SourceCursor cursor) =>
    cursor.peek == clusterChar &&
    DecorationAction.chars.contains(cursor.peekAt(1));

SpanDecoration parseCluster(SourceCursor cursor, SpanDecoration style) {
  final start = cursor.position;
  cursor.take();

  var result = style;
  while (!cursor.isEnd) {
    final action = DecorationAction.byChar[cursor.peek];
    if (action == null) break;
    cursor.take();
    result = result.apply(action);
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
