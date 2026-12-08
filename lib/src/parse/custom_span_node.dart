import '../markup.dart';
import '../nodes.dart';
import '../source_cursor.dart';
import '../source_mark.dart';
import 'cluster.dart';
import 'run_style.dart';
import 'run_text.dart';

/// A custom's payload read from [start], where the cluster that opens it, if
/// any, begins, with where the cluster after it ends when that closes it.
CustomSpanNode? parseCustomSpanNode(
  SourceCursor cursor,
  int start,
  RunStyle style,
  TextPlace place,
) {
  final text = readRunText(
    cursor,
    place,
    SourceMarkKind.custom,
    style.decoration,
  );
  if (text.isEmpty) return null;
  final end = cursor.position;
  return CustomSpanNode(
    text: text,
    decoration: style.decoration,
    start: start,
    end: end,
    closingEnd: closingClusterEnd(cursor, style) ?? end,
  );
}
