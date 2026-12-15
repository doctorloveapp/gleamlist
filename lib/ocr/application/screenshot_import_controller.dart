import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../persistence/drift_ocr_repository.dart';
import '../domain/ocr_geometry.dart';
import 'amazon_import_service.dart';

typedef ImportProgress = ({int done, int total});

class ScreenshotImportController extends StateNotifier<ImportProgress?> {
  ScreenshotImportController(this._repository, this._service, this._picker)
    : super(null);
  final DriftOcrRepository _repository;
  final AmazonImportService _service;
  final ImagePicker _picker;

  Future<ImportResult?> pick() =>
      _run(() async => _repository.begin(), _picker.pickMultiImage);

  Future<ImportResult?> recover() => _run(_repository.pendingBatch, () async {
    final response = await _picker.retrieveLostData();
    if (response.exception case final error?) throw error;
    final files = response.files;
    if (files == null || files.isEmpty) {
      throw const FormatException('Screenshot selection interrupted');
    }
    return files;
  });

  Future<ImportResult?> _run(
    Future<String?> Function() getBatch,
    Future<List<XFile>> Function() pickFiles,
  ) async {
    if (state != null) return null;
    state = (done: 0, total: 0);
    String? batch;
    try {
      batch = await getBatch();
      if (batch == null) return null;
      final files = await pickFiles();
      if (files.isEmpty) {
        await _repository.cancel(batch);
        return null;
      }
      state = (done: 0, total: files.length);
      final payload = await _service.read(
        files,
        onProgress: (done, total) {
          if (mounted) state = (done: done, total: total);
        },
      );
      return await _repository.commit(batch, payload);
    } on Exception {
      if (batch != null) await _repository.cancel(batch);
      rethrow;
    } finally {
      if (mounted) state = null;
    }
  }
}
