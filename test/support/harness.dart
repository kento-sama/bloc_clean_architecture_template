import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:starter_app/core/access/permissions.dart';
import 'package:starter_app/core/error/app_failure.dart';
import 'package:starter_app/core/network/api_client.dart';
import 'package:starter_app/core/storage/secure_store.dart';
import 'package:starter_app/features/auth/data/models/session_model.dart';

/// The same as the role "member" in PermissionCatalog.php.
const memberPermissions = [
  Permissions.organizationView,
  Permissions.notesWrite,
];

const ownerPermissions = [
  ...memberPermissions,
  Permissions.organizationUpdate,
  Permissions.membersView,
  Permissions.membersManage,
  Permissions.rolesView,
  Permissions.rolesManage,
  Permissions.notesManage,
];

/// The session context as `GET /me` answers it.
Map<String, dynamic> contextJson({
  String userId = 'user-1',
  String name = 'Ana',
  String role = 'owner',
  List<String> permissions = ownerPermissions,
  bool superAdmin = false,
  String organization = 'Corner Office',
}) => {
  'user': {
    'id': userId,
    'name': name,
    'email': 'ana@example.test',
    'roles': [role],
    'is_superadmin': superAdmin,
  },
  'permissions': permissions,
  'organization': {'id': 'org-1', 'name': organization},
  'session': {'kind': 'central'},
};

SessionModel ownerSession() =>
    SessionModel(token: 'owner', context: contextJson());

SessionModel memberSession() => SessionModel(
  token: 'member',
  context: contextJson(
    userId: 'user-2',
    name: 'Ben',
    role: 'member',
    permissions: memberPermissions,
  ),
);

SessionModel superAdminSession() => SessionModel(
  token: 'super',
  context: contextJson(
    role: 'superadmin',
    permissions: const [],
    superAdmin: true,
  ),
);

Matcher failsWith(String code) =>
    throwsA(isA<AppFailure>().having((failure) => failure.code, 'code', code));

class MemorySecureStore implements SecureStore {
  final values = <String, String>{};

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> write(String key, String? value) async {
    value == null ? values.remove(key) : values[key] = value;
  }
}

typedef Responder = Object? Function(
  String method,
  String path,
  dynamic body,
  Uri uri,
);

/// Throw it from a [Responder] to answer with an error.
class ApiError implements Exception {
  const ApiError(this.status, this.code, [this.message = 'Refused.']);

  final int status;
  final String code;
  final String message;
}

/// Throw it from a [Responder] to act like a lost connection.
class ConnectionLost implements Exception {
  const ConnectionLost();
}

/// Answers HTTP requests in memory.
class FakeApi implements HttpClientAdapter {
  FakeApi(this.respond);

  Responder respond;
  final requests = <String>[];
  Map<String, dynamic> lastHeaders = const {};

  /// Answers like a server for which this app is too old.
  bool updateRequired = false;

  ApiClient client() => ApiClient(
    baseUrl: 'https://api.test',
    dio: Dio()..httpClientAdapter = this,
  );

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final path = options.uri.path.replaceFirst('/api/v1', '');
    requests.add('${options.method} $path');
    lastHeaders = options.headers;
    try {
      // Encode it as a real request does, so unsendable data fails here too.
      final body = jsonDecode(jsonEncode(options.data)) as Object?;
      final answer = respond(options.method, path, body, options.uri);
      return _json(200, {'data': answer});
    } on ApiError catch (error) {
      return _json(error.status, {
        'error': {
          'code': error.code,
          'message': error.message,
          'fields': <String, dynamic>{},
        },
      });
    } on ConnectionLost {
      throw DioException.connectionError(
        requestOptions: options,
        reason: 'Connection lost',
      );
    }
  }

  ResponseBody _json(int status, Object body) => ResponseBody.fromString(
    jsonEncode(body),
    status,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
      if (updateRequired) 'x-app-update-required': ['1'],
    },
  );

  @override
  void close({bool force = false}) {}
}
