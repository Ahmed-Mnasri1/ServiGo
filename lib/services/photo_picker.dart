import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';

/// Lets the user choose images from the gallery, Drive or any other app, and
/// keeps a copy in the app's own storage (the picker's copy is only a cache).
///
/// shortcut: files stay on the phone; the backend will upload them instead.
class PhotoPicker {
  const PhotoPicker();

  /// One image, or `null` if the user cancelled.
  Future<String?> pickOne() async {
    final file = await FilePicker.pickFile(type: FileType.image);
    return file == null ? null : _keep(file);
  }

  /// One or several images (possibly none).
  Future<List<String>> pickMany() async {
    final files = await FilePicker.pickFiles(type: FileType.image);
    return [for (final f in files) await _keep(f)];
  }

  Future<String> _keep(PlatformFile file) async {
    final source = file.path;
    if (source == null) return file.name; // web: no real path
    final dir = Directory(
      '${(await getApplicationDocumentsDirectory()).path}/photos',
    );
    await dir.create(recursive: true);
    final name = '${DateTime.now().microsecondsSinceEpoch}_${file.name}';
    return (await File(source).copy('${dir.path}/$name')).path;
  }
}
