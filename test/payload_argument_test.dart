import 'package:natural_block/natural_block.dart';
import 'package:test/test.dart';

void main() {
  test('payloadParts splits name(...) and leaves anything else whole', () {
    const expected = <String, ({String name, String? argument})>{
      'note(say this)': (name: 'note', argument: 'say this'),
      'note()': (name: 'note', argument: ''),
      'note(a (b) c)': (name: 'note', argument: 'a (b) c'),
      'margin(40, 120)': (name: 'margin', argument: '40, 120'),
      'page': (name: 'page', argument: null),
      'note(say this) ': (name: 'note(say this) ', argument: null),
      'note(unclosed': (name: 'note(unclosed', argument: null),
      'https://example.com': (name: 'https://example.com', argument: null),
    };

    for (final MapEntry(key: text, value: parts) in expected.entries) {
      expect(payloadParts(text), parts, reason: '"$text"');
    }
  });

  test('payloadArgument reads name(...) and declines anything else', () {
    const expected = <String, String?>{
      'note(say this)': 'say this',
      'note()': '',
      'note(a (b) c)': 'a (b) c',
      'note( spaced )': ' spaced ',
      'notes(say this)': null,
      'note(say this) ': null,
      'note(unclosed': null,
      'note': null,
    };

    for (final MapEntry(key: text, value: argument) in expected.entries) {
      expect(payloadArgument(text, 'note'), argument, reason: '"$text"');
    }
  });

  test('splitArguments splits at commas and trims each value', () {
    const expected = <String, List<String>>{
      'a.png, 0.5': ['a.png', '0.5'],
      'a.png': ['a.png'],
      ' 40 ,120 ': ['40', '120'],
      'a,,b': ['a', '', 'b'],
      '': [],
      ' ': [],
    };

    for (final MapEntry(key: text, value: values) in expected.entries) {
      expect(splitArguments(text), values, reason: '"$text"');
    }
  });
}
