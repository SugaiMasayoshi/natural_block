## Unreleased

- A line with many raw regions on it parses in time that grows with its
  length, where it grew with the square of it: looking for a closing fence
  stops at the end of the line instead of finding the end first.

- A parsed `DocumentNode` has `marks`: what each stretch of the source is,
  as `SourceMark`s in order. They are the text runs draw, with their
  decoration, customs' payloads, raw text, and the markup the tree leaves
  out (`<`, `^`, `~`, `|`, fences, clusters and escapes). Every character
  but a line break is in exactly one mark, and no mark crosses a line, so an
  editor colors the source from them without reading the markup again.
  A document built by hand has none, and marks take no part in equality.

- Breaking: a custom is a raw region with `@` right before its opening
  fence, where it was a run between `:@` marks. `@` is no longer a
  decoration letter, `SpanDecoration` no longer has `isCustom`, and `:@` is
  text. Its text is read as raw text is, so `` @`10:30 :-) a^b` `` holds
  `10:30 :-) a^b`. A `` `@override` `` is still a raw region. `\@` before
  a fence writes `@`.
  - In a line it is a `CustomSpanNode`, whose `text` is the region's text.
    A `switch` over `InlineNode` has to say what a custom is.
  - At the head of a line or cell, `` @``` `` opens a `CustomNode` block,
    whose `payload` is the rest of the fence's line, trimmed, and whose
    `text` is the lines after it, closed as a raw block is. Either may be
    empty. A `switch` over a column's content has to say what it is.
  - It carries the decoration in effect where it is written; whether that
    matters is the app's to decide per custom.
  - Its `start` and `end` cover all of it, from `@` to the end of the
    closing fence, and a block's decoration written before its `@` too, so
    an app cuts it out of the source between them. Its marks are
    `SourceMarkKind.custom`.

- Breaking: what follows an opening fence on its line is the raw block's
  `name`, trimmed, or null when there is nothing there, where it was the
  block's first line. The block's text starts on the next line. A name
  written as `name(<argument>)` reads with `payloadParts`.

- `readArguments(argument)` reads a payload's argument as values between
  commas, each trimmed: those without a name in order, and those written
  `name: value` by name, as rfwtxt writes them. A value in `"…"` keeps its
  commas. It is null for a name written twice or a `"` that does not close
  the value; an app declines it then, and for a name it does not know.
- `readQuoted(source, start)` reads a `"…"` string, where `\"` and `\\`
  are `"` and `\` and any other backslash stays.

- `\<`, `\=` and `\>` at the start of any line of a cell escape the marker,
  as the README says, where only the head of a cell did and a later line
  of the cell kept the backslash.
- `payloadParts(payload)` gives a payload's name and the argument between
  its parentheses at once, so a caller can tell its payloads apart by name:
  `image(a.png)` is `(name: 'image', argument: 'a.png')`, and `page` is
  `(name: 'page', argument: null)`.
- Breaking: a spacer is a line of `|` alone, with nothing after it, where
  spaces after it were ignored and, in a row's cell, a `^` could follow it.
  A line of `|  ` is text, as a `~` with spaces after it is, and the `^`
  that closes a cell after a spacer goes on the next line, as it does
  after a table's closing `~`.
- Breaking: a `~` opens a table only alone on its line, and closes one only
  alone on its line, so `~/.bashrc` and `~ 約100円` at the start of a line
  are text where they opened a table that took in the rest of the document.
  A table's first row goes on the line after its `~`, and in a row's cell
  the closing `~` takes its own line before the `^` that ends the cell. A
  `\~` that would open nothing keeps its backslash, as `10\~20` does.
- Breaking: a `TextNode` is one line, holding the runs written on it, where
  it held the runs of several lines with the line breaks in their text.
  Lines written one after another are `TextNode`s side by side in their
  block or cell, and a blank line is a `TextNode` with no runs. A run's text
  never holds a line break, and is never empty.
- Breaking: a blank line at the end of the document is dropped, as it was
  after a table or a raw block, so a slide does not grow by the line left
  before the next one.
- A `\` at the start of a line or a cell keeps the markup after it as text
  wherever that markup could open something, after an alignment marker
  too: `=\|` is a centred `|`, where it kept the backslash.
- Breaking: a blank line after a table, a row or a spacer is a text of one
  blank line, where it was dropped, so `^A^\n\n=B` has one empty line
  between, as `A\n\n=B` has. Blank lines between a table's rows are still
  nothing.
- A line that holds only decoration, or only an empty raw region, is a blank
  line, where it could disappear: `:+\n` before a raw block, or at the end
  of the document.
- Breaking: a raw block opens only at the start of a line or a cell, at a
  fence of three or more backticks that does not close on its line, and
  closes at the next line that starts with a fence as long. An inline
  region stays on its line, closing at the end of the line when nothing
  closes it, so a forgotten backtick no longer turns the rest of the
  document into code. A block opened partway through a line, as
  `` a ```\nx\n``` `` was, or fenced with fewer than three backticks, is
  now inline.
- Breaking: a `RawNode` carries the `decoration` written before its fence,
  as a `RawSpanNode` carries the one around it, and is equal only to one
  with the same decoration. ```` :+``` ```` draws its code a step larger,
  where the decoration was dropped.

## 0.4.0

- Breaking: a `RawSpanNode` carries the `decoration` in effect around it,
  which its text does not change, and is equal only to one with the same
  decoration. In ``:++a `x` b``, `x` is two steps larger, as `a` and `b` are.
  Every `InlineNode` has `text` and `decoration`, so a renderer reads them
  without telling the two kinds apart.

## 0.3.0

- Breaking: a line of `|` alone is a `SpacerNode`, space that shares out the
  height left over where the height is set; `||` takes twice the share. It
  stands between a document's blocks, and in a row's cell, where `|^` at
  the start of a line counts too. `\|` writes the line as text.
- Breaking: a row's cells are `CellNode`s, which stack blocks and spacers
  as a document does, where they were `ColumnNode`s. A spacer cuts a cell
  into blocks, each with the cell's alignment; an empty cell holds none.
- Breaking: the line break that ends a decorated line belongs to the
  undecorated run after it, where it was the last character of the
  decorated one. `:!red\nblack` is `"red"` (negative) then `"\nblack"`.
- `normalizeSource` returns the source as the parser reads it, with `\r\n`
  as `\n` and a final line break dropped.
- Every node records the span it was read from in `start` and `end`,
  counted in the source as `normalizeSource` returns it. Positions take no
  part in equality.
- `descendants` returns every node below a node, in the order they were
  written.
- `payloadArgument(payload, name)` reads a `name(<argument>)` payload, the
  shape `image(<source>)` has, from a custom run's text.

## 0.2.0

- Breaking: `~` opens a table only at the start of a line or of a row's
  cell, and closes it only at the start of a line. Elsewhere `~` is text, so
  `10~20` needs no escaping, and `\~` escapes only where a `~` would open or
  close a table.

## 0.1.0

- Initial release.
- Layout: `<` `=` `>` at the start of a line open an aligned block,
  `^...^` at the start of a line writes a row, and `~` wraps a table of
  such rows.
- Decoration: `:`-led clusters for size, tone, emphasis and custom runs.
- Raw regions between `` ` `` fences, inline or as a block.
- `NaturalBlockParser.parse` returns an immutable tree with structural
  equality.
