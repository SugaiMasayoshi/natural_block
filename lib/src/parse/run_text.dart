import '../markup.dart';
import '../source_cursor.dart';
import '../source_mark.dart';
import '../span_decoration.dart';
import 'cluster.dart';
import 'custom.dart';

/// The text of a run, from the cursor up to a line break, a boundary of
/// [place], a cluster or a custom, without the `\`s that keep markup as
/// text. What it reads is marked as text in [decoration].
String readRunText(
  SourceCursor cursor,
  TextPlace place,
  SpanDecoration decoration,
) {
  final escapable = {...place.boundaries, clusterChar, escapeChar};
  final source = cursor.source;
  final text = StringBuffer();
  var literalStart = cursor.position;

  void endLiteral() {
    text.write(source.substring(literalStart, cursor.position));
    cursor.mark(SourceMarkKind.text, literalStart, cursor.position, decoration);
  }

  while (!cursor.isEnd) {
    final char = cursor.peek;
    final escapes =
        char == escapeChar &&
        (escapable.contains(cursor.peekAt(1)) ||
            customAt(source, cursor.position + 1));
    if (escapes) {
      endLiteral();
      cursor.takeAs(SourceMarkKind.escape);
      literalStart = cursor.position;
      cursor.take();
      continue;
    }
    final ends =
        char == '\n' ||
        place.boundaries.contains(char) ||
        clusterAt(cursor) ||
        customAt(source, cursor.position);
    if (ends) break;
    cursor.take();
  }
  endLiteral();
  return text.toString();
}
