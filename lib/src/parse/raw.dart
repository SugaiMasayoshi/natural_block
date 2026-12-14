import '../markup.dart';
import '../nodes.dart';
import '../source_cursor.dart';
import '../source_mark.dart';
import '../span_decoration.dart';
import 'cluster.dart';

const _blockFence = 3;

/// Whether a raw block opens at the cursor, the start of a line or a cell: a
/// fence of three or more backticks, after any decoration, that does not
/// close on its own line.
bool rawBlockAt(SourceCursor cursor) =>
    blockFenceAt(cursor.source, afterCluster(cursor));

RawNode? parseRawNode(SourceCursor cursor) {
  final start = cursor.position;
  final decoration = applyCluster(cursor, const SpanDecoration());
  final (:info, :text) = readRawBlock(cursor, SourceMarkKind.raw, decoration);
  if (text.isEmpty) return null;
  return RawNode(
    text: text,
    name: info.isEmpty ? null : info,
    decoration: decoration,
    start: start,
    end: cursor.position,
  );
}

/// The block whose fence is at the cursor, marked as [kind] in [decoration]:
/// what follows the fence on its line, trimmed, as its info, and the lines
/// up to the next line that starts with a fence as long, or to the end of
/// the document, as its text.
({String info, String text}) readRawBlock(
  SourceCursor cursor,
  SourceMarkKind kind,
  SpanDecoration decoration,
) {
  final source = cursor.source;
  final fenceStart = cursor.position;
  final fence = _fenceAt(source, fenceStart);
  final fenceEnd = fenceStart + fence;
  final openingLineEnd = _lineEndFrom(source, fenceEnd);

  var lineStart = openingLineEnd + 1;
  while (lineStart < source.length && _fenceAt(source, lineStart) != fence) {
    lineStart = _lineEndFrom(source, lineStart) + 1;
  }
  final closed = lineStart < source.length;
  final textStart = openingLineEnd + 1;
  final textEnd = closed ? lineStart - 1 : source.length;
  cursor.mark(SourceMarkKind.fence, fenceStart, fenceEnd);
  cursor.mark(kind, fenceEnd, textEnd, decoration);
  if (closed) cursor.mark(SourceMarkKind.fence, lineStart, lineStart + fence);
  cursor.jumpTo(closed ? lineStart + fence : source.length);

  return (
    info: source.substring(fenceEnd, openingLineEnd).trim(),
    text: textStart < textEnd ? source.substring(textStart, textEnd) : '',
  );
}

RawSpanNode? parseRawSpanNode(SourceCursor cursor, SpanDecoration decoration) {
  final start = cursor.position;
  final text = readRawSpan(cursor, SourceMarkKind.raw, decoration);
  if (text.isEmpty) return null;
  return RawSpanNode(
    text: text,
    decoration: decoration,
    start: start,
    end: cursor.position,
  );
}

/// The text of the region whose fence is at the cursor, marked as [kind] in
/// [decoration]: up to a fence as long as the one that opened it, or to the
/// end of the line.
String readRawSpan(
  SourceCursor cursor,
  SourceMarkKind kind,
  SpanDecoration decoration,
) {
  final start = cursor.position;
  final source = cursor.source;
  final fence = _fenceAt(source, start);
  final textStart = start + fence;
  final closer = _closerOnLine(source, textStart, fence);
  final textEnd = closer ?? _lineEndFrom(source, textStart);
  cursor.mark(SourceMarkKind.fence, start, textStart);
  cursor.mark(kind, textStart, textEnd, decoration);
  if (closer != null) cursor.mark(SourceMarkKind.fence, closer, closer + fence);
  cursor.jumpTo(closer == null ? textEnd : closer + fence);
  return source.substring(textStart, textEnd);
}

/// Whether a fence at [index] opens a block: three or more backticks that
/// do not close on their own line.
bool blockFenceAt(String source, int index) {
  final fence = _fenceAt(source, index);
  return fence >= _blockFence &&
      _closerOnLine(source, index + fence, fence) == null;
}

int _fenceAt(String source, int index) {
  var end = index;
  while (end < source.length && source[end] == rawChar) {
    end += 1;
  }
  return end - index;
}

int _lineEndFrom(String source, int index) {
  final lineBreak = source.indexOf('\n', index);
  return lineBreak == -1 ? source.length : lineBreak;
}

/// Where a run of exactly [fence] backticks starts on the line from [from].
int? _closerOnLine(String source, int from, int fence) {
  var index = from;
  while (index < source.length && source[index] != '\n') {
    final run = _fenceAt(source, index);
    if (run == fence) return index;
    index += run == 0 ? 1 : run;
  }
  return null;
}
