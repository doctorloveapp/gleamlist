import 'dart:convert';
import 'dart:io' show ZLibDecoder;
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:image/image.dart' as image;

import '../classification/shopping_lexicon.dart';
import '../settings/domain/shopping_preferences.dart';
import '../shopping/domain/department.dart';

const settingsBackupLimit = 64 * 1024 * 1024;
const _logoLimit = 128 * 1024;
const _format = 'gleamlist.settings';

typedef BackupStore = ({String id, String name, Uint8List? logo});
typedef BackupObservation = ({String token, String? storeId});
typedef BackupAssociation = ({
  String locale,
  String productKey,
  String? pinnedStoreId,
  List<BackupObservation> observations,
});
typedef BackupDepartmentOverride = ({
  String locale,
  String productKey,
  DepartmentId departmentId,
});
typedef BackupAlias = ({String locale, String sourceKey, String correctedName});

typedef SettingsBackup = ({
  List<DepartmentId> departmentOrder,
  List<BackupStore> stores,
  bool autoAssignStores,
  bool checkUpdatesOnStartup,
  OcrImportMode ocrImportMode,
  List<BackupAssociation> storeAssociations,
  List<BackupDepartmentOverride> departmentOverrides,
  List<BackupAlias> ocrAliases,
});

Uint8List encodeSettingsBackup(SettingsBackup backup) {
  final payload = {
    'departmentOrder': backup.departmentOrder.map((id) => id.name).toList(),
    'stores': [
      for (final store in backup.stores)
        {
          'id': store.id,
          'name': store.name,
          'logo': switch (store.logo) {
            final bytes? => {
              'mime': 'image/png',
              'base64': base64Encode(bytes),
              'sha256': sha256.convert(bytes).toString(),
            },
            null => null,
          },
        },
    ],
    'autoAssignStores': backup.autoAssignStores,
    'checkUpdatesOnStartup': backup.checkUpdatesOnStartup,
    'ocrImportMode': backup.ocrImportMode.name,
    'storeAssociations': [
      for (final row in backup.storeAssociations)
        {
          'locale': row.locale,
          'productKey': row.productKey,
          'pinnedStoreId': row.pinnedStoreId,
          'observations': [
            for (final vote in row.observations)
              {'token': vote.token, 'storeId': vote.storeId},
          ],
        },
    ],
    'departmentOverrides': [
      for (final row in backup.departmentOverrides)
        {
          'locale': row.locale,
          'productKey': row.productKey,
          'departmentId': row.departmentId.name,
        },
    ],
    'ocrAliases': [
      for (final row in backup.ocrAliases)
        {
          'locale': row.locale,
          'sourceKey': row.sourceKey,
          'correctedName': row.correctedName,
        },
    ],
  };
  _decodeSettings(payload, version: 2);
  final bytes = utf8.encode(
    jsonEncode({'format': _format, 'schemaVersion': 2, 'settings': payload}),
  );
  _checkSize(bytes);
  return bytes;
}

SettingsBackup decodeSettingsBackup(Uint8List bytes) {
  _checkSize(bytes);
  final root = _object(jsonDecode(utf8.decode(bytes)), const {
    'format',
    'schemaVersion',
    'settings',
  });
  if (root['format'] != _format) _invalid('format');
  // Dispatch by the file version, independently of the Drift schema version.
  final version = root['schemaVersion'];
  if (version is! int || (version != 1 && version != 2)) {
    _invalid('schemaVersion');
  }
  return _decodeSettings(root['settings'], version: version);
}

SettingsBackup _decodeSettings(Object? raw, {required int version}) {
  final hasUpdatePreference =
      version == 2 &&
      raw is Map<String, Object?> &&
      raw.containsKey('checkUpdatesOnStartup');
  final data = _object(raw, {
    'departmentOrder',
    'stores',
    'autoAssignStores',
    if (hasUpdatePreference) 'checkUpdatesOnStartup',
    'ocrImportMode',
    'storeAssociations',
    'departmentOverrides',
    'ocrAliases',
  });
  final departments = _array(
    data['departmentOrder'],
  ).map((id) => _enum(DepartmentId.values, id)).toList();
  if (departments.length != DepartmentId.values.length ||
      departments.toSet().length != departments.length ||
      departments.last != DepartmentId.other) {
    _invalid('departmentOrder');
  }
  final storeIds = <String>{};
  final storeNames = <String>{};
  final stores = <BackupStore>[];
  for (final rawStore in _array(data['stores'])) {
    final row = _object(rawStore, const {'id', 'name', 'logo'});
    final id = _string(row['id']);
    final name = _string(row['name']);
    if (!_uuid.hasMatch(id) ||
        !storeIds.add(id) ||
        !storeNames.add(productKey(name))) {
      _invalid('store identity');
    }
    stores.add((id: id, name: name, logo: _logo(row['logo'])));
  }
  final associationKeys = <(String, String)>{};
  final tokens = <String>{};
  final associations = <BackupAssociation>[];
  for (final rawAssociation in _array(data['storeAssociations'])) {
    final row = _object(rawAssociation, const {
      'locale',
      'productKey',
      'pinnedStoreId',
      'observations',
    });
    final (locale, key) = _localizedKey(row, 'productKey', associationKeys);
    final pinned = _reference(row['pinnedStoreId'], storeIds);
    final votes = _array(row['observations']);
    if (votes.length > 5 || (votes.isEmpty && pinned == null)) {
      _invalid('observation window');
    }
    final observations = <BackupObservation>[];
    for (final rawVote in votes) {
      final vote = _object(rawVote, const {'token', 'storeId'});
      final token = _string(vote['token']);
      if (!_uuid.hasMatch(token) || !tokens.add(token)) {
        _invalid('observation token');
      }
      observations.add((
        token: token,
        storeId: _reference(vote['storeId'], storeIds),
      ));
    }
    associations.add((
      locale: locale,
      productKey: key,
      pinnedStoreId: pinned,
      observations: observations,
    ));
  }
  final overrideKeys = <(String, String)>{};
  final overrides = <BackupDepartmentOverride>[];
  for (final rawOverride in _array(data['departmentOverrides'])) {
    final row = _object(rawOverride, const {
      'locale',
      'productKey',
      'departmentId',
    });
    final (locale, key) = _localizedKey(row, 'productKey', overrideKeys);
    overrides.add((
      locale: locale,
      productKey: key,
      departmentId: _enum(DepartmentId.values, row['departmentId']),
    ));
  }
  final aliasKeys = <(String, String)>{};
  final aliases = <BackupAlias>[];
  for (final rawAlias in _array(data['ocrAliases'])) {
    final row = _object(rawAlias, const {
      'locale',
      'sourceKey',
      'correctedName',
    });
    final (locale, sourceKey) = _localizedKey(row, 'sourceKey', aliasKeys);
    aliases.add((
      locale: locale,
      sourceKey: sourceKey,
      correctedName: _string(row['correctedName']),
    ));
  }
  final automatic = data['autoAssignStores'];
  if (automatic is! bool) _invalid('autoAssignStores');
  final checkUpdates = hasUpdatePreference
      ? data['checkUpdatesOnStartup']
      : true;
  if (checkUpdates is! bool) _invalid('checkUpdatesOnStartup');
  return (
    departmentOrder: departments,
    stores: stores,
    autoAssignStores: automatic,
    checkUpdatesOnStartup: checkUpdates,
    ocrImportMode: _enum(OcrImportMode.values, data['ocrImportMode']),
    storeAssociations: associations,
    departmentOverrides: overrides,
    ocrAliases: aliases,
  );
}

final _uuid = RegExp(
  r'^[0-9a-f]{8}-[0-9a-f]{4}-[1-8][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
);
final _locale = RegExp(r'^[a-z]{2,3}(?:[-_][A-Za-z0-9]{2,8})*$');

(String, String) _localizedKey(
  Map<String, Object?> row,
  String field,
  Set<(String, String)> seen,
) {
  final locale = _string(row['locale']);
  final key = _string(row[field]);
  if (!_locale.hasMatch(locale) ||
      productKey(key) != key ||
      !seen.add((locale, key))) {
    _invalid(field);
  }
  return (locale, key);
}

String? _reference(Object? raw, Set<String> ids) {
  if (raw == null) return null;
  final id = _string(raw);
  if (!ids.contains(id)) _invalid('store reference');
  return id;
}

Uint8List? _logo(Object? raw) {
  if (raw == null) return null;
  final row = _object(raw, const {'mime', 'base64', 'sha256'});
  final encoded = _string(row['base64']);
  if (row['mime'] != 'image/png' ||
      encoded.length > ((_logoLimit + 2) ~/ 3) * 4) {
    _invalid('logo format or size');
  }
  final bytes = base64Decode(encoded);
  if (bytes.length < 33 ||
      bytes.length > _logoLimit ||
      base64Encode(bytes) != encoded ||
      sha256.convert(bytes).toString() != row['sha256']) {
    _invalid('logo bytes or checksum');
  }
  try {
    final decoder = image.PngDecoder();
    if (!decoder.isValidFile(bytes)) _invalid('logo signature');
    _checkPngChunks(bytes);
    final info = decoder.startDecode(bytes);
    if (info == null ||
        info.width < 1 ||
        info.width > 256 ||
        info.height < 1 ||
        info.height > 256 ||
        decoder.decodeFrame(0) == null) {
      _invalid('logo dimensions or content');
    }
  } on Exception {
    _invalid('logo content');
  } on RangeError {
    _invalid('truncated logo');
  }
  return bytes;
}

void _checkPngChunks(Uint8List bytes) {
  final data = ByteData.sublistView(bytes);
  final compressed = BytesBuilder(copy: false);
  var offset = 8; // Skip the validated PNG signature.
  while (offset + 12 <= bytes.length) {
    final size = data.getUint32(offset);
    final end = offset + 12 + size;
    if (end > bytes.length) _invalid('truncated PNG chunk');
    final type = data.getUint32(offset + 4);
    if (type == 0x6163544c) _invalid('animated logo'); // acTL
    if (type == 0x49444154) {
      // IDAT
      compressed.add(Uint8List.sublistView(bytes, offset + 8, end - 4));
    }
    if (type == 0x49454e44) {
      // IEND
      if (end != bytes.length || size != 0) _invalid('invalid PNG end');
      if (compressed.isEmpty) _invalid('missing image data');
      final sink = ZLibDecoder().startChunkedConversion(_PngOutputLimit());
      sink.add(compressed.takeBytes());
      sink.close();
      return;
    }
    offset = end;
  }
  _invalid('missing PNG end');
}

class _PngOutputLimit implements Sink<List<int>> {
  // Covers a 256×256 RGBA image at 16 bits per channel, including row filters.
  static const _maximum = (256 * 8 + 8) * (256 + 8);
  int _seen = 0;

  @override
  void add(List<int> data) {
    _seen += data.length;
    if (_seen > _maximum) _invalid('decompressed logo size');
  }

  @override
  void close() {}
}

Map<String, Object?> _object(Object? value, Set<String> fields) {
  if (value is! Map<String, Object?> ||
      value.length != fields.length ||
      !fields.every(value.containsKey)) {
    _invalid('unexpected or missing fields');
  }
  return value;
}

List<Object?> _array(Object? value) =>
    value is List<Object?> ? value : _invalid('array');

String _string(Object? value) =>
    value is String && value.isNotEmpty && value.trim() == value
    ? value
    : _invalid('string');

T _enum<T extends Enum>(List<T> options, Object? value) =>
    options.where((option) => option.name == value).firstOrNull ??
    _invalid('enum value');

void _checkSize(Uint8List bytes) {
  if (bytes.isEmpty || bytes.length > settingsBackupLimit) {
    _invalid('file size');
  }
}

Never _invalid(String field) =>
    throw FormatException('Settings backup: $field');
