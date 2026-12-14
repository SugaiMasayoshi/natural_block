import 'span_decoration.dart';

enum SourceMarkKind {
  /// Text a run draws, with the [SourceMark.decoration] it is drawn in.
  text,

  /// The text of a custom, with the [SourceMark.decoration] in effect where
  /// it is written.
  custom,

  /// Text between fences, drawn as written.
  raw,

  /// A `\` that keeps the character after it as text.
  escape,

  /// `<`, `=` or `>`.
  align,

  /// A `^` that opens or ends a row's cell.
  row,

  /// A `~` that opens or closes a table.
  table,

  /// The `|`s of a spacer.
  spacer,

  /// The backticks around raw text and customs, and a custom's `@`.
  fence,

  /// A `:`-led cluster of decoration.
  cluster,
}

/// What one stretch of a line in the source is. The marks of a source lie in
/// order without overlapping, and every character but a line break is in
/// exactly one of them.
final class SourceMark {
  final SourceMarkKind kind;

  /// Counted in the source as `normalizeSource` returns it.
  final int start;
  final int end;

  /// Set for [SourceMarkKind.text], [SourceMarkKind.custom] and
  /// [SourceMarkKind.raw].
  final SpanDecoration? decoration;

  const SourceMark(this.kind, this.start, this.end, [this.decoration]);

  @override
  String toString() => 'SourceMark($kind, $start, $end, $decoration)';

  @override
  bool operator ==(Object other) =>
      other is SourceMark &&
      kind == other.kind &&
      start == other.start &&
      end == other.end &&
      decoration == other.decoration;

  @override
  int get hashCode => Object.hash(kind, start, end, decoration);
}
