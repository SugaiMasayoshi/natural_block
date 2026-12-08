import '../markup.dart';
import '../nodes.dart';
import '../source_cursor.dart';
import '../source_mark.dart';
import 'run_style.dart';
import 'run_text.dart';

/// A run of text read from [start], where the cluster that opens it, if
/// any, begins.
TextSpanNode? parseTextSpanNode(
  SourceCursor cursor,
  int start,
  RunStyle style,
  TextPlace place,
) {
  final text = readRunText(
    cursor,
    place,
    SourceMarkKind.text,
    style.decoration,
  );
  if (text.isEmpty) return null;
  return TextSpanNode(
    text: text,
    decoration: style.decoration,
    start: start,
    end: cursor.position,
  );
}
