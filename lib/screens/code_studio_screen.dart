import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/services/github_service.dart';
import '../core/theme/nexus_theme.dart';

class CodeStudioScreen extends StatefulWidget {
  final String projectId;
  final String projectTitle;

  const CodeStudioScreen({
    super.key,
    required this.projectId,
    required this.projectTitle,
  });

  @override
  State<CodeStudioScreen> createState() => _CodeStudioScreenState();
}

class _CodeStudioScreenState extends State<CodeStudioScreen> {
  final GitHubService _github = GitHubService();
  final TextEditingController _codeController = TextEditingController();
  final TextEditingController _repoController = TextEditingController();
  final TextEditingController _tokenController = TextEditingController();

  String _selectedFile = 'lib/main.dart';
  String _statusText = 'جاهز للكتابة والتعديل';
  bool _isBusy = false;

  static const List<String> _files = [
    'lib/main.dart',
    'pubspec.yaml',
  ];

  String get _fileKey => 'studio_${widget.projectId}_$_selectedFile';
  String get _repoKey => 'studio_repo_${widget.projectId}';
  String get _tokenKey => 'studio_github_token';

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  @override
  void dispose() {
    _codeController.dispose();
    _repoController.dispose();
    _tokenController.dispose();
    super.dispose();
  }

  Future<void> _loadAll() async {
    final prefs = await SharedPreferences.getInstance();
    _repoController.text = prefs.getString(_repoKey) ?? '';
    _tokenController.text = prefs.getString(_tokenKey) ?? '';
    await _loadFile(_selectedFile);
  }

  Future<void> _loadFile(String filePath) async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString('studio_${widget.projectId}_$filePath');
    setState(() {
      _selectedFile = filePath;
      if (saved != null && saved.isNotEmpty) {
        _codeController.text = saved;
      } else if (filePath == 'lib/main.dart') {
        _codeController.text = _defaultMainDart();
      } else {
        _codeController.text = _defaultPubspec();
      }
    });
  }

  Future<void> _saveLocal() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_fileKey, _codeController.text);
    await prefs.setString(_repoKey, _repoController.text.trim());
    await prefs.setString(_tokenKey, _tokenController.text.trim());
    setState(() => _statusText = 'تم الحفظ محلياً ✓');
  }

  Future<void> _pushAndBuild() async {
    await _saveLocal();
    final repo = _repoController.text.trim();
    final token = _tokenController.text.trim();

    if (repo.isEmpty || !repo.contains('/') || token.isEmpty) {
      _openSettingsDialog();
      return;
    }

    setState(() {
      _isBusy = true;
      _statusText = 'جاري رفع $_selectedFile إلى GitHub...';
    });

    final result = await _github.pushFile(
      token: token,
      repo: repo,
      path: _selectedFile,
      content: _codeController.text,
    );

    if (!mounted) return;
    setState(() {
      _isBusy = false;
      _statusText = result.ok
          ? 'تم الرفع! GitHub Actions سيبني الـ APK في تبويب Releases.'
          : result.message;
    });
  }

  void _openSettingsDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: NexusTheme.surface,
        title: const Text(
          'إعدادات البناء السحابي (GitHub)',
          style: TextStyle(color: NexusTheme.textPrimary, fontSize: 16),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _repoController,
              style: const TextStyle(color: NexusTheme.textPrimary),
              decoration: const InputDecoration(
                labelText: 'المستودع (user/repo)',
                hintText: 'agaa69970-dotcom/my_app',
                labelStyle: TextStyle(color: NexusTheme.textSecondary),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _tokenController,
              obscureText: true,
              style: const TextStyle(color: NexusTheme.textPrimary),
              decoration: const InputDecoration(
                labelText: 'GitHub Token (Classic / Fine-grained)',
                labelStyle: TextStyle(color: NexusTheme.textSecondary),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              _saveLocal();
              Navigator.of(ctx).pop();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: NexusTheme.electricBlue,
              foregroundColor: Colors.black,
            ),
            child: const Text('حفظ الإعدادات'),
          ),
        ],
      ),
    );
  }

  String _defaultMainDart() => '''import 'package:flutter/material.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: Text(
            '${widget.projectTitle}',
            style: const TextStyle(color: Colors.cyanAccent, fontSize: 24),
          ),
        ),
      ),
    );
  }
}
''';

  String _defaultPubspec() => '''name: agaa_custom_app
description: Built with AGAA NEXUS Code Studio
publish_to: 'none'
version: 1.0.0+1

environment:
  sdk: '>=3.0.0 <4.0.0'

dependencies:
  flutter:
    sdk: flutter

flutter:
  uses-material-design: true
''';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Studio • ${widget.projectTitle}',
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            tooltip: 'إعدادات GitHub',
            onPressed: _openSettingsDialog,
          ),
          IconButton(
            icon: const Icon(Icons.save_outlined),
            tooltip: 'حفظ محلي',
            onPressed: _saveLocal,
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            color: NexusTheme.surface,
            child: Row(
              children: [
                for (final file in _files)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(file, style: const TextStyle(fontSize: 12)),
                      selected: _selectedFile == file,
                      selectedColor:
                          NexusTheme.electricBlue.withValues(alpha: 0.25),
                      onSelected: (_) async {
                        await _saveLocal();
                        await _loadFile(file);
                      },
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: Container(
              color: const Color(0xFF0A0E17),
              padding: const EdgeInsets.all(12),
              child: TextField(
                controller: _codeController,
                maxLines: null,
                expands: true,
                textDirection: TextDirection.ltr,
                style: const TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 13,
                  color: Colors.greenAccent,
                  height: 1.45,
                ),
                decoration: const InputDecoration(border: InputBorder.none),
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(12),
            color: NexusTheme.surface,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  _statusText,
                  style: const TextStyle(
                    color: NexusTheme.textSecondary,
                    fontSize: 12,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                ElevatedButton.icon(
                  onPressed: _isBusy ? null : _pushAndBuild,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: NexusTheme.electricBlue,
                    foregroundColor: Colors.black,
                    minimumSize: const Size.fromHeight(46),
                  ),
                  icon: _isBusy
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.black,
                          ),
                        )
                      : const Icon(Icons.rocket_launch_rounded),
                  label: const Text(
                    'رفع الكود وبناء APK على GitHub',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
