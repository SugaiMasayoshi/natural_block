/// A payload's name and the argument between its parentheses, when
/// [payload] is `name(...)`, as `image(<source>)` is; otherwise the whole
/// payload is the name and there is no argument. It reads a custom's payload
/// and a raw block's name alike, so a caller can tell its payloads apart by
/// name alone:
///
/// ```dart
/// switch (payloadParts(span.text)) {
///   case (name: 'note', :final argument?): ...
///   case (name: 'page', argument: null): ...
/// }
/// payloadParts('image(a.png)') // (name: 'image', argument: 'a.png')
/// payloadParts('page') // (name: 'page', argument: null)
/// ```
({String name, String? argument}) payloadParts(String payload) {
  final open = payload.indexOf('(');
  if (open < 0 || !payload.endsWith(')')) {
    return (name: payload, argument: null);
  }
  return (
    name: payload.substring(0, open),
    argument: payload.substring(open + 1, payload.length - 1),
  );
}

/// What is between the parentheses when [payload] is exactly `name(...)`, or
/// null. It reads a custom's payload wherever it is found, in a renderer or
/// in a tree walked before drawing:
///
/// ```dart
/// // @`note(say this slowly)`
/// payloadArgument(span.text, 'note') // 'say this slowly'
/// payloadArgument('page(fade)', 'page') // 'fade'
/// payloadArgument('page', 'page') // null
/// ```
String? payloadArgument(String payload, String name) =>
    switch (payloadParts(payload)) {
      (name: final written, :final argument) when written == name => argument,
      _ => null,
    };

/// The values of an [argument] written with commas between them, each
/// trimmed: those without a name in order, and those written `name: value`
/// by name. A name is a letter or `_`, then letters, digits, `_` and `-`,
/// and the `:` takes a space after it, so `https://` and `C:/` are no names.
/// A value that starts with `"` is read by [readQuoted], so commas in it are
/// part of it. None for an argument with nothing in it. An argument that is
/// prose with commas in it is the caller's to use whole.
///
/// It is null when the argument cannot be read: a name written twice, a `"`
/// left open, or anything but white space between a closing `"` and the next
/// comma. A caller declines such a payload as it declines one it does not
/// know, so its writer sees it as written.
///
/// ```dart
/// readArguments('a.png, width: 800')
/// // (positional: ['a.png'], named: {'width': '800'})
/// readArguments('https://example.com/a.png')
/// // (positional: ['https://example.com/a.png'], named: {})
/// readArguments('alt: "old, new"')
/// // (positional: [], named: {'alt': 'old, new'})
/// readArguments('width: 800, width: 600') // null
/// ```
({List<String> positional, Map<String, String> named})? readArguments(
  String argument,
) {
  final positional = <String>[];
  final named = <String, String>{};
  if (argument.trim().isEmpty) return (positional: positional, named: named);

  var start = 0;
  while (start <= argument.length) {
    var at = _afterSpaces(argument, start);
    final name = _nameAt(argument, at);
    if (name != null) at = _afterSpaces(argument, at + '$name: '.length);

    final String value;
    final int end;
    if (argument.startsWith('"', at)) {
      final quoted = readQuoted(argument, at);
      if (quoted == null) return null;
      value = quoted.text;
      end = _afterSpaces(argument, quoted.end);
      if (end < argument.length && argument[end] != ',') return null;
    } else {
      final comma = argument.indexOf(',', at);
      end = comma < 0 ? argument.length : comma;
      value = argument.substring(at, end).trim();
    }

    if (name == null) {
      positional.add(value);
    } else if (named.containsKey(name)) {
      return null;
    } else {
      named[name] = value;
    }
    start = end + 1;
  }
  return (positional: positional, named: named);
}

/// The text of a string written in [source] at [start] as `"…"`, and where
/// it ends, just after its closing `"`; null when no `"` is there or it is
/// left open. As in text, a backslash escapes only what would be a symbol:
/// `\"` is `"` and `\\` is `\`, and any other `\` stays, so a Windows path
/// is written as it is:
///
/// ```dart
/// readQuoted(r'"say \"hi\""', 0) // (text: 'say "hi"', end: 12)
/// readQuoted(r'"C:\talk\a.png"', 0) // (text: r'C:\talk\a.png', end: 15)
/// readQuoted('"open', 0) // null
/// ```
({String text, int end})? readQuoted(String source, int start) {
  if (!source.startsWith('"', start)) return null;

  final text = StringBuffer();
  var index = start + 1;
  while (index < source.length) {
    if (source[index] == '"') return (text: text.toString(), end: index + 1);
    if (source.startsWith(r'\"', index) || source.startsWith(r'\\', index)) {
      index++;
    }
    text.write(source[index]);
    index++;
  }
  return null;
}

/// The name written at [start] as `name: `, or null: what is before the next
/// `: `, when it is a name.
String? _nameAt(String argument, int start) {
  final colon = argument.indexOf(': ', start);
  if (colon <= start) return null;
  final name = argument.substring(start, colon);
  final isName =
      _nameStarts.contains(name[0]) &&
      name.split('').every(_nameCharacters.contains);
  return isName ? name : null;
}

const _nameStarts = 'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ_';
const _nameCharacters = '${_nameStarts}0123456789-';

/// Where the white space at [index] ends, white space being what `trim`
/// removes, so tabs count as the trimmed values do.
int _afterSpaces(String text, int index) {
  var end = index;
  while (end < text.length && text[end].trim().isEmpty) {
    end++;
  }
  return end;
}
