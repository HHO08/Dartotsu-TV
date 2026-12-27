import '../../Core/NetworkManager/NetworkManager.dart';
import '../../Core/State/State.dart';

/// Resolves CloudStream repository shortcodes into repository URLs.
///
/// CloudStream's "Repository URL or Shortcode" field accepts more than a
/// plain URL, and TV users in particular cannot realistically type a long
/// `raw.githubusercontent.com/.../repo.json` link with a remote. Supported
/// inputs (mirroring upstream CloudStream `RepositoryManager.parseRepoUrl`):
///
/// - a full `http(s)://` repository URL — passed through untouched;
/// - a bare shortcode such as `megarepo` or a numeric code such as `0094` —
///   resolved through `https://cutt.ly/<code>`;
/// - a `!code` shortcode — resolved through `https://py.md/<code>`;
/// - a pasted shortener link (`https://cutt.ly/<code>`, `https://py.md/<code>`);
/// - a `cloudstreamrepo://<host/path>` install link — the wrapper scheme is
///   stripped and the remainder turned into an `https://` URL (a bare code
///   after the scheme is treated as a shortcode);
/// - an `https://cs.repo/...` install link — the wrapped target (path or
///   `?url=` parameter) is unwrapped the same way.
///
/// A small set of well-known codes is also built in, so the most common
/// repositories install instantly and offline, with no shortener round-trip
/// for the TV remote to wait on. Shortcodes are case-sensitive upstream, so
/// an exact match is tried first and the lower-cased form second.
/// Anything else is returned trimmed; `null` means a shortcode-shaped input
/// that led nowhere (no such alias, or the shortener could not be read).
class CsRepoUrl {
  CsRepoUrl._();

  static final _shortcode = RegExp(r'^!?[A-Za-z0-9_-]+$');

  static const _officialRepo =
      'https://raw.githubusercontent.com/recloudstream/extensions/master/repo.json';
  static const _megaRepo =
      'https://raw.githubusercontent.com/self-similarity/MegaRepo/builds/repo.json';

  /// Well-known shortcodes (CloudStream wiki "List of extensions" /
  /// "Shortcode" pages) that are guaranteed to work without any network
  /// lookup. Every other code still resolves generically via the
  /// shorteners above — this map is a fast path, not an allowlist.
  static const knownRepos = <String, String>{
    'cspr': _officialRepo,
    '0094': _officialRepo,
    'megarepo': _megaRepo,
    '3737': _megaRepo,
  };

  static bool isShortcodeLike(String input) => extractCode(input) != null;

  /// The bare code contained in [input], or null when [input] is not a
  /// shortcode / shortener link / coded install link.
  static String? extractCode(String input) {
    final value = input.trim();
    if (value.isEmpty) return null;
    if (_shortcode.hasMatch(value)) return value;

    const csScheme = 'cloudstreamrepo://';
    if (value.toLowerCase().startsWith(csScheme)) {
      final rest = value.substring(csScheme.length).trim();
      return _shortcode.hasMatch(rest) ? rest : null;
    }

    final uri = Uri.tryParse(value);
    if (uri == null || !uri.hasAuthority) return null;
    final host = uri.host.toLowerCase();
    final segments = uri.pathSegments.where((s) => s.isNotEmpty).toList();
    if (segments.isEmpty) return null;
    if (host == 'cutt.ly') return segments.first;
    if (host == 'py.md') {
      final segment = segments.first;
      return segment.startsWith('!') ? segment : '!$segment';
    }
    if (host == 'cs.repo' &&
        segments.length == 1 &&
        _shortcode.hasMatch(segments.first)) {
      return segments.first;
    }
    return null;
  }

  /// Built-in repository URL for [code], if it is a known one.
  static String? knownRepoFor(String code) {
    var key = code.trim();
    if (key.startsWith('!')) key = key.substring(1);
    return knownRepos[key] ?? knownRepos[key.toLowerCase()];
  }

  static Uri? shortenerUri(String input) {
    final code = extractCode(input);
    if (code == null) return null;
    return code.startsWith('!')
        ? Uri.https('py.md', '/${code.substring(1)}')
        : Uri.https('cutt.ly', '/$code');
  }

  /// Pure wrapper-stripping: `cloudstreamrepo://` and `cs.repo` links become
  /// plain `https://` repository URLs. Bare codes are left as-is for
  /// [resolve] to look up, and ordinary URLs pass through trimmed.
  static String normalizeRepoUrl(String input) {
    var value = input.trim();
    if (value.length >= 2 &&
        ((value.startsWith('"') && value.endsWith('"')) ||
            (value.startsWith("'") && value.endsWith("'")))) {
      value = value.substring(1, value.length - 1).trim();
    }

    const csScheme = 'cloudstreamrepo://';
    if (value.toLowerCase().startsWith(csScheme)) {
      return _unwrap(value.substring(csScheme.length).trim());
    }

    final uri = Uri.tryParse(value);
    if (uri != null &&
        uri.hasAuthority &&
        uri.host.toLowerCase() == 'cs.repo') {
      final fromQuery = uri.queryParameters['url'] ??
          uri.queryParameters['u'] ??
          uri.queryParameters['address'] ??
          uri.queryParameters['repo'];
      if (fromQuery != null && fromQuery.isNotEmpty) {
        return normalizeRepoUrl(fromQuery);
      }
      final rest = uri.pathSegments.where((s) => s.isNotEmpty).join('/');
      if (rest.isNotEmpty) return _unwrap(rest);
    }
    return value;
  }

  static String _unwrap(String rest) {
    if (rest.isEmpty) return rest;
    final lower = rest.toLowerCase();
    if (lower.startsWith('https://') || lower.startsWith('http://')) {
      return rest;
    }
    if (_shortcode.hasMatch(rest)) return rest;
    return 'https://$rest';
  }

  /// Anything that is not a shortcode comes back as a (normalised) URL;
  /// null when a shortcode leads nowhere.
  static Future<String?> resolve(String input) => _resolve(input, 0);

  static Future<String?> _resolve(String input, int depth) async {
    if (depth > 3) return null;
    final value = input.trim();
    if (value.isEmpty) return null;

    final code = extractCode(value);
    if (code == null) {
      final normalized = normalizeRepoUrl(value);
      final nested = extractCode(normalized);
      if (nested != null && nested != value) {
        return _resolve(nested, depth + 1);
      }
      return normalized;
    }

    final known = knownRepoFor(code);
    if (known != null) return known;

    final start = shortenerUri(code);
    if (start == null) return null;
    var current = start;
    try {
      for (var hop = 0; hop < 5; hop++) {
        final next = await find<NetworkManager>().redirectTarget(
          current.toString(),
        );
        if (next == null) break;
        final resolved = current.resolve(next);
        if (resolved.host.toLowerCase() != start.host.toLowerCase()) {
          // A shortener may point at another wrapper link; one more
          // unwrapping pass (depth-capped) handles that.
          final normalized = normalizeRepoUrl(resolved.toString());
          final nested = extractCode(normalized);
          if (nested != null) return _resolve(nested, depth + 1);
          final parsed = Uri.tryParse(normalized);
          if (parsed == null ||
              !parsed.hasAuthority ||
              parsed.host.isEmpty ||
              !(parsed.scheme == 'http' || parsed.scheme == 'https')) {
            return null;
          }
          return normalized;
        }
        current = resolved;
      }
    } catch (_) {
      return null;
    }
    return null;
  }
}
