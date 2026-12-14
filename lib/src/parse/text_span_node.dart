import '../markup.dart';
import '../nodes.dart';
import '../source_cursor.dart';
import '../span_decoration.dart';
import 'run_text.dart';

/// A run of text read from [start], where the cluster that opens it, if
/// any, begins.
TextSpanNode? parseTextSpanNode(
  SourceCursor cursor,
  int start,
  SpanDecoration decoration,
  TextPlace place,
) {
  final text = readRunText(cursor, place, decoration);
  if (text.isEmpty) return null;
  return TextSpanNode(
    text: text,
    decoration: decoration,
    start: start,
    end: cursor.position,
  );
}
