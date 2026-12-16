import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:media_kit/media_kit.dart' hide Playlist;
import 'package:media_kit_video/media_kit_video.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import '../models/content_type.dart';
import '../models/playlist_content_model.dart';
import '../services/event_bus.dart';
import '../services/player_state.dart';

String nsText(BuildContext context, String fr, String en) =>
    Localizations.localeOf(context).languageCode == 'fr' ? fr : en;

const _extensions = {'mp4', 'mkv', 'avi', 'mov', 'm4v', 'webm', 'mpg', 'mpeg', 'wmv', 'ts'};

String? directVideoExtension(String url, String? hint) {
  final uri = Uri.tryParse(url);
  if (uri == null || !{'http', 'https'}.contains(uri.scheme) || uri.host.isEmpty) return null;
  final actual = p.extension(uri.path).toLowerCase().replaceFirst('.', '');
  if (actual == 'm3u8' || actual == 'm3u' || actual == 'mpd') return null;
  if (_extensions.contains(actual)) return actual;
  final fallback = (hint ?? '').toLowerCase().replaceFirst('.', '');
  return _extensions.contains(fallback) ? fallback : null;
}

String safeDownloadName(String title) {
  final cleaned = title.replaceAll(RegExp(r'[<>:"/\\|?*\x00-\x1f]'), '_').trim().replaceAll(RegExp(r'[. ]+$'), '');
  final shortened = cleaned.runes.take(95).toList();
  return shortened.isEmpty ? 'Video' : String.fromCharCodes(shortened);
}

Future<Directory> _library() async {
  final support = await getApplicationSupportDirectory();
  final result = Directory(p.join(support.path, 'NovaStreamDownloads'));
  return result.create(recursive: true);
}

void openOfflineLibrary(BuildContext context) {
  Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const OfflineLibraryScreen()));
}

class VideoDownloadButton extends StatefulWidget {
  const VideoDownloadButton({super.key});
  @override
  State<VideoDownloadButton> createState() => _VideoDownloadButtonState();
}

class _VideoDownloadButtonState extends State<VideoDownloadButton> {
  StreamSubscription<ContentItem>? _sub;
  @override
  void initState() {
    super.initState();
    _sub = EventBus().on<ContentItem>('player_content_item').listen((_) {
      if (mounted) setState(() {});
    });
  }
  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    final item = PlayerState.currentContent;
    if (item == null || item.contentType == ContentType.liveStream) return const SizedBox.shrink();
    final ext = directVideoExtension(item.url, item.containerExtension);
    if (ext == null) return const SizedBox.shrink();
    return IconButton(
      tooltip: nsText(context, 'Télécharger la vidéo', 'Download video'),
      icon: const Icon(Icons.download_outlined, color: Colors.white),
      onPressed: () => showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (_) => _DownloadDialog(item: item, fileExtension: ext),
      ),
    );
  }
}

class _DownloadDialog extends StatefulWidget {
  final ContentItem item;
  final String fileExtension;
  const _DownloadDialog({required this.item, required this.fileExtension});
  @override
  State<_DownloadDialog> createState() => _DownloadDialogState();
}
class _DownloadDialogState extends State<_DownloadDialog> {
  HttpClient? _client;
  bool _running = false;
  bool _cancelled = false;
  bool _done = false;
  bool _failed = false;
  int _received = 0;
  int _total = -1;

  Future<void> _download() async {
    if (_running) return;
    setState(() { _running = true; _failed = false; _cancelled = false; _received = 0; _total = -1; });
    File? part;
    RandomAccessFile? writer;
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 20);
    _client = client;
    try {
      final dir = await _library();
      final filename = '${safeDownloadName(widget.item.name)} - ${DateTime.now().millisecondsSinceEpoch}.${widget.fileExtension}';
      final target = File(p.join(dir.path, filename));
      final temp = File('${target.path}.part');
      part = temp;
      final req = await client.getUrl(Uri.parse(widget.item.url)).timeout(const Duration(seconds: 25));
      req.headers.set(HttpHeaders.acceptHeader, '*/*');
      final response = await req.close().timeout(const Duration(seconds: 30));
      final type = response.headers.contentType?.mimeType.toLowerCase() ?? '';
      if (response.statusCode != 200 || type.contains('html') || type.contains('json') ||
          type.contains('mpegurl') || type.contains('dash+xml') || type.startsWith('text/')) {
        throw const FormatException('Not a direct video response');
      }
      _total = response.contentLength;
      if (_cancelled) throw const HttpException('Cancelled');
      final streamWriter = await temp.open(mode: FileMode.write);
      writer = streamWriter;
      int lastUpdate = 0;
      final clock = Stopwatch()..start();
      await for (final chunk in response.timeout(const Duration(seconds: 45))) {
        if (_cancelled) throw const HttpException('Cancelled');
        await streamWriter.writeFrom(chunk);
        _received += chunk.length;
        if (clock.elapsedMilliseconds - lastUpdate > 250 && mounted) {
          lastUpdate = clock.elapsedMilliseconds;
          setState(() {});
        }
      }
      await streamWriter.close();
      writer = null;
      if (_cancelled || _received == 0 || (_total >= 0 && _total != _received)) {
        throw const FormatException('Incomplete download');
      }
      await temp.rename(target.path);
      part = null;
      if (mounted) setState(() { _done = true; });
    } catch (_) {
      if (mounted) setState(() { _failed = !_cancelled; });
    } finally {
      client.close(force: true);
      _client = null;
      try { await writer?.close(); } catch (_) {}
      if (part != null) {
        try { if (await part.exists()) await part.delete(); } catch (_) {}
      }
      if (mounted) setState(() { _running = false; });
    }
  }

  @override
  void dispose() {
    _cancelled = true;
    _client?.close(force: true);
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    final progress = _total > 0 ? (_received / _total).clamp(0.0, 1.0).toDouble() : null;
    return PopScope(
      canPop: !_running,
      child: AlertDialog(
        title: Text(nsText(context, 'Téléchargement', 'Download')),
        content: SizedBox(
          width: 460,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(widget.item.name, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 12),
              if (_running) ...[
                LinearProgressIndicator(value: progress),
                const SizedBox(height: 8),
                Text('${(_received / 1048576).toStringAsFixed(1)} Mo${progress != null ? '  ·  ${(progress * 100).round()} %' : ''}'),
                const SizedBox(height: 8),
                Text(nsText(context, 'Laisse cette fenêtre ouverte pendant le transfert.', 'Keep this dialog open during the download.')),
              ] else if (_done)
                Text(nsText(context, 'Enregistré dans Téléchargements NovaStream.', 'Saved to your NovaStream downloads.'))
              else if (_failed)
                Text(nsText(context, 'Téléchargement impossible. Vérifie la connexion et les droits de téléchargement du fournisseur.', 'Download failed. Check your connection and provider permissions.'))
              else
                Text(nsText(context, 'Enregistrer la vidéo sur ce PC pour la regarder sans connexion. Utilise uniquement du contenu dont le téléchargement est autorisé.', 'Save this video for offline viewing. Only download content you are authorized to download.')),
            ],
          ),
        ),
        actions: [
          if (_running)
            TextButton(
              onPressed: _cancelled ? null : () {
                setState(() => _cancelled = true);
                _client?.close(force: true);
              },
              child: Text(nsText(context, 'Annuler', 'Cancel')),
            )
          else ...[
            TextButton(onPressed: () => Navigator.pop(context), child: Text(nsText(context, 'Fermer', 'Close'))),
            if (!_done) FilledButton.icon(onPressed: _download,
              icon: const Icon(Icons.download), label: Text(nsText(context, 'Télécharger', 'Download'))),
          ],
        ],
      ),
    );
  }
}

class OfflineLibraryScreen extends StatefulWidget {
  const OfflineLibraryScreen({super.key});
  @override
  State<OfflineLibraryScreen> createState() => _OfflineLibraryScreenState();
}
class _OfflineLibraryScreenState extends State<OfflineLibraryScreen> {
  late Future<List<File>> _items;
  @override
  void initState() { super.initState(); _items = _load(); }
  Future<List<File>> _load() async {
    final directory = await _library();
    final results = <File>[];
    await for (final item in directory.list(followLinks: false)) {
      if (item is File && _extensions.contains(p.extension(item.path).toLowerCase().replaceFirst('.', ''))) results.add(item);
    }
    results.sort((a, b) => b.lastModifiedSync().compareTo(a.lastModifiedSync()));
    return results;
  }
  String _title(File file) => p.basenameWithoutExtension(file.path).replaceFirst(RegExp(r' - \d{13}$'), '');
  Future<void> _delete(File file) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(nsText(context, 'Supprimer cette vidéo ?', 'Delete this video?')),
        content: Text(_title(file)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(nsText(context, 'Annuler', 'Cancel'))),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(nsText(context, 'Supprimer', 'Delete'))),
        ],
      ),
    );
    if (yes != true || !mounted) return;
    try { await file.delete(); } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(nsText(context, 'Suppression impossible.', 'Unable to delete file.'))));
    }
    if (mounted) setState(() { _items = _load(); });
  }
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(nsText(context, 'Téléchargements', 'Downloads')),
      actions: [IconButton(onPressed: () => setState(() { _items = _load(); }), icon: const Icon(Icons.refresh), tooltip: nsText(context, 'Actualiser', 'Refresh'))],
    ),
    body: FutureBuilder<List<File>>(
      future: _items,
      builder: (context, snap) {
        if (snap.hasError) return Center(child: Text(nsText(context, 'Impossible de lire les fichiers.', 'Unable to read local files.')));
        if (!snap.hasData) return const Center(child: CircularProgressIndicator());
        final files = snap.data!;
        if (files.isEmpty) return Center(child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(nsText(context, 'Aucune vidéo téléchargée. Utilise le bouton de téléchargement dans le lecteur d’un film ou d’un épisode.', 'No downloaded videos. Use the download button in a movie or episode player.'), textAlign: TextAlign.center),
        ));
        return ListView.separated(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          itemCount: files.length,
          separatorBuilder: (_, __) => const Divider(height: 1),
          itemBuilder: (context, index) {
            final file = files[index];
            return ListTile(
              leading: const Icon(Icons.play_circle_outline, size: 36),
              title: Text(_title(file)),
              subtitle: Text(p.extension(file.path).replaceFirst('.', '').toUpperCase()),
              onTap: () => Navigator.push(context, MaterialPageRoute<void>(
                builder: (_) => _OfflinePlayer(file: file, title: _title(file)))),
              trailing: IconButton(icon: const Icon(Icons.delete_outline), onPressed: () => _delete(file), tooltip: nsText(context, 'Supprimer', 'Delete')),
            );
          },
        );
      },
    ),
  );
}
class _OfflinePlayer extends StatefulWidget {
  final File file;
  final String title;
  const _OfflinePlayer({required this.file, required this.title});
  @override
  State<_OfflinePlayer> createState() => _OfflinePlayerState();
}
class _OfflinePlayerState extends State<_OfflinePlayer> {
  late final Player _player;
  late final VideoController _controller;
  StreamSubscription<String>? _errors;
  bool _failed = false;
  @override
  void initState() {
    super.initState();
    _player = Player();
    _controller = VideoController(_player);
    _errors = _player.stream.error.listen((_) { if (mounted) setState(() => _failed = true); });
    _start();
  }
  Future<void> _start() async {
    try { await _player.open(Media(widget.file.uri.toString())); }
    catch (_) { if (mounted) setState(() => _failed = true); }
  }
  @override
  void dispose() {
    _errors?.cancel();
    _player.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.black,
    appBar: AppBar(title: Text(widget.title)),
    body: _failed ? Center(child: Text(nsText(context, 'Impossible de lire cette vidéo.', 'Unable to play this video.'), style: const TextStyle(color: Colors.white)))
      : Center(child: Video(controller: _controller)),
  );
}
