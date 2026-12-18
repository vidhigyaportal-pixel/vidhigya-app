import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'mock_database.dart';
import 'mock_seed_data.dart';
import 'mock_server_logic.dart';

/// An [http.Client] that answers every Supabase request (PostgREST, RPC,
/// GoTrue auth, edge functions and storage) from the in-memory development
/// backend. Nothing leaves the device.
///
/// Passed to `Supabase.initialize(httpClient: ...)` in development mode, so
/// all existing repositories, providers and screens keep their real query
/// code and simply receive mock data.
class MockSupabaseHttpClient extends http.BaseClient {
  MockSupabaseHttpClient({MockDatabase? database})
    : db = database ?? MockDatabase(MockSeedData.build()) {
    logic = MockServerLogic(db);
    // Seeded submitted attempts are graded exactly like new submissions.
    for (final attempt in db.table('test_attempts')) {
      if (attempt['status'] == 'submitted') logic.gradeAttempt(attempt);
    }
  }

  /// Base URL Supabase is initialised with in development mode. It is never
  /// resolved or contacted.
  static const baseUrl = 'https://vidhigya-dev.mock';

  /// Simulated network latency so loading states remain visible.
  static const latency = Duration(milliseconds: 350);

  final MockDatabase db;
  late final MockServerLogic logic;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final bodyBytes = await request.finalize().toBytes();
    await Future<void>.delayed(latency);

    final path = request.url.path;
    late _Reply reply;
    try {
      if (path.startsWith('/rest/v1/rpc/')) {
        reply = _rpc(path.substring('/rest/v1/rpc/'.length), bodyBytes);
      } else if (path.startsWith('/rest/v1/')) {
        reply = _rest(request, path.substring('/rest/v1/'.length), bodyBytes);
      } else if (path.startsWith('/auth/v1/')) {
        reply = _auth(request, path.substring('/auth/v1/'.length));
      } else if (path.startsWith('/functions/v1/')) {
        final result = logic.invokeFunction(
          path.substring('/functions/v1/'.length),
          _jsonMap(bodyBytes),
        );
        reply = _Reply(result.status, result.body);
      } else if (path.startsWith('/storage/v1/')) {
        reply = _storage(request, path.substring('/storage/v1/'.length));
      } else {
        reply = _Reply(404, {'message': 'Unknown mock endpoint $path'});
      }
    } on MockDbConflict catch (e) {
      reply = _Reply(409, {
        'code': '23505',
        'message': e.toString(),
        'details': null,
        'hint': null,
      });
    } catch (e, st) {
      debugPrint('[MockBackend] ${request.method} $path failed: $e\n$st');
      reply = _Reply(500, {'message': 'Mock backend error: $e'});
    }

    if (kDebugMode) {
      debugPrint('[MockBackend] ${request.method} $path → ${reply.status}');
    }

    final bytes = reply.body == null || request.method == 'HEAD'
        ? <int>[]
        : utf8.encode(jsonEncode(reply.body));
    return http.StreamedResponse(
      Stream.value(bytes),
      reply.status,
      contentLength: bytes.length,
      request: request,
      headers: {
        'content-type': 'application/json; charset=utf-8',
        ...reply.headers,
      },
    );
  }

  // ── PostgREST ────────────────────────────────────────────────────────────

  _Reply _rest(http.BaseRequest request, String table, List<int> bodyBytes) {
    final params = request.url.queryParametersAll;
    final prefer = request.headers['Prefer'] ?? '';
    final accept = request.headers['Accept'] ?? '';
    final wantsObject = accept.contains('vnd.pgrst.object+json');
    final returnRepresentation = prefer.contains('return=representation');
    final select = params['select']?.first ?? '*';

    List<Map<String, dynamic>> rows;
    var status = 200;
    switch (request.method) {
      case 'GET':
      case 'HEAD':
        rows = db.select(table, params);
      case 'POST':
        final body = jsonDecode(utf8.decode(bodyBytes));
        rows = db.insert(
          table,
          body as Object,
          onConflict: params['on_conflict']?.first,
          merge: prefer.contains('resolution=merge-duplicates'),
          ignoreDuplicates: prefer.contains('resolution=ignore-duplicates'),
        );
        status = 201;
        if (!returnRepresentation) return _Reply(status, null);
        rows = db.project(table, rows, select);
      case 'PATCH':
        rows = db.update(table, _jsonMap(bodyBytes), params);
        if (!returnRepresentation) return const _Reply(204, null);
        rows = db.project(table, rows, select);
      case 'DELETE':
        rows = db.delete(table, params);
        if (!returnRepresentation) return const _Reply(204, null);
        rows = db.project(table, rows, select);
      default:
        return _Reply(405, {'message': 'Method not allowed'});
    }

    final headers = <String, String>{};
    if (prefer.contains('count=')) {
      headers['content-range'] = rows.isEmpty
          ? '*/0'
          : '0-${rows.length - 1}/${rows.length}';
    }

    if (wantsObject) {
      if (rows.length != 1) {
        return _Reply(406, {
          'code': 'PGRST116',
          'details':
              'Results contain ${rows.length} rows, '
              'application/vnd.pgrst.object+json requires 1 row',
          'hint': null,
          'message': 'JSON object requested, multiple (or no) rows returned',
        });
      }
      return _Reply(status, rows.first, headers);
    }
    return _Reply(status, rows, headers);
  }

  _Reply _rpc(String name, List<int> bodyBytes) {
    final result = logic.rpc(name, _jsonMap(bodyBytes));
    if (result.status >= 400) {
      final msg = (result.body as Map?)?['message'] ?? 'RPC failed';
      return _Reply(result.status, {
        'code': 'P0001',
        'message': msg,
        'details': null,
        'hint': null,
      });
    }
    return _Reply(200, result.body);
  }

  // ── GoTrue ───────────────────────────────────────────────────────────────

  _Reply _auth(http.BaseRequest request, String endpoint) {
    final grantType = request.url.queryParameters['grant_type'];
    switch (endpoint) {
      case 'token':
        if (grantType == 'refresh_token') {
          return _Reply(200, logic.sessionJson());
        }
        return _authError(
          'Email sign-in is disabled in development mode. '
          'Use mobile OTP login.',
        );
      case 'user':
        return _Reply(200, logic.userJson());
      case 'logout':
        return const _Reply(204, null);
      case 'otp':
      case 'signup':
      case 'verify':
      case 'recover':
      case 'resend':
        return _authError(
          'Email sign-in is disabled in development mode. '
          'Use mobile OTP login.',
        );
      default:
        return _Reply(404, {'message': 'Auth endpoint $endpoint not mocked'});
    }
  }

  static _Reply _authError(String message) => _Reply(400, {
    'code': 400,
    'error_code': 'dev_mode',
    'msg': message,
    'message': message,
  });

  // ── Storage ──────────────────────────────────────────────────────────────

  _Reply _storage(http.BaseRequest request, String endpoint) {
    // object/sign/<bucket>/<path>  → signed URL
    if (endpoint.startsWith('object/sign/')) {
      return _Reply(200, {'signedURL': '/$endpoint?token=dev-mode'});
    }
    // object/<bucket>/<path>       → upload
    if (endpoint.startsWith('object/') && request.method != 'GET') {
      return _Reply(200, {
        'Key': endpoint.substring('object/'.length),
        'Id': db.newId(),
      });
    }
    return _Reply(404, {
      'statusCode': '404',
      'error': 'not_found',
      'message': 'Storage is not available in development mode.',
    });
  }

  static Map<String, dynamic> _jsonMap(List<int> bytes) {
    if (bytes.isEmpty) return {};
    final decoded = jsonDecode(utf8.decode(bytes));
    return decoded is Map ? Map<String, dynamic>.from(decoded) : {};
  }
}

class _Reply {
  const _Reply(this.status, this.body, [this.headers = const {}]);
  final int status;
  final Object? body;
  final Map<String, String> headers;
}
