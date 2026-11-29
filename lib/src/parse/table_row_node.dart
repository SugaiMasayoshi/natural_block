import '../markup.dart';
import '../nodes.dart';
import '../source_cursor.dart';
import '../source_mark.dart';
import 'table_cell_node.dart';

/// A row from its opening `^`, which a line may leave out, to the `^` that
/// ends a line, or to the line that closes the table, or to the end of the
/// document.
TableRowNode parseTableRowNode(SourceCursor cursor) {
  final start = cursor.position;
  if (cursor.peek == rowChar) cursor.takeAs(SourceMarkKind.row);

  final cells = <TableCellNode>[];
  while (true) {
    cells.add(parseTableCellNode(cursor));
    if (cursor.peek != rowChar) break;

    cursor.takeAs(SourceMarkKind.row);
    if (cursor.isEnd) break;
    if (cursor.peek == '\n') {
      cursor.take();
      break;
    }
  }
  return TableRowNode(children: cells, start: start, end: cursor.position);
}
