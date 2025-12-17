import 'package:permission_handler/permission_handler.dart';

class PermissionService {
  Future<bool> ensureAudioAccess() async {
    if (await Permission.audio.isGranted) return true;
    if (await Permission.storage.isGranted) return true;

    final audio = await Permission.audio.request();
    if (audio.isGranted) return true;

    final storage = await Permission.storage.request();
    return storage.isGranted;
  }
}
