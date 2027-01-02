import 'package:flutter/material.dart';
import '../core/localization/app_localizations.dart';
import '../core/storage/nexus_storage.dart';
import '../core/theme/nexus_theme.dart';
import '../models/nexus_module_data.dart';
import '../models/portal_item.dart';
import 'code_studio_screen.dart';

class PortalDetailScreen extends StatefulWidget {
  final PortalItem portal;
  final AppLocalizations loc;

  const PortalDetailScreen({
    super.key,
    required this.portal,
    required this.loc,
  });

  @override
  State<PortalDetailScreen> createState() => _PortalDetailScreenState();
}

class _PortalDetailScreenState extends State<PortalDetailScreen> {
  final NexusStorage _storage = NexusStorage();
  List<NexusEntry> _entries = [];
  bool _isLoading = true;

  bool get _isInteractivePortal =>
      widget.portal.id == 'projects' || widget.portal.id == 'intelligence';

  @override
  void initState() {
    super.initState();
    if (_isInteractivePortal) {
      _loadEntries();
    } else {
      _isLoading = false;
    }
  }

  Future<void> _loadEntries() async {
    final loaded = await _storage.loadEntries(widget.portal.id);
    if (!mounted) return;
    setState(() {
      _entries = loaded;
      _isLoading = false;
    });
  }

  Future<void> _persistEntries() async {
    await _storage.saveEntries(widget.portal.id, _entries);
  }

  Future<void> _openEntryDialog({NexusEntry? existing}) async {
    final loc = widget.loc;
    final titleController = TextEditingController(text: existing?.title ?? '');
    final notesController = TextEditingController(text: existing?.notes ?? '');
    String status = existing?.status ?? 'active';
    double progress = (existing?.progress ?? 20).toDouble();

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return AlertDialog(
              backgroundColor: NexusTheme.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: BorderSide(
                  color: widget.portal.accentColor.withValues(alpha: 0.5),
                ),
              ),
              title: Text(
                existing == null ? loc.t('add_entry') : loc.t('save'),
                style: const TextStyle(color: NexusTheme.textPrimary),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: titleController,
                      style: const TextStyle(color: NexusTheme.textPrimary),
                      decoration: InputDecoration(
                        labelText: loc.t('title_hint'),
                        labelStyle:
                            const TextStyle(color: NexusTheme.textSecondary),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: notesController,
                      maxLines: 3,
                      style: const TextStyle(color: NexusTheme.textPrimary),
                      decoration: InputDecoration(
                        labelText: loc.t('notes_hint'),
                        labelStyle:
                            const TextStyle(color: NexusTheme.textSecondary),
                      ),
                    ),
                    const SizedBox(height: 14),
                    DropdownButtonFormField<String>(
                      initialValue: status,
                      dropdownColor: NexusTheme.surface,
                      style: const TextStyle(color: NexusTheme.textPrimary),
                      items: [
                        DropdownMenuItem(
                          value: 'active',
                          child: Text(loc.t('status_active')),
                        ),
                        DropdownMenuItem(
                          value: 'pending',
                          child: Text(loc.t('status_pending')),
                        ),
                        DropdownMenuItem(
                          value: 'done',
                          child: Text(loc.t('status_done')),
                        ),
                      ],
                      onChanged: (val) {
                        if (val != null) {
                          setDialogState(() => status = val);
                        }
                      },
                    ),
                    const SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          loc.t('progress_label'),
                          style: const TextStyle(
                            color: NexusTheme.textSecondary,
                            fontSize: 13,
                          ),
                        ),
                        Text(
                          '${progress.round()}%',
                          style: TextStyle(
                            color: widget.portal.accentColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    Slider(
                      value: progress,
                      min: 0,
                      max: 100,
                      divisions: 20,
                      activeColor: widget.portal.accentColor,
                      onChanged: (val) => setDialogState(() => progress = val),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(false),
                  child: Text(loc.t('cancel')),
                ),
                ElevatedButton(
                  onPressed: () {
                    if (titleController.text.trim().isEmpty) return;
                    Navigator.of(ctx).pop(true);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: widget.portal.accentColor,
                    foregroundColor: Colors.black,
                  ),
                  child: Text(loc.t('save')),
                ),
              ],
            );
          },
        );
      },
    );

    if (saved != true) return;

    final title = titleController.text.trim();
    final notes = notesController.text.trim();
    final now = DateTime.now();

    setState(() {
      if (existing == null) {
        _entries.insert(
          0,
          NexusEntry(
            id: now.microsecondsSinceEpoch.toString(),
            title: title,
            notes: notes,
            status: status,
            progress: progress.round(),
            updatedAt: now,
          ),
        );
      } else {
        final index = _entries.indexWhere((e) => e.id == existing.id);
        if (index != -1) {
          _entries[index] = existing.copyWith(
            title: title,
            notes: notes,
            status: status,
            progress: progress.round(),
            updatedAt: now,
          );
        }
      }
    });

    await _persistEntries();
  }

  Future<void> _deleteEntry(String id) async {
    setState(() {
      _entries.removeWhere((e) => e.id == id);
    });
    await _persistEntries();
  }

  String _statusLabel(String status) {
    final loc = widget.loc;
    switch (status) {
      case 'done':
        return loc.t('status_done');
      case 'pending':
        return loc.t('status_pending');
      default:
        return loc.t('status_active');
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = widget.loc;
    final portal = widget.portal;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          loc.t(portal.titleKey),
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            letterSpacing: 1.5,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      floatingActionButton: _isInteractivePortal
          ? FloatingActionButton.extended(
              onPressed: () => _openEntryDialog(),
              backgroundColor: portal.accentColor,
              foregroundColor: Colors.black,
              icon: const Icon(Icons.add_rounded),
              label: Text(
                loc.t('add_entry'),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            )
          : null,
      body: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.topCenter,
            radius: 1.2,
            colors: [
              portal.accentColor.withValues(alpha: 0.18),
              NexusTheme.background,
            ],
          ),
        ),
        child: SafeArea(
          child: _isLoading
              ? Center(
                  child: CircularProgressIndicator(color: portal.accentColor),
                )
              : _isInteractivePortal
                  ? _buildInteractiveList(portal, loc)
                  : _buildPlaceholderView(portal, loc),
        ),
      ),
    );
  }

  Widget _buildInteractiveList(PortalItem portal, AppLocalizations loc) {
    final headerKey = portal.id == 'projects'
        ? 'projects_header'
        : 'intelligence_header';
    final emptyKey = portal.id == 'projects'
        ? 'empty_projects'
        : 'empty_intelligence';

    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 10, 18, 84),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: NexusTheme.surface.withValues(alpha: 0.9),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: portal.accentColor.withValues(alpha: 0.45),
              ),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: portal.accentColor.withValues(alpha: 0.2),
                  child: Icon(portal.icon, color: portal.accentColor),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        loc.t(headerKey),
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: NexusTheme.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        loc.t(portal.descKey),
                        style: const TextStyle(
                          fontSize: 13,
                          color: NexusTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  '${_entries.length}',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: portal.accentColor,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: _entries.isEmpty
                ? Center(
                    child: Text(
                      loc.t(emptyKey),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: NexusTheme.textSecondary,
                        fontSize: 15,
                      ),
                    ),
                  )
                : ListView.separated(
                    itemCount: _entries.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final item = _entries[index];
                      return Card(
                        color: NexusTheme.surface.withValues(alpha: 0.92),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: BorderSide(
                            color: portal.accentColor.withValues(alpha: 0.35),
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      item.title,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: NexusTheme.textPrimary,
                                      ),
                                    ),
                                  ),
                                  Chip(
                                    label: Text(
                                      _statusLabel(item.status),
                                      style: const TextStyle(fontSize: 11),
                                    ),
                                    backgroundColor: portal.accentColor
                                        .withValues(alpha: 0.16),
                                    side: BorderSide.none,
                                  ),
                                  if (portal.id == 'projects')
                                    IconButton(
                                      icon: const Icon(
                                        Icons.code_rounded,
                                        size: 22,
                                      ),
                                      color: portal.accentColor,
                                      tooltip: 'Code Studio',
                                      onPressed: () {
                                        Navigator.of(context).push(
                                          MaterialPageRoute(
                                            builder: (_) => CodeStudioScreen(
                                              projectId: item.id,
                                              projectTitle: item.title,
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                  IconButton(
                                    icon: const Icon(
                                      Icons.edit_outlined,
                                      size: 20,
                                    ),
                                    color: NexusTheme.textSecondary,
                                    onPressed: () =>
                                        _openEntryDialog(existing: item),
                                  ),
                                  IconButton(
                                    icon: const Icon(
                                      Icons.delete_outline,
                                      size: 20,
                                    ),
                                    color: Colors.redAccent,
                                    onPressed: () => _deleteEntry(item.id),
                                  ),
                                ],
                              ),
                              if (item.notes.isNotEmpty) ...[
                                const SizedBox(height: 6),
                                Text(
                                  item.notes,
                                  style: const TextStyle(
                                    color: NexusTheme.textSecondary,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  Expanded(
                                    child: LinearProgressIndicator(
                                      value: item.progress / 100,
                                      color: portal.accentColor,
                                      backgroundColor: Colors.white12,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Text(
                                    '${item.progress}%',
                                    style: TextStyle(
                                      color: portal.accentColor,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlaceholderView(PortalItem portal, AppLocalizations loc) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 110,
            height: 110,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(colors: portal.gradient),
              boxShadow: [
                BoxShadow(
                  color: portal.accentColor.withValues(alpha: 0.45),
                  blurRadius: 28,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: Icon(portal.icon, size: 52, color: Colors.white),
          ),
          const SizedBox(height: 28),
          Text(
            loc.t(portal.titleKey),
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: NexusTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            loc.t(portal.descKey),
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 16,
              color: NexusTheme.textSecondary,
            ),
          ),
          const SizedBox(height: 32),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: NexusTheme.surface.withValues(alpha: 0.85),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: portal.accentColor.withValues(alpha: 0.4),
              ),
            ),
            child: Text(
              loc.t('portal_active'),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 15,
                color: NexusTheme.textPrimary,
                height: 1.5,
              ),
            ),
          ),
          const SizedBox(height: 36),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton.icon(
              onPressed: () => Navigator.of(context).pop(),
              style: ElevatedButton.styleFrom(
                backgroundColor: portal.accentColor,
                foregroundColor: Colors.black,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              icon: const Icon(Icons.hub_rounded),
              label: Text(
                loc.t('back'),
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
