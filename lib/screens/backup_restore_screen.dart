import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../providers/app_provider.dart';
import '../services/backup_service.dart';
import '../services/localization_service.dart';

class BackupRestoreScreen extends StatefulWidget {
  const BackupRestoreScreen({super.key});

  @override
  State<BackupRestoreScreen> createState() => _BackupRestoreScreenState();
}

class _BackupRestoreScreenState extends State<BackupRestoreScreen> {
  final _importController = TextEditingController();
  final _backupService = BackupService();
  bool _busy = false;

  @override
  void dispose() {
    _importController.dispose();
    super.dispose();
  }

  Future<void> _export() async {
    setState(() => _busy = true);
    final data = await _backupService.exportToJson();
    var copied = true;
    try {
      await Clipboard.setData(ClipboardData(text: data));
    } catch (_) {
      copied = false;
    }
    if (!mounted) return;
    setState(() => _busy = false);
    if (!copied) {
      _showBackupText(data);
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
          content: Text('backup_copied'.tr(context)),
          backgroundColor: Colors.green),
    );
  }

  void _showBackupText(String data) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('export_data'.tr(context)),
        content: SizedBox(
          width: 520,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('copy_manual_hint'.tr(context),
                  style: const TextStyle(fontSize: 12)),
              const SizedBox(height: 8),
              Flexible(
                child: SingleChildScrollView(
                  child: SelectableText(
                    data,
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () async {
              final messenger = ScaffoldMessenger.of(context);
              final okMessage = 'backup_copied'.tr(context);
              final failMessage = 'copy_failed'.tr(context);
              try {
                await Clipboard.setData(ClipboardData(text: data));
                messenger.showSnackBar(SnackBar(
                    content: Text(okMessage), backgroundColor: Colors.green));
              } catch (_) {
                messenger.showSnackBar(SnackBar(
                    content: Text(failMessage), backgroundColor: Colors.red));
              }
            },
            child: Text('copy'.tr(context)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text('close'.tr(context)),
          ),
        ],
      ),
    );
  }

  Future<void> _paste() async {
    String? text;
    try {
      // Browser clipboard reads can wait on a permission prompt that never
      // appears, so never let the button hang without feedback.
      final data = await Clipboard.getData(Clipboard.kTextPlain)
          .timeout(const Duration(seconds: 2), onTimeout: () => null);
      text = data?.text;
    } catch (_) {
      text = null;
    }
    if (!mounted) return;
    if (text == null || text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text('paste_failed'.tr(context)),
            backgroundColor: Colors.red),
      );
      return;
    }
    _importController.text = text;
  }

  Future<void> _restore() async {
    if (_importController.text.trim().isEmpty) return;
    setState(() => _busy = true);
    final ok = await _backupService.importFromJson(_importController.text);
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) {
      final provider = Provider.of<AppProvider>(context, listen: false);
      await provider.refreshFromStorage();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text('backup_restored'.tr(context)),
            backgroundColor: Colors.green),
      );
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text('backup_invalid'.tr(context)),
            backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('backup_restore'.tr(context)),
        backgroundColor: Colors.teal,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.cloud_upload, color: Colors.teal),
                      const SizedBox(width: 8),
                      Text('export_data'.tr(context),
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text('export_help'.tr(context),
                      style: const TextStyle(fontSize: 12, height: 1.5)),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: _busy ? null : _export,
                    icon: const Icon(Icons.copy),
                    label: Text('export_data'.tr(context)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.teal,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.cloud_download, color: Colors.teal),
                      const SizedBox(width: 8),
                      Text('import_data'.tr(context),
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text('import_help'.tr(context),
                      style: const TextStyle(fontSize: 12, height: 1.5)),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _importController,
                    minLines: 4,
                    maxLines: 8,
                    decoration: InputDecoration(
                      hintText: 'paste_backup'.tr(context),
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _paste,
                          icon: const Icon(Icons.content_paste),
                          label: Text('paste'.tr(context)),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: _busy ? null : _restore,
                          icon: const Icon(Icons.restore),
                          label: Text('restore'.tr(context)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.teal,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.lock_outline, color: Colors.teal, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text('backup_privacy'.tr(context),
                        style:
                            const TextStyle(fontSize: 12, height: 1.5)),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
