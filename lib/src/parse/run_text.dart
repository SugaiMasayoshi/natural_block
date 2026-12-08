import '../markup.dart';
import '../source_cursor.dart';
import '../source_mark.dart';
import '../span_decoration.dart';
import 'cluster.dart';

/// The text of a run, from the cursor up to a line break, a boundary of
/// [place] or a cluster, without the `\`s that keep markup as text. What it
/// reads is marked as [kind] in [decoration].
String readRunText(
  SourceCursor cursor,
  TextPlace place,
  SourceMarkKind kind,
  SpanDecoration decoration,
) {
  final escapable = {...place.boundaries, clusterChar, escapeChar};
  final text = StringBuffer();
  var literalStart = cursor.position;

  void endLiteral() {
    text.write(cursor.source.substring(literalStart, cursor.position));
    cursor.mark(kind, literalStart, cursor.position, decoration);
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
  return text.toString();
}
