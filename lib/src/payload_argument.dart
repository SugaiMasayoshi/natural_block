/// The name and argument of a `name(...)` payload, or the whole payload as
/// the name: `image(a.png)` is `(name: 'image', argument: 'a.png')`.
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

/// The argument of [payload] when it is `name(...)`, or null.
String? payloadArgument(String payload, String name) =>
    switch (payloadParts(payload)) {
      (name: final written, :final argument) when written == name => argument,
      _ => null,
    };

/// The values of [argument] between commas: in order, and `name: value` by
/// name. Null for a repeated name or a `"` that does not end its value.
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

/// The `"…"` string at [start] and the index after it, or null; only `\"`
/// and `\\` are escapes, so `"C:\talk\a.png"` reads as written.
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

/// Skips what `trim` would remove.
int _afterSpaces(String text, int index) {
  var end = index;
  while (end < text.length && text[end].trim().isEmpty) {
    end++;
  }
  return end;
}
