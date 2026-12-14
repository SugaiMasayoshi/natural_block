import 'package:natural_block/natural_block.dart';
import 'package:test/test.dart';

void main() {
  /// Each node in [source], in order, with the text it was read from.
  List<String> spans(String source) {
    final document = NaturalBlockParser.parse(source);
    final normalized = normalizeSource(source);
    return [
      for (final node in [document, ...document.descendants])
        '${node.runtimeType} ${normalized.substring(node.start!, node.end!)}',
    ];
  }

  test('a block keeps its alignment marker and a span its cluster', () {
    expect(spans('a\n:*b:* c\n\n>d'), [
      'DocumentNode a\n:*b:* c\n\n>d',
      'ColumnNode a\n:*b:* c\n\n',
      'TextNode a',
      'TextSpanNode a',
      'TextNode :*b:* c',
      'TextSpanNode :*b',
      'TextSpanNode :* c',
      'TextNode ',
      'ColumnNode >d',
      'TextNode d',
      'TextSpanNode d',
    ]);
  });

  test('a row keeps its alignment marker and a cell its own', () {
    expect(spans('<^a^>b^\nc'), [
      'DocumentNode <^a^>b^\nc',
      'RowNode <^a^>b^\n',
      'CellNode a',
      'ColumnNode a',
      'TextNode a',
      'TextSpanNode a',
      'CellNode >b',
      'ColumnNode >b',
      'TextNode b',
      'TextSpanNode b',
      'ColumnNode c',
      'TextNode c',
      'TextSpanNode c',
    ]);
  });

  test('a spacer cuts a cell into blocks', () {
    expect(spans('^|\nb\n|\n^'), [
      'DocumentNode ^|\nb\n|\n^',
      'RowNode ^|\nb\n|\n^',
      'CellNode |\nb\n|\n',
      'SpacerNode |',
      'ColumnNode b\n',
      'TextNode b',
      'TextSpanNode b',
      'SpacerNode |',
    ]);
  });

  test('a table runs from its opening ~ to its closing ~', () {
    expect(spans('~\n^a^\nb^\n~\n`r`'), [
      'DocumentNode ~\n^a^\nb^\n~\n`r`',
      'ColumnNode ~\n^a^\nb^\n~\n`r`',
      'TableNode ~\n^a^\nb^\n~',
      'TableRowNode ^a^\n',
      'TableCellNode a',
      'TextNode a',
      'TextSpanNode a',
      'TableRowNode b^\n',
      'TableCellNode b',
      'TextNode b',
      'TextSpanNode b',
      'TextNode `r`',
      'RawSpanNode `r`',
    ]);
  });

  test('a raw block keeps its fences', () {
    expect(spans('```\nx\n```'), [
      'DocumentNode ```\nx\n```',
      'ColumnNode ```\nx\n```',
      'RawNode ```\nx\n```',
    ]);
  });

  test('offsets count CRLF as one character and drop the final line break', () {
    final document = NaturalBlockParser.parse('>a\r\n>b\r\n');
    final second = document.children[1];
    expect((second.start, second.end), (3, 5));
    expect((document.start, document.end), (0, 5));
  });

  test('normalizeSource writes line breaks as LF and drops the last one', () {
    expect(normalizeSource('a\r\nb\rc\n'), 'a\nb\nc');
    expect(normalizeSource('a\n\n'), 'a\n');
    expect(normalizeSource(''), '');
  });

  test('positions take no part in equality', () {
    final parsed = NaturalBlockParser.parse('a');
    final built = DocumentNode(
      children: [
        ColumnNode(
          children: [
            TextNode(children: [TextSpanNode(text: 'a')]),
          ],
        ),
      ],
    );
    expect(parsed, built);
    expect(parsed.hashCode, built.hashCode);
    expect(built.start, isNull);
  });

  test('a custom runs from its `@` to the end of its closing fence', () {
    String written(String source) {
      final custom = NaturalBlockParser.parse(source).descendants
          .firstWhere((node) => node is CustomSpanNode || node is CustomNode);
      return normalizeSource(source).substring(custom.start!, custom.end!);
    }

    expect(written('A @`page` B'), '@`page`');
    expect(written('A @``a`b`` B'), '@``a`b``');
    expect(written('A @`page'), '@`page');
    expect(written('^@`a`^b^'), '@`a`');
    expect(written(':+@```note\nx\n```\nB'), ':+@```note\nx\n```');
  });

  test('marks tell a custom from text', () {
    expect(
      [for (final mark in NaturalBlockParser.parse('@`a` b').marks) mark.kind],
      [
        SourceMarkKind.fence,
        SourceMarkKind.fence,
        SourceMarkKind.custom,
        SourceMarkKind.fence,
        SourceMarkKind.text,
      ],
    );
  });

  test('a document built by hand has no marks', () {
    expect(DocumentNode().marks, isEmpty);
  });
}
