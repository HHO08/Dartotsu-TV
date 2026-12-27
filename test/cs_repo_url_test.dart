import 'package:dartotsu/Screen/Extension/CsRepoUrl.dart';
import 'package:flutter_test/flutter_test.dart';

const _official =
    'https://raw.githubusercontent.com/recloudstream/extensions/master/repo.json';
const _mega =
    'https://raw.githubusercontent.com/self-similarity/MegaRepo/builds/repo.json';

void main() {
  group('extractCode', () {
    test('bare and ! codes', () {
      expect(CsRepoUrl.extractCode('megarepo'), 'megarepo');
      expect(CsRepoUrl.extractCode('!somecode'), '!somecode');
      expect(CsRepoUrl.extractCode('0094'), '0094');
      expect(CsRepoUrl.extractCode('  cspr  '), 'cspr');
    });

    test('pasted shortener links', () {
      expect(CsRepoUrl.extractCode('https://cutt.ly/megarepo'), 'megarepo');
      expect(CsRepoUrl.extractCode('cutt.ly/megarepo'), null);
      expect(CsRepoUrl.extractCode('https://py.md/abc123'), '!abc123');
    });

    test('coded install links', () {
      expect(CsRepoUrl.extractCode('cloudstreamrepo://megarepo'), 'megarepo');
      expect(CsRepoUrl.extractCode('https://cs.repo/megarepo'), 'megarepo');
    });

    test('ordinary URLs and garbage are not codes', () {
      expect(
        CsRepoUrl.extractCode(
          'https://raw.githubusercontent.com/x/y/master/repo.json',
        ),
        isNull,
      );
      expect(CsRepoUrl.extractCode('not a code!'), isNull);
      expect(CsRepoUrl.extractCode(''), isNull);
      expect(
        CsRepoUrl.extractCode('cloudstreamrepo://raw.githubusercontent.com/x/y.json'),
        isNull,
      );
    });
  });

  group('knownRepoFor (offline fast path)', () {
    test('well-known codes', () {
      expect(CsRepoUrl.knownRepoFor('cspr'), _official);
      expect(CsRepoUrl.knownRepoFor('0094'), _official);
      expect(CsRepoUrl.knownRepoFor('megarepo'), _mega);
      expect(CsRepoUrl.knownRepoFor('3737'), _mega);
      expect(CsRepoUrl.knownRepoFor('!megarepo'), _mega);
      expect(CsRepoUrl.knownRepoFor('unknowncode'), isNull);
    });
  });

  group('shortenerUri', () {
    test('cutt.ly by default, py.md for !code', () {
      expect(
        CsRepoUrl.shortenerUri('megarepo').toString(),
        'https://cutt.ly/megarepo',
      );
      expect(
        CsRepoUrl.shortenerUri('!abc').toString(),
        'https://py.md/abc',
      );
      expect(
        CsRepoUrl.shortenerUri('https://cutt.ly/megarepo').toString(),
        'https://cutt.ly/megarepo',
      );
      expect(
        CsRepoUrl.shortenerUri('https://example.com/repo.json'),
        isNull,
      );
    });
  });

  group('normalizeRepoUrl', () {
    test('cloudstreamrepo:// wrapper is stripped to https', () {
      expect(
        CsRepoUrl.normalizeRepoUrl(
          'cloudstreamrepo://raw.githubusercontent.com/x/y/master/repo.json',
        ),
        'https://raw.githubusercontent.com/x/y/master/repo.json',
      );
    });

    test('cs.repo path wrapper is stripped to https', () {
      expect(
        CsRepoUrl.normalizeRepoUrl(
          'https://cs.repo/raw.githubusercontent.com/x/y/repo.json',
        ),
        'https://raw.githubusercontent.com/x/y/repo.json',
      );
    });

    test('plain URLs and quoted pastes pass through trimmed', () {
      expect(
        CsRepoUrl.normalizeRepoUrl('  https://example.com/repo.json  '),
        'https://example.com/repo.json',
      );
      expect(
        CsRepoUrl.normalizeRepoUrl('"https://example.com/repo.json"'),
        'https://example.com/repo.json',
      );
    });
  });

  group('resolve (offline paths; no network needed)', () {
    test('known codes resolve instantly', () async {
      expect(await CsRepoUrl.resolve('megarepo'), _mega);
      expect(await CsRepoUrl.resolve('0094'), _official);
      expect(await CsRepoUrl.resolve('cspr'), _official);
    });

    test('coded links to known codes resolve', () async {
      expect(
        await CsRepoUrl.resolve('cloudstreamrepo://megarepo'),
        _mega,
      );
      expect(await CsRepoUrl.resolve('https://cs.repo/3737'), _mega);
      expect(await CsRepoUrl.resolve('https://cutt.ly/megarepo'), _mega);
    });

    test('full URLs pass through', () async {
      expect(
        await CsRepoUrl.resolve('https://example.com/repo.json'),
        'https://example.com/repo.json',
      );
      expect(
        await CsRepoUrl.resolve(
          'cloudstreamrepo://raw.githubusercontent.com/x/y/repo.json',
        ),
        'https://raw.githubusercontent.com/x/y/repo.json',
      );
    });

    test('empty input resolves to null', () async {
      expect(await CsRepoUrl.resolve('   '), isNull);
    });
  });
}
