import '../markup.dart';
import '../source_cursor.dart';
import '../span_decoration.dart';
import 'span_decoration.dart';

bool clusterAt(SourceCursor cursor) =>
    cursor.peek == clusterChar &&
    DecorationAction.chars.contains(cursor.peekAt(1));

SpanDecoration parseCluster(SourceCursor cursor, SpanDecoration style) {
  cursor.take();

  var result = style;
  while (!cursor.isEnd) {
    final char = cursor.peek;

    if (char == escapeChar) {
      final next = cursor.peekAt(1);
      final escapedDecoration =
          DecorationAction.chars.contains(next) && next != clusterChar;
      if (escapedDecoration) cursor.take();
      return result;
    }

    final action = DecorationAction.byChar[char];
    if (action == null) return result;
    cursor.take();
    result = result.apply(action);
  }
  return result;
}
