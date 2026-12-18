import 'normalize_source.dart';
import 'source_mark.dart';
import 'span_decoration.dart';

class SourceCursor {
  final String source;

  int _position = 0;

  /// What each stretch read so far is, in order.
  final List<SourceMark> marks = [];

  SourceCursor(String source) : source = normalizeSource(source);

  SourceCursor._at(this.source, this._position);

  /// A cursor at the same place, to read ahead without moving this one, with
  /// marks of its own.
  SourceCursor copy() => SourceCursor._at(source, _position);

  int get position => _position;

  bool get isEnd => _position >= source.length;

  String get peek => _position < source.length ? source[_position] : '';

  String peekAt(int offset) {
    final index = _position + offset;
    return index >= 0 && index < source.length ? source[index] : '';
  }

  String take() => source[_position++];

  /// Takes the next character if it is [char].
  bool takeIf(String char) {
    if (peek != char) return false;
    _position++;
    return true;
  }

  void jumpTo(int index) => _position = index;

  /// Marks [start] to [end] as [kind], a mark for each line it spans.
  void mark(
    SourceMarkKind kind,
    int start,
    int end, [
    SpanDecoration? decoration,
  ]) {
    var lineStart = start;
    for (var index = start; index <= end; index++) {
      if (index < end && source[index] != '\n') continue;
      if (lineStart < index) {
        marks.add(SourceMark(kind, lineStart, index, decoration));
      }
      lineStart = index + 1;
    }
  }

  /// Takes the next character and marks it as [kind].
  String takeAs(SourceMarkKind kind) {
    mark(kind, _position, _position + 1);
    return take();
  }
}
