import 'dart:convert';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:share_plus/share_plus.dart';
import '../database/database_helper.dart';

class ConfigService {
  final DatabaseHelper _db = DatabaseHelper();

  Future<bool> exportToFile() async {
    try {
      final data = await _db.exportAll();
      final json = const JsonEncoder.withIndent('  ').convert(data);

      final tempFile = File('${Directory.systemTemp.path}/water_tasks_config.json');
      await tempFile.writeAsString(json);

      if (Platform.isWindows || Platform.isMacOS) {
        final path = await FilePicker.platform.saveFile(
          dialogTitle: 'Export Configuration',
          fileName: 'water_tasks_config.json',
          type: FileType.custom,
          allowedExtensions: ['json'],
        );
        if (path == null) return false;
        await tempFile.copy(path);
        await tempFile.delete();
      } else {
        await Share.shareXFiles(
          [XFile(tempFile.path)],
          subject: 'Water Tasks Configuration',
        );
      }
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> importFromFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        dialogTitle: 'Import Configuration',
        type: FileType.custom,
        allowedExtensions: ['json'],
      );
      if (result == null || result.files.isEmpty) return false;
      final file = File(result.files.single.path!);
      final json = await file.readAsString();
      final data = (jsonDecode(json) as List<dynamic>).cast<Map<String, dynamic>>();
      await _db.importAll(data);
      return true;
    } catch (_) {
      return false;
    }
  }
}
