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
/// trimmed; none for an argument with nothing in it. An argument that is
/// prose with commas in it is the caller's to use whole:
///
/// ```dart
/// splitArguments('a.png, 0.5') // ['a.png', '0.5']
/// splitArguments('a.png') // ['a.png']
/// splitArguments(' ') // []
/// ```
List<String> splitArguments(String argument) => argument.trim().isEmpty
    ? const []
    : [for (final part in argument.split(',')) part.trim()];
