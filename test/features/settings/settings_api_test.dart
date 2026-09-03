import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexus_library/src/core/domain/media_type.dart';
import 'package:nexus_library/src/core/network/api_failure.dart';
import 'package:nexus_library/src/features/settings/data/settings_api.dart';
import 'package:nexus_library/src/features/settings/domain/module_preferences.dart';
import 'package:nexus_library/src/features/settings/domain/profile_update.dart';

const Map<String, dynamic> _user = <String, dynamic>{
  'id': 1,
  'email': 'reader@example.com',
  'username': 'reader',
};

class _Server implements HttpClientAdapter {
  _Server(this._respond);

  final ResponseBody Function(RequestOptions options) _respond;

  final List<RequestOptions> seen = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    seen.add(options);
    return _respond(options);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody _json(dynamic body, {int status = 200}) => ResponseBody.fromString(
  jsonEncode(body),
  status,
  headers: <String, List<String>>{
    Headers.contentTypeHeader: <String>[Headers.jsonContentType],
  },
);

({SettingsApi api, _Server server}) _build(
  ResponseBody Function(RequestOptions options) respond,
) {
  final server = _Server(respond);
  final dio = Dio(BaseOptions(baseUrl: 'https://example.test/api/v1'))
    ..httpClientAdapter = server;
  return (api: SettingsApi(dio), server: server);
}

void main() {
  group('profile', () {
    test('sends only what the reader changed', () async {
      final built = _build((_) => _json(_user));

      final updated = await built.api.updateProfile(
        const ProfileUpdate(username: 'newname'),
      );

      final sent = built.server.seen.single;
      expect(sent.method, 'PATCH');
      expect(sent.path, '/settings/account');
      expect(sent.data, <String, dynamic>{'username': 'newname'});
      expect(updated.username, 'reader');
    });

    test('reports a rejected username with the message the server wrote', () async {
      final built = _build(
        (_) => _json(<String, dynamic>{
          'message': 'Please check the highlighted fields.',
          'fieldErrors': <String, dynamic>{
            'username': 'may only contain letters, numbers, underscores and hyphens',
          },
        }, status: 400),
      );

      await expectLater(
        built.api.updateProfile(const ProfileUpdate(username: 'no spaces!')),
        throwsA(
          isA<ServerFailure>().having(
            (e) => e.fieldErrors['username'],
            'username error',
            contains('underscores'),
          ),
        ),
      );
    });
  });

  group('password change', () {
    test('identifies itself as a native client, or the session would be lost', () async {
      final built = _build(
        (_) => _json(<String, dynamic>{
          'accessToken': 'access-2',
          'refreshToken': 'refresh-2',
          'user': _user,
        }),
      );

      final session = await built.api.changePassword(
        currentPassword: 'old-one-here',
        newPassword: 'a-longer-new-one',
      );

      final sent = built.server.seen.single;
      expect(sent.path, '/settings/account/password');
      expect(sent.data, <String, dynamic>{
        'currentPassword': 'old-one-here',
        'newPassword': 'a-longer-new-one',
        'client': 'NATIVE',
      });
      expect(session.refreshToken, 'refresh-2');
    });

    test('refuses a browser session rather than carrying a null inward', () async {
      final built = _build(
        (_) => _json(<String, dynamic>{'accessToken': 'access-2', 'user': _user}),
      );

      await expectLater(
        built.api.changePassword(currentPassword: 'old', newPassword: 'new-and-longer'),
        throwsA(
          isA<MalformedResponseFailure>().having(
            (e) => e.message,
            'message',
            contains('browser session'),
          ),
        ),
      );
    });
  });

  group('account', () {
    test('sends the password again when deleting, and expects no body back', () async {
      final built = _build((_) => ResponseBody.fromString('', 204));

      await built.api.deleteAccount('correct-horse');

      final sent = built.server.seen.single;
      expect(sent.method, 'DELETE');
      expect(sent.path, '/settings/account');
      expect(sent.data, <String, dynamic>{'password': 'correct-horse'});
    });

    test('hands the export back untyped, since it is not this app data to shape', () async {
      final built = _build(
        (_) => _json(<String, dynamic>{
          'exportedAt': '2026-09-03',
          'entries': <dynamic>[],
        }),
      );

      final data = await built.api.exportAccount();

      expect(built.server.seen.single.path, '/settings/account/export');
      expect(data['exportedAt'], '2026-09-03');
    });
  });

  group('modules and rows', () {
    test('reads which modules are switched off', () async {
      final built = _build(
        (_) => _json(<String, dynamic>{
          'disabled': <String>['MANGA', 'BOOK'],
        }),
      );

      final preferences = await built.api.modules();

      expect(preferences.disabled, <MediaType>[MediaType.manga, MediaType.book]);
      expect(preferences.isEnabled(MediaType.game), isTrue);
      expect(preferences.isEnabled(MediaType.book), isFalse);
    });

    test('replaces the whole set rather than toggling one', () async {
      final built = _build(
        (_) => _json(<String, dynamic>{
          'disabled': <String>['MANGA'],
        }),
      );

      await built.api.replaceModules(
        const ModulePreferences(disabled: <MediaType>[MediaType.manga]),
      );

      final sent = built.server.seen.single;
      expect(sent.method, 'PUT');
      expect(sent.data, <String, dynamic>{
        'disabled': <String>['MANGA'],
      });
    });

    test('reads the favourite row order and its pairs', () async {
      final built = _build(
        (_) => _json(<String, dynamic>{
          'order': <String>['ANIME', 'GAME'],
          'paired': <String>['GAME'],
        }),
      );

      final rows = await built.api.favouriteRows();

      expect(rows.order, <MediaType>[MediaType.anime, MediaType.game]);
      expect(rows.paired, <MediaType>[MediaType.game]);
    });

    test('accepts an arrangement the reader has never touched', () async {
      final built = _build((_) => _json(<String, dynamic>{}));

      final rows = await built.api.favouriteRows();

      expect(rows.order, isEmpty);
      expect(rows.paired, isEmpty);
    });
  });
}
