import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:gleamlist/updates/github_release_checker.dart';

void main() {
  test('disabled checks make no request', () async {
    var requests = 0;
    final checker = GitHubReleaseChecker(
      fetch: (_) async {
        requests++;
        return _release('GleamlistVer9.0.0');
      },
    );
    expect(
      await checker.check(enabled: false, installedVersion: '1.1.2'),
      isNull,
    );
    expect(requests, 0);
  });

  test(
    'only newer numeric versions are returned with the specific release page',
    () async {
      const tag = 'GleamlistVer1.10.0';
      final checker = GitHubReleaseChecker(
        fetch: (uri) async {
          expect(
            uri.toString(),
            'https://api.github.com/repos/doctorloveapp/gleamlist/releases/latest',
          );
          return _release(tag);
        },
      );
      expect(
        await checker.check(enabled: true, installedVersion: '1.10.0+10'),
        isNull,
      );
      expect(
        await checker.check(enabled: true, installedVersion: '1.11.0'),
        isNull,
      );
      expect(await checker.check(enabled: true, installedVersion: '1.9.0'), (
        installed: '1.9.0',
        available: '1.10.0',
        page: Uri.parse(
          'https://github.com/doctorloveapp/gleamlist/releases/tag/$tag',
        ),
      ));
    },
  );

  test(
    'prereleases, drafts, invalid tags and untrusted links are ignored',
    () async {
      const tag = 'v3.0.0';
      final responses = [
        _release(tag, prerelease: true),
        _release(tag, draft: true),
        _release('GleamlistVer3.0.0-rc.1'),
        _release('not-a-version'),
        _release(
          tag,
          url: 'https://github.com/another/gleamlist/releases/tag/$tag',
        ),
        _release(
          tag,
          url: 'https://github.com/doctorloveapp/gleamlist/releases',
        ),
        _release(
          tag,
          url:
              'https://github.com/doctorloveapp/gleamlist/releases/download/$tag/app.apk',
        ),
        _release(
          tag,
          url: 'https://github.com/doctorloveapp/gleamlist/releases/tag/v3.0.1',
        ),
        _release(
          tag,
          url:
              'https://github.com@elsewhere.example/doctorloveapp/gleamlist/releases/tag/$tag',
        ),
        _release(
          tag,
          url: 'http://github.com/doctorloveapp/gleamlist/releases/tag/$tag',
        ),
        '<!doctype html>',
      ];
      for (final body in responses) {
        final checker = GitHubReleaseChecker(fetch: (_) async => body);
        expect(
          await checker.check(enabled: true, installedVersion: '1.1.2'),
          isNull,
        );
      }
    },
  );

  test('missing network and non-success responses are silent', () async {
    for (final fetch in <Future<String?> Function(Uri)>[
      (_) async => throw const SocketException('offline'),
      (_) async => null,
    ]) {
      expect(
        await GitHubReleaseChecker(
          fetch: fetch,
        ).check(enabled: true, installedVersion: '1.1.2'),
        isNull,
      );
    }
  });
}

String _release(
  String tag, {
  String? url,
  bool draft = false,
  bool prerelease = false,
}) => jsonEncode({
  'tag_name': tag,
  'html_url':
      url ?? 'https://github.com/doctorloveapp/gleamlist/releases/tag/$tag',
  'draft': draft,
  'prerelease': prerelease,
});
