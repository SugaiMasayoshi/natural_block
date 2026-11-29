import '../horizontal_align.dart';
import '../markup.dart';
import '../source_cursor.dart';
import '../source_mark.dart';

HorizontalAlign parseAlign(SourceCursor cursor) {
  final marker = alignMarkers[cursor.peek];
  if (marker == null) return HorizontalAlign.unstated;
  cursor.takeAs(SourceMarkKind.align);
  return marker;
}
