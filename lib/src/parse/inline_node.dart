import '../markup.dart';
import '../nodes.dart';
import '../source_cursor.dart';
import '../span_decoration.dart';
import 'cluster.dart';
import 'custom.dart';
import 'raw.dart';
import 'text_span_node.dart';

/// A raw region, a custom, or a run with the cluster before it, and the
/// decoration in effect after it.
(InlineNode?, SpanDecoration) parseInlineNode(
  SourceCursor cursor,
  SpanDecoration decoration,
  TextPlace place,
) {
  if (cursor.peek == rawChar) {
    return (parseRawSpanNode(cursor, decoration), decoration);
  }
  if (customAt(cursor.source, cursor.position)) {
    return (parseCustomSpanNode(cursor, decoration), decoration);
  }
  final start = cursor.position;
  final runDecoration = applyCluster(cursor, decoration);
  return (
    parseTextSpanNode(cursor, start, runDecoration, place),
    runDecoration,
  );
}
