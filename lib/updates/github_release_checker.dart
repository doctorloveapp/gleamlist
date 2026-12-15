import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

typedef AvailableRelease = ({String installed, String available, Uri page});

final githubLatestRelease = Uri.https(
  'api.github.com',
  '/repos/doctorloveapp/gleamlist/releases/latest',
);

final _stableTag = RegExp(
  r'^(?:GleamlistVer|v)?([0-9]+)\.([0-9]+)\.([0-9]+)$',
  caseSensitive: false,
);

class GitHubReleaseChecker {
  const GitHubReleaseChecker({this.fetch = _fetchLatest});

  final Future<String?> Function(Uri) fetch;

  Future<AvailableRelease?> check({
    required bool enabled,
    required String? installedVersion,
  }) async {
    if (!enabled || installedVersion == null) return null;
    final installed = _version(installedVersion.split('+').first);
    if (installed == null) return null;
    try {
      final body = await fetch(githubLatestRelease);
      if (body == null) return null;
      final release = jsonDecode(body);
      if (release is! Map<String, Object?> ||
          release['draft'] != false ||
          release['prerelease'] != false ||
          release['tag_name'] is! String ||
          release['html_url'] is! String) {
        return null;
      }

      final tag = release['tag_name']! as String;
      final available = _version(tag);
      final page = Uri.tryParse(release['html_url']! as String);
      if (available == null ||
          page == null ||
          !_validPage(page, tag) ||
          _compare(available, installed) <= 0) {
        return null;
      }
      return (
        installed: installed.join('.'),
        available: available.join('.'),
        page: page,
      );
    } on Exception {
      return null;
    }
  }
}

List<int>? _version(String value) {
  final match = _stableTag.firstMatch(value);
  if (match == null || match.end != value.length) return null;
  final numbers = [
    for (var index = 1; index <= 3; index++) int.tryParse(match.group(index)!),
  ];
  return numbers.contains(null) ? null : numbers.cast<int>();
}

int _compare(List<int> first, List<int> second) {
  for (var index = 0; index < first.length; index++) {
    final difference = first[index].compareTo(second[index]);
    if (difference != 0) return difference;
  }
  return 0;
}

bool _validPage(Uri page, String tag) {
  final segments = page.pathSegments;
  return page.scheme == 'https' &&
      page.host == 'github.com' &&
      !page.hasPort &&
      page.userInfo.isEmpty &&
      !page.hasQuery &&
      !page.hasFragment &&
      segments.length == 5 &&
      segments[0] == 'doctorloveapp' &&
      segments[1] == 'gleamlist' &&
      segments[2] == 'releases' &&
      segments[3] == 'tag' &&
      segments[4] == tag;
}

Future<String?> _fetchLatest(Uri uri) async {
  const timeout = Duration(seconds: 5);
  final client = HttpClient()..connectionTimeout = timeout;
  try {
    return await _readResponse(client, uri).timeout(timeout);
  } finally {
    client.close(force: true);
  }
}

Future<String?> _readResponse(HttpClient client, Uri uri) async {
  final request = await client.getUrl(uri);
  request.followRedirects = false;
  request.headers
    ..set(HttpHeaders.acceptHeader, 'application/vnd.github+json')
    ..set(HttpHeaders.userAgentHeader, 'Gleamlist');
  final response = await request.close();
  if (response.statusCode != HttpStatus.ok) return null;

  final bytes = BytesBuilder(copy: false);
  await for (final chunk in response) {
    if (bytes.length + chunk.length > 1024 * 1024) return null;
    bytes.add(chunk);
  }
  return utf8.decode(bytes.takeBytes());
}
