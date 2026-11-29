library;

import '../nodes.dart';
import '../source_cursor.dart';
import '../source_mark.dart';
import 'layout_node.dart';

abstract final class NaturalBlockParser {
  /// The tree [source] describes. Never throws: any text is a document.
  static DocumentNode parse(String source) => parseWithMarks(source).document;

  /// The tree [source] describes, with what each stretch of it is, in order:
  /// the text runs draw and the markup around them, for an editor to color.
  static ({DocumentNode document, List<SourceMark> marks}) parseWithMarks(
    String source,
  ) {
    final cursor = SourceCursor(source);
    final children = <LayoutNode>[];

    while (!cursor.isEnd) {
      final before = cursor.position;
      final layout = parseLayoutNode(cursor);
      if (layout != null) children.add(layout);
      assert(
        cursor.position > before,
        'layout parse made no progress at ${cursor.position}',
      );
    }

    final document = DocumentNode(
      children: children,
      start: 0,
      end: cursor.source.length,
    );
    return (document: document, marks: List.unmodifiable(cursor.marks));
  }
}
