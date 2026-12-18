import 'dart:math';

/// A tiny in-memory, PostgREST-flavoured table store used by the development
/// mock backend.
///
/// It understands the subset of PostgREST the app uses: column projection,
/// embedded resources (`table(...)`, `table!hint(...)`, `!inner`), the
/// `eq/neq/gt/gte/lt/lte/like/ilike/is/in` operators, `not.` negation, `or=()`
/// groups, ordering, limit/offset, and insert/upsert/update/delete.
class MockDatabase {
  MockDatabase(Map<String, List<Map<String, dynamic>>> seed)
    : _tables = {
        for (final e in seed.entries)
          e.key: [for (final row in e.value) _deepCopyMap(row)],
      };

  final Map<String, List<Map<String, dynamic>>> _tables;
  final _random = Random();

  /// Composite unique keys enforced on plain inserts (mirrors DB constraints
  /// the app relies on, e.g. "already enrolled" → 23505).
  static const _uniqueKeys = <String, List<String>>{
    'enrollments': ['user_id', 'course_id'],
  };

  List<Map<String, dynamic>> table(String name) =>
      _tables.putIfAbsent(name, () => []);

  Map<String, dynamic>? findById(String tableName, Object? id) {
    if (id == null) return null;
    for (final row in table(tableName)) {
      if (row['id']?.toString() == id.toString()) return row;
    }
    return null;
  }

  String newId() {
    String hex(int n) => List.generate(
      n,
      (_) => _random.nextInt(16).toRadixString(16),
    ).join();
    return '${hex(8)}-${hex(4)}-4${hex(3)}-a${hex(3)}-${hex(12)}';
  }

  // ── Reads ────────────────────────────────────────────────────────────────

  List<Map<String, dynamic>> select(
    String tableName,
    Map<String, List<String>> params,
  ) {
    var rows = table(tableName).where((r) => _matches(r, params)).toList();
    rows = _order(rows, params['order']?.first);

    final offset = int.tryParse(params['offset']?.first ?? '') ?? 0;
    final limit = int.tryParse(params['limit']?.first ?? '');
    if (offset > 0) rows = rows.skip(offset).toList();
    if (limit != null) rows = rows.take(limit).toList();

    return project(tableName, rows, params['select']?.first ?? '*');
  }

  /// Applies a PostgREST `select=` list (projection + embedded resources).
  List<Map<String, dynamic>> project(
    String tableName,
    List<Map<String, dynamic>> rows,
    String select,
  ) {
    final items = _splitTopLevel(select);
    final out = <Map<String, dynamic>>[];
    for (final row in rows) {
      final projected = _projectRow(tableName, row, items);
      if (projected != null) out.add(projected);
    }
    return out;
  }

  Map<String, dynamic>? _projectRow(
    String tableName,
    Map<String, dynamic> row,
    List<String> items,
  ) {
    final result = <String, dynamic>{};
    if (items.isEmpty) return _deepCopyMap(row);

    for (final raw in items) {
      final item = raw.trim();
      if (item.isEmpty) continue;
      if (item == '*') {
        result.addAll(_deepCopyMap(row));
        continue;
      }
      final paren = item.indexOf('(');
      if (paren == -1) {
        // plain column, optionally aliased and/or cast
        var name = item.split('::').first;
        var alias = name;
        final colon = name.indexOf(':');
        if (colon != -1) {
          alias = name.substring(0, colon);
          name = name.substring(colon + 1);
        }
        result[alias] = _deepCopy(row[name]);
        continue;
      }

      // embedded resource: [alias:]table[!hint](inner)
      var head = item.substring(0, paren);
      final inner = item.substring(paren + 1, item.lastIndexOf(')'));
      String? alias;
      final colon = head.indexOf(':');
      if (colon != -1) {
        alias = head.substring(0, colon);
        head = head.substring(colon + 1);
      }
      final parts = head.split('!');
      final relTable = parts.first;
      final hints = parts.skip(1).toList();
      final isInner = hints.contains('inner');
      final fkHint = hints.firstWhere(
        (h) => h.endsWith('_fkey'),
        orElse: () => '',
      );

      final embedded = _resolveEmbed(
        tableName,
        row,
        relTable,
        fkHint,
        _splitTopLevel(inner),
      );
      if (isInner &&
          (embedded == null || (embedded is List && embedded.isEmpty))) {
        return null;
      }
      result[alias ?? relTable] = embedded;
    }
    return result;
  }

  Object? _resolveEmbed(
    String parentTable,
    Map<String, dynamic> parent,
    String relTable,
    String fkHint,
    List<String> innerItems,
  ) {
    String? fkColumn;
    if (fkHint.isNotEmpty) {
      var c = fkHint.substring(0, fkHint.length - '_fkey'.length);
      if (c.startsWith('${parentTable}_')) {
        c = c.substring(parentTable.length + 1);
      }
      fkColumn = c;
    } else {
      final singular = _singular(relTable);
      if (parent.containsKey('${singular}_id')) {
        fkColumn = '${singular}_id';
      } else {
        for (final key in parent.keys) {
          if (key.endsWith('_id') &&
              singular.endsWith(key.substring(0, key.length - 3))) {
            fkColumn = key;
            break;
          }
        }
      }
    }

    if (fkColumn != null && parent.containsKey(fkColumn)) {
      // many-to-one → single object (or null)
      final target = findById(relTable, parent[fkColumn]);
      if (target == null) return null;
      return _projectRow(relTable, target, innerItems);
    }

    // one-to-many → list of children pointing back at the parent
    final backRef = '${_singular(parentTable)}_id';
    final children = table(relTable)
        .where((r) => r[backRef]?.toString() == parent['id']?.toString())
        .map((r) => _projectRow(relTable, r, innerItems))
        .whereType<Map<String, dynamic>>()
        .toList();
    return children;
  }

  // ── Writes ───────────────────────────────────────────────────────────────

  /// Returns the written rows, or throws [MockDbConflict] on a unique-key clash.
  List<Map<String, dynamic>> insert(
    String tableName,
    Object body, {
    String? onConflict,
    bool merge = false,
    bool ignoreDuplicates = false,
  }) {
    final incoming = body is List
        ? body.map((e) => Map<String, dynamic>.from(e as Map)).toList()
        : [Map<String, dynamic>.from(body as Map)];
    final isUpsert = merge || ignoreDuplicates;
    final conflictCols = onConflict != null
        ? onConflict.split(',').map((c) => c.trim()).toList()
        : (_uniqueKeys[tableName] ?? const ['id']);

    final written = <Map<String, dynamic>>[];
    for (final values in incoming) {
      final existing = table(tableName).where((r) {
        return conflictCols.every(
          (c) =>
              values.containsKey(c) &&
              r[c]?.toString() == values[c]?.toString(),
        );
      }).firstOrNull;

      if (existing != null) {
        if (!isUpsert) throw MockDbConflict(tableName, conflictCols);
        if (ignoreDuplicates) continue;
        existing.addAll(_deepCopyMap(values));
        existing['updated_at'] = DateTime.now().toUtc().toIso8601String();
        written.add(existing);
        continue;
      }

      final now = DateTime.now().toUtc().toIso8601String();
      final row = <String, dynamic>{
        'id': newId(),
        'created_at': now,
        'updated_at': now,
        ..._deepCopyMap(values),
      };
      table(tableName).add(row);
      written.add(row);
    }
    return written;
  }

  List<Map<String, dynamic>> update(
    String tableName,
    Map<String, dynamic> values,
    Map<String, List<String>> params,
  ) {
    final rows = table(tableName).where((r) => _matches(r, params)).toList();
    for (final row in rows) {
      row.addAll(_deepCopyMap(values));
      row['updated_at'] = DateTime.now().toUtc().toIso8601String();
    }
    return rows;
  }

  List<Map<String, dynamic>> delete(
    String tableName,
    Map<String, List<String>> params,
  ) {
    final rows = table(tableName).where((r) => _matches(r, params)).toList();
    table(tableName).removeWhere(rows.contains);
    return rows;
  }

  // ── Filtering ────────────────────────────────────────────────────────────

  static const _reservedParams = {
    'select',
    'order',
    'limit',
    'offset',
    'on_conflict',
    'columns',
  };

  bool _matches(Map<String, dynamic> row, Map<String, List<String>> params) {
    for (final entry in params.entries) {
      final key = entry.key;
      if (_reservedParams.contains(key)) continue;
      // Filters on embedded resources (e.g. `courses.is_published`) are
      // applied by the inner join; skip them at the parent level.
      if (key.contains('.')) continue;
      for (final expr in entry.value) {
        final ok = key == 'or'
            ? _evalGroup(row, expr, any: true)
            : key == 'and'
            ? _evalGroup(row, expr, any: false)
            : _evalCondition(row[key], expr);
        if (!ok) return false;
      }
    }
    return true;
  }

  /// `(a.eq.1,b.is.null,and(c.gt.2,d.lt.3))`
  bool _evalGroup(Map<String, dynamic> row, String expr, {required bool any}) {
    var body = expr.trim();
    if (body.startsWith('(') && body.endsWith(')')) {
      body = body.substring(1, body.length - 1);
    }
    final parts = _splitTopLevel(body);
    bool evalPart(String part) {
      final p = part.trim();
      if (p.startsWith('or(')) return _evalGroup(row, p.substring(2), any: true);
      if (p.startsWith('and(')) {
        return _evalGroup(row, p.substring(3), any: false);
      }
      final dot = p.indexOf('.');
      if (dot == -1) return true;
      return _evalCondition(row[p.substring(0, dot)], p.substring(dot + 1));
    }

    return any ? parts.any(evalPart) : parts.every(evalPart);
  }

  bool _evalCondition(Object? value, String expr) {
    if (expr.startsWith('not.')) return !_evalCondition(value, expr.substring(4));
    final dot = expr.indexOf('.');
    if (dot == -1) return true;
    final op = expr.substring(0, dot);
    final arg = Uri.decodeComponent(expr.substring(dot + 1));

    switch (op) {
      case 'eq':
        return _equals(value, arg);
      case 'neq':
        return !_equals(value, arg);
      case 'gt':
        return value != null && _compare(value, arg) > 0;
      case 'gte':
        return value != null && _compare(value, arg) >= 0;
      case 'lt':
        return value != null && _compare(value, arg) < 0;
      case 'lte':
        return value != null && _compare(value, arg) <= 0;
      case 'is':
        if (arg == 'null') return value == null;
        if (arg == 'true') return value == true;
        if (arg == 'false') return value == false;
        return true;
      case 'in':
        var list = arg;
        if (list.startsWith('(') && list.endsWith(')')) {
          list = list.substring(1, list.length - 1);
        }
        return _splitTopLevel(
          list,
        ).map(_unquote).any((candidate) => _equals(value, candidate));
      case 'like':
      case 'ilike':
        if (value == null) return false;
        final pattern = RegExp(
          '^${RegExp.escape(arg).replaceAll(r'\*', '.*').replaceAll('%', '.*')}\$',
          caseSensitive: op == 'like',
        );
        return pattern.hasMatch(value.toString());
      default:
        // Unsupported operators (fts, cs, cd, …) don't filter in dev mode.
        return true;
    }
  }

  static bool _equals(Object? value, String arg) {
    if (value == null) return arg == 'null';
    if (value is bool) return value.toString() == arg;
    if (value is num) {
      final n = num.tryParse(arg);
      return n != null && n == value;
    }
    return value.toString() == arg;
  }

  static int _compare(Object a, Object b) {
    if (a is num) {
      final nb = b is num ? b : num.tryParse(b.toString());
      if (nb != null) return a.compareTo(nb);
    }
    final da = DateTime.tryParse(a.toString());
    final db = DateTime.tryParse(b.toString());
    if (da != null && db != null) return da.compareTo(db);
    return a.toString().compareTo(b.toString());
  }

  // ── Ordering ─────────────────────────────────────────────────────────────

  List<Map<String, dynamic>> _order(
    List<Map<String, dynamic>> rows,
    String? order,
  ) {
    if (order == null || order.isEmpty) return rows;
    final specs = order.split(',').map((s) {
      final parts = s.split('.');
      return (
        column: parts[0],
        desc: parts.contains('desc'),
        nullsFirst: parts.contains('nullsfirst'),
      );
    }).toList();

    final sorted = [...rows];
    sorted.sort((a, b) {
      for (final spec in specs) {
        final va = a[spec.column];
        final vb = b[spec.column];
        int c;
        if (va == null && vb == null) {
          c = 0;
        } else if (va == null) {
          c = spec.nullsFirst ? -1 : 1;
          if (c != 0) return c;
        } else if (vb == null) {
          c = spec.nullsFirst ? 1 : -1;
          if (c != 0) return c;
        } else {
          c = _compare(va, vb);
          if (spec.desc) c = -c;
        }
        if (c != 0) return c;
      }
      return 0;
    });
    return sorted;
  }

  // ── Helpers ──────────────────────────────────────────────────────────────

  static List<String> _splitTopLevel(String input) {
    final out = <String>[];
    var depth = 0;
    var inQuotes = false;
    final buf = StringBuffer();
    for (final ch in input.split('')) {
      if (ch == '"') inQuotes = !inQuotes;
      if (!inQuotes) {
        if (ch == '(') depth++;
        if (ch == ')') depth--;
        if (ch == ',' && depth == 0) {
          out.add(buf.toString().trim());
          buf.clear();
          continue;
        }
      }
      buf.write(ch);
    }
    final last = buf.toString().trim();
    if (last.isNotEmpty) out.add(last);
    return out;
  }

  static String _unquote(String s) {
    final t = s.trim();
    if (t.length >= 2 && t.startsWith('"') && t.endsWith('"')) {
      return t.substring(1, t.length - 1);
    }
    return t;
  }

  static String _singular(String table) {
    if (table.endsWith('ies')) return '${table.substring(0, table.length - 3)}y';
    if (table.endsWith('sses') || table.endsWith('ches')) {
      return table.substring(0, table.length - 2);
    }
    if (table.endsWith('s')) return table.substring(0, table.length - 1);
    return table;
  }

  static Object? _deepCopy(Object? v) {
    if (v is Map) return _deepCopyMap(v);
    if (v is List) return v.map(_deepCopy).toList();
    return v;
  }

  static Map<String, dynamic> _deepCopyMap(Map v) => {
    for (final e in v.entries) e.key.toString(): _deepCopy(e.value),
  };
}

class MockDbConflict implements Exception {
  MockDbConflict(this.table, this.columns);
  final String table;
  final List<String> columns;

  @override
  String toString() =>
      'duplicate key value violates unique constraint on $table(${columns.join(', ')})';
}
