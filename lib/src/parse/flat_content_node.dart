import '../markup.dart';
import '../nodes.dart';
import '../source_cursor.dart';
import '../source_mark.dart';
import 'custom.dart';
import 'layout_node.dart';
import 'raw.dart';
import 'table_node.dart';
import 'text_node.dart';

/// [atLineStart] is whether the cursor starts a line or a cell, the only
/// place a raw or custom block opens and a `\` keeps the markup after it as text.
FlatContentNode? parseFlatContentNode(
  SourceCursor cursor,
  TextPlace place, {
  required bool atLineStart,
}) {
  if (atLineStart) {
    if (rawBlockAt(cursor)) return parseRawNode(cursor);
    if (customBlockAt(cursor)) return parseCustomNode(cursor);
    final markupStart = cursor.position + 1;
    final escapesMarkup =
        cursor.peek == escapeChar &&
        (alignMarkers.containsKey(cursor.peekAt(1)) ||
            layoutOpensAt(cursor.source, markupStart, place) ||
            tableAt(cursor.source, markupStart));
    if (escapesMarkup) cursor.takeAs(SourceMarkKind.escape);
  }
  return parseTextNode(cursor, place);
}
