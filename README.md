# natural_block

[日本語](README.ja.md)

A lightweight markup language for Dart that leaves ordinary prose alone.
`natural_block` parses layout (blocks, rows, tables, alignment, spacers),
semantic decoration (size, tone, emphasis), and raw code regions into a
syntax tree you can map to widgets. `C++`, `100%`, `a > b`, `10~20`, and
`you@example.com` need no escaping.

To draw the tree in Flutter, use
[natural_block_flutter](https://github.com/SugaiMasayoshi/natural_block_flutter).

## Getting started

```
dart pub add natural_block
```

natural_block files use the extension `.nblk`. For syntax highlighting in
VS Code and Open VSX editors, see the
[natural_block extension](https://github.com/SugaiMasayoshi/natural_block_editors).

## Usage

```dart
import 'package:natural_block/natural_block.dart';

void main() {
  final document = NaturalBlockParser.parse('^:!Danger Zone^:%Safe Zone^');
  print(document);
}
```

`parse` never throws and returns a `DocumentNode`. The tree is immutable and
compares structurally:

- `DocumentNode` holds `ColumnNode`s, `RowNode`s and `SpacerNode`s; a
  `RowNode` holds `CellNode`s as its cells, and a `CellNode` holds
  `ColumnNode`s and `SpacerNode`s, as a document does.
- A `ColumnNode` holds content: `TextNode`, `RawNode`, `CustomNode`, and
  `TableNode`.
- A `TextNode` is one line, holding `TextSpanNode`s (text with a
  `SpanDecoration`), `RawSpanNode`s and `CustomSpanNode`s. A blank line
  holds none.
- A `TableNode` holds `TableRowNode`s of `TableCellNode`s, and `columns`
  holds each column's alignment.

Every node records where it was read from in `start` and `end`. The offsets
count in the source with its line breaks written as `\n` and its final line
break dropped, which `normalizeSource` returns. Positions take no part in
equality. `descendants` returns every node below a node, in the order they
were written.

A custom's `start` and `end` cover all of it as written, from its `@` to
its closing fence, or, left unclosed, to the end of its line inline and of
the document as a block. A block custom's decoration written before its
`@` is in it too, so an app cuts the custom out of the source between
them.

```dart
final source = 'before @`page` after';
final document = NaturalBlockParser.parse(source);
for (final node in document.descendants) {
  if (node case CustomSpanNode(:final start?, :final end?)) {
    print(normalizeSource(source).substring(start, end)); // @`page`
  }
}
```

A `DocumentNode`'s `marks` say what each stretch of the source is, in order,
as `SourceMark`s: the text runs draw, customs' payloads, raw text, and the
markup the tree leaves out (`<`, `^`, `~`, `|`, fences, clusters and
escapes). Every character but a line break is in exactly one mark, and no
mark crosses a line, so an editor colors the source from them without
reading the markup again. A document built by hand has none, and marks take
no part in equality.

## Syntax

### Layout

| Symbol | Meaning | Example |
|---|---|---|
| `<` `=` `>` | At the start of a line: a new block, aligned start, center, end | `=Title` |
| `^` | At the start of a line: a row, cells split by `^`, closed by a `^` | `^Left^Right^` |
| `~` | On a line of its own: a table of `^...^` rows, closed by another `~` on a line of its own | below |
| `\|` | On a line of its own: a spacer, sharing out the height left over; `\|\|` takes twice as much | below |

- A block runs until a line that starts with `<`, `=`, `>` or `^`, or a
  line of `|` alone. Every other line stays in it, blank lines included, as
  a line of its text. Spaces are never trimmed.
- A blank line is a line with nothing on it: `上\n\n=下` is a text of `上`
  and a blank line, and `^A^\n\n=下` puts a text of one blank line between
  the row and `下`. A line that holds only decoration, such as `:+`, is
  blank too.
- A row ends at a `^` that ends a line, or at the end of the document. A cell
  can hold several lines (`^Left\nsecond line^Right^`). An empty cell keeps
  its place, so `^Left^^Right^` pushes `Right` to the far edge.
- A marker at the start of a line aligns the block it opens; one after a `^`
  aligns that cell. `=^A^B^>C^` centers every cell that does not say
  otherwise. Only one marker is read: `<>a` is a start-aligned `>a`.
- A table opens at a `~` alone on its line, at the start of a line or of a
  row's cell, and closes at the next `~` alone on its line, or at the end of
  the document. A `~` with anything after it on its line is text, so
  `~/.bashrc` needs no escaping. Inside a row's cell, the closing `~` takes
  its own line, and the `^` that ends the cell goes on the next. Its rows
  are read like rows outside it, so a cell can hold several lines, and a
  row also ends at the line that closes the table. A row may leave out its
  opening `^`, but not its closing one. A table holds only rows, so a blank
  line between them only spaces out the source; write an empty row as
  `^^`. A column takes its alignment from the first row that has it; a
  marker on a cell overrides just that cell:

  ```
  ~
  <Item  ^>Price^
  apple  ^   100^
  orange ^    80^
  ~
  ```

- A spacer is `|` alone: a line of `|  ` with spaces after it is text.
  Where the height is not set, a spacer takes none.

  ```
  |
  =Title
  |
  ```

- A row's cell is as tall as its row, so a spacer at the head of a cell or
  of a line in it places the cell's content. The `^` that closes the cell
  after a spacer goes on the next line.

  ```
  ^Image^|
  Caption
  |
  ^
  ```

- A `|` in a table's cell, or with text after it, is text.

- The last line break of the source, the one an editor adds when saving, is
  ignored.

### Decoration

A `:` followed by decoration characters forms a cluster. Each character
applies in order, and the decoration lasts until the end of the line or the
next block. The line break that ends a line is never decorated.

| Cluster | Meaning |
|---|---|
| `:+` `:-` | One size step larger or smaller; repeat to stack (`:+++`) |
| `:!` `:%` | Negative or positive tone; toggles, and one replaces the other |
| `:*` | Emphasis; toggles |
| `::` | Resets tone and emphasis, but not size |

Combine characters in one cluster: `:!*` is negative and emphasized. Two
clusters back to back are different, because a following `:` is read as a
reset -- `:!:*` leaves only emphasis.

Without a `:` in front, `+ - ! % *` are ordinary text.

### Raw regions

Text between `` ` `` fences is taken exactly as written: no separators,
decoration, or escapes.

````text
比較は`a == b`です

```
cat file.txt | grep foo | wc -l
```
````

- A fence of three or more backticks at the start of a line or a cell that
  does not close on its line opens a block (`RawNode`). Decoration written
  before the fence is the block's: ```` :+``` ```` draws the code a step
  larger. The block runs to the next line that starts with a fence as
  long, or to the end of the document, and anything after the closing fence
  continues as text. Its text starts on the line after the opening fence
  and ends before the line break in front of the closing fence.
- What follows the opening fence on its line is the block's name, in
  `RawNode`'s `name`, trimmed, or null when nothing is there:
  ```` ```dart ```` names the code's language, for one.
- Any other region is inline (`RawSpanNode`) and stays on its line: it
  closes at a run of exactly as many backticks as opened it, so ``` `` ```
  can contain single backticks, or at the end of the line.
- An empty region produces nothing.

### Customs

An `@` right before a raw region's opening fence makes it a custom. The app
decides what its text means: a URL, an image, a slide break, or a note for
the speaker, for example. Its text is read as raw text is, so
`` @`10:30 :-) a^b` `` holds `10:30 :-) a^b`.

````text
@`https://example.com` を参照

@```note(話す速さ)
ここはゆっくり。
間を取る。
```
````

- An inline custom (`CustomSpanNode`) holds the region's text in `text`.
  Like a raw region, an empty one produces nothing.
- At the start of a line or a cell, `` @``` `` opens a block custom
  (`CustomNode`). It holds what follows the fence on its line in
  `payload`, trimmed as a raw block's name is, and the lines after it in
  `text`. Either may be empty. It closes as a raw block does.
- A region whose text starts with `@` is no custom: `` `@override` `` is a
  raw region.
- A custom holds the decoration in effect where it is written in
  `decoration`. In ``` :-- see @`link(a.html)` for more ```, the link sits
  among text two steps smaller. Whether that decoration matters is the
  app's to decide for each custom.

A payload that takes an argument is written `name(<argument>)`, as
`image(<source>)` is. `payloadParts(payload)` gives the name and the
argument at once, `(name: 'note', argument: '話す速さ')`, so payloads can be
told apart by name. `payloadArgument(payload, 'note')` gives what is inside
`note(...)`, or null when the payload is not one. A raw block's name reads
with the same functions.

The argument stays one string. For several values, separate them with
commas and read them with `readArguments(argument)`. A value can have a
name.

```text
@`image(photos/a.png, width: 800)`
@`image("https://example.com/a,b.png", alt: "old, new")`
```

- Each part between commas is one value, trimmed.
- A value written `name: value` has a name. A name starts with a letter or
  `_`, followed by letters, digits, `_` and `-` (`line-height: 1.2`). The
  `:` takes a space after it, so `https://…` and `C:/talk/a.png` stay
  values without a name.
- A value that starts with `"` runs to the next `"`, commas and `: `
  included. In it, as in text, `\"` is `"` and `\\` is `\`, and any other
  `\` stays, so `"C:\talk\a.png"` is written as it is. `readQuoted(source,
  start)` reads it the same way elsewhere.
- `readArguments` gives the values without a name in the order written,
  and the named ones by name. `readArguments('a.png, width: 800')` gives
  `['a.png']` and `{'width': '800'}`. Every value is a string; whether to
  read it as a number is the app's to decide.
- When a name is written twice, a `"` is left open, or anything but spaces
  comes between a closing `"` and the next comma, `readArguments` gives
  null.
- Named values are written `name: value`, as rfwtxt from
  [Remote Flutter Widgets](https://pub.dev/packages/rfw) writes them.

When `readArguments` gives null, or a name is one it does not know, or
there are more values without a name than it takes, an app declines the
payload. It shows as written, as a payload the app does not know does, so
`width:800` (no space) and `widht: 800` (misspelled) are seen by whoever
wrote them.

An argument that is prose with commas in it is used whole, without
`readArguments`.

### Escaping

A backslash escapes only what would otherwise be markup at that point:

- Anywhere: `\:`, `` \` ``, and `\\`.
- Inside a row or a table: `\^`.
- Inside a cluster: any decoration character. The escape also ends the
  cluster, so `:---\%%%` is `%%%` at -3.
- At the start of a line or a cell: `\<`, `\=`, `\>`, `\^`, and a `\~` or
  `\|` that would open a table or a spacer.
- Right before a fence: an `\@` that would open a custom. `` \@`a` `` is `@`
  and the raw region `a`.

Everywhere else a backslash is kept, so `C:\Users\you` needs no escaping. A
doubled backslash still collapses to one: write `\\\\server` for
`\\server`.

## Additional information

- Bugs and feature requests:
  [GitHub issues](https://github.com/SugaiMasayoshi/natural_block/issues).
- Why the syntax is the way it is: [doc/design.md](doc/design.md)
  (in Japanese).
- Contributing: a change to the syntax shows up in the grid tests; see
  the tests section of [doc/design.md](doc/design.md#テスト).
