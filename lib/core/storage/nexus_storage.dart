import 'package:shared_preferences/shared_preferences.dart';
import '../../models/nexus_module_data.dart';

class NexusStorage {
  static const String _prefix = 'agaa_nexus_entries_';

  Future<List<NexusEntry>> loadEntries(String portalId) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('$_prefix$portalId');
    return NexusEntry.decodeList(raw);
  }

  Future<void> saveEntries(String portalId, List<NexusEntry> entries) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      '$_prefix$portalId',
      NexusEntry.encodeList(entries),
    );
  }
}
