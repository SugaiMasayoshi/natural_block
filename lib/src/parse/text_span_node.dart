import '../markup.dart';
import '../nodes.dart';
import '../source_cursor.dart';
import '../source_mark.dart';
import '../span_decoration.dart';
import 'decoration.dart';

/// A run up to a line break, a boundary of [place] or a cluster, its text
/// without the `\`s that keep markup as text.
(TextSpanNode?, SpanDecoration) parseTextSpanNode(
  SourceCursor cursor,
  SpanDecoration incoming,
  TextPlace place,
) {
  final start = cursor.position;
  var style = incoming;
  if (clusterAt(cursor)) style = parseCluster(cursor, style);
  final textStart = cursor.position;

  final escapable = {...place.boundaries, clusterChar, escapeChar};
  final text = StringBuffer();
  var literalStart = textStart;

  void endLiteral() {
    text.write(cursor.source.substring(literalStart, cursor.position));
    cursor.mark(SourceMarkKind.text, literalStart, cursor.position, style);
  }

  while (!cursor.isEnd) {
    final char = cursor.peek;
    if (char == escapeChar && escapable.contains(cursor.peekAt(1))) {
      endLiteral();
      cursor.takeAs(SourceMarkKind.escape);
      literalStart = cursor.position;
      cursor.take();
      continue;
    }
    final ends =
        char == '\n' || place.boundaries.contains(char) || clusterAt(cursor);
    if (ends) break;
    cursor.take();
  }
  endLiteral();

  if (text.isEmpty) return (null, style);
  final span = TextSpanNode(
    text: text.toString(),
    decoration: style,
    start: start,
    end: cursor.position,
    textStart: textStart,
    textEnd: cursor.position,
  );
  return (span, style);
}
