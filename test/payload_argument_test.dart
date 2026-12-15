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

  test('readArguments splits at commas, trims each value and reads names', () {
    const expected =
        <String, ({List<String> positional, Map<String, String> named})?>{
          'a.png': (positional: ['a.png'], named: {}),
          ' 40 ,120 ': (positional: ['40', '120'], named: {}),
          'a,,b': (positional: ['a', '', 'b'], named: {}),
          'a,': (positional: ['a', ''], named: {}),
          '': (positional: [], named: {}),
          ' ': (positional: [], named: {}),
          'a.png, width: 800': (positional: ['a.png'], named: {'width': '800'}),
          'width:  800 , a.png': (
            positional: ['a.png'],
            named: {'width': '800'},
          ),
          'alt: ': (positional: [], named: {'alt': ''}),
          'max_2: x': (positional: [], named: {'max_2': 'x'}),
          'https://example.com/a.png': (
            positional: ['https://example.com/a.png'],
            named: {},
          ),
          'C:/talk/a.png': (positional: ['C:/talk/a.png'], named: {}),
          'width:800': (positional: ['width:800'], named: {}),
          '2x: a': (positional: ['2x: a'], named: {}),
          'ここ: ゆっくり': (positional: ['ここ: ゆっくり'], named: {}),
          'aspect: 16:9': (positional: [], named: {'aspect': '16:9'}),
          'note: a: b': (positional: [], named: {'note': 'a: b'}),
          '"a,b.png", alt: "old, new"': (
            positional: ['a,b.png'],
            named: {'alt': 'old, new'},
          ),
          r'"say \"hi\", C:\talk\\"': (
            positional: [r'say "hi", C:\talk\'],
            named: {},
          ),
          r'"C:\talk\a.png"': (positional: [r'C:\talk\a.png'], named: {}),
          '"", x': (positional: ['', 'x'], named: {}),
          ' "a: b, c" , d': (positional: ['a: b, c', 'd'], named: {}),
          '"a" , b': (positional: ['a', 'b'], named: {}),
          'a "b" c': (positional: ['a "b" c'], named: {}),
          'line-height: 1.2': (positional: [], named: {'line-height': '1.2'}),
          '-x: 1': (positional: ['-x: 1'], named: {}),
          'width : 800': (positional: ['width : 800'], named: {}),
          '\twidth: 8,\t"a,b"\t': (positional: ['a,b'], named: {'width': '8'}),
          'alt: "x",': (positional: [''], named: {'alt': 'x'}),
          '"a" left out, b': null,
          'alt: "open, x': null,
          'width: 800, width: 600': null,
        };

    for (final MapEntry(key: text, value: arguments) in expected.entries) {
      final read = readArguments(text);
      expect(
        [read?.positional, read?.named],
        [arguments?.positional, arguments?.named],
        reason: '"$text"',
      );
    }
  });

  test('readQuoted reads "…", escaping only what would be a symbol', () {
    const expected = <String, ({String text, int end})?>{
      r'"say \"hi\""': (text: 'say "hi"', end: 12),
      r'"C:\talk\a.png"': (text: r'C:\talk\a.png', end: 15),
      r'"C:\talk\\" rest': (text: r'C:\talk\', end: 11),
      '"a, b: c"': (text: 'a, b: c', end: 9),
      '""': (text: '', end: 2),
      '"open': null,
      r'"open\"': null,
      'no quote': null,
    };

    for (final MapEntry(key: source, value: quoted) in expected.entries) {
      expect(readQuoted(source, 0), quoted, reason: source);
    }
  });
}
