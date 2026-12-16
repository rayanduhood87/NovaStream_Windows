import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../models/content_type.dart';
import '../models/playlist_content_model.dart';
import '../models/playlist_model.dart';
import '../services/app_state.dart';
import '../services/event_bus.dart';
import '../services/player_state.dart';
import 'offline.dart' show nsText;

String _decodeText(Object? value) {
  final raw = value?.toString() ?? '';
  if (raw.isEmpty) return '';
  try {
    final decoded = utf8.decode(base64.decode(base64.normalize(raw)));
    if (decoded.isNotEmpty && !decoded.contains(RegExp(r'[\x00-\x08\x0B\x0C\x0E-\x1F]'))) return decoded;
  } catch (_) {}
  return raw;
}

String _time(BuildContext context, Map<String, dynamic> data, String key) {
  final numValue = int.tryParse(data['${key}_timestamp']?.toString() ?? '');
  DateTime? dt;
  if (numValue != null && numValue > 0) {
    dt = DateTime.fromMillisecondsSinceEpoch(numValue * 1000, isUtc: true).toLocal();
  } else {
    dt = DateTime.tryParse(data[key]?.toString() ?? '')?.toLocal();
  }
  if (dt == null) return '';
  return MaterialLocalizations.of(context).formatTimeOfDay(TimeOfDay.fromDateTime(dt), alwaysUse24HourFormat: true);
}

Future<List<Map<String, dynamic>>> _getGuide(Playlist playlist, ContentItem content) async {
  final url = playlist.url;
  if (url == null || playlist.username == null || playlist.password == null) return [];
  final base = url.replaceFirst(RegExp(r'/+$'), '');
  final endpoint = Uri.parse('$base/player_api.php').replace(queryParameters: {
    'username': playlist.username!,
    'password': playlist.password!,
    'action': 'get_short_epg',
    'stream_id': content.liveStream?.streamId ?? content.id,
    'limit': '8',
  });
  final response = await http.get(endpoint).timeout(const Duration(seconds: 15));
  if (response.statusCode != 200) throw const FormatException('EPG unavailable');
  final data = jsonDecode(utf8.decode(response.bodyBytes));
  if (data is! Map || data['epg_listings'] is! List) return [];
  return (data['epg_listings'] as List)
      .whereType<Map>()
      .map((item) => Map<String, dynamic>.from(item))
      .toList();
}

class VideoGuideButton extends StatefulWidget {
  const VideoGuideButton({super.key});
  @override
  State<VideoGuideButton> createState() => _VideoGuideButtonState();
}

class _VideoGuideButtonState extends State<VideoGuideButton> {
  StreamSubscription<ContentItem>? _sub;
  @override
  void initState() {
    super.initState();
    _sub = EventBus().on<ContentItem>('player_content_item').listen((_) {
      if (mounted) setState(() {});
    });
  }
  @override
  void dispose() { _sub?.cancel(); super.dispose(); }
  @override
  Widget build(BuildContext context) {
    final item = PlayerState.currentContent;
    final playlist = AppState.currentPlaylist;
    if (item == null || playlist == null || playlist.type != PlaylistType.xtream ||
      item.contentType != ContentType.liveStream) return const SizedBox.shrink();
    return IconButton(
      icon: const Icon(Icons.calendar_today_outlined, color: Colors.white),
      tooltip: nsText(context, 'Programme TV', 'TV schedule'),
      onPressed: () {
        final programs = _getGuide(playlist, item);
        showDialog<void>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(item.name),
            content: SizedBox(
              width: 530,
              height: 370,
              child: FutureBuilder<List<Map<String, dynamic>>>(
                future: programs,
                builder: (context, snap) {
                  if (snap.hasError) return Center(child: Text(nsText(context, 'Guide TV indisponible chez ce fournisseur.', 'TV schedule unavailable from this provider.')));
                  if (!snap.hasData) return const Center(child: CircularProgressIndicator());
                  final entries = snap.data!;
                  if (entries.isEmpty) return Center(child: Text(nsText(context, 'Aucun programme disponible.', 'No programmes available.')));
                  return ListView.separated(
                    itemCount: entries.length,
                    separatorBuilder: (_, __) => const Divider(),
                    itemBuilder: (context, index) {
                      final row = entries[index];
                      final title = _decodeText(row['title']);
                      final desc = _decodeText(row['description']);
                      final start = _time(context, row, 'start');
                      final end = _time(context, row, 'stop').isNotEmpty ? _time(context, row, 'stop') : _time(context, row, 'end');
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Text('$start\n$end', textAlign: TextAlign.center),
                        title: Text(title.isEmpty ? nsText(context, 'Programme', 'Programme') : title),
                        subtitle: desc.isEmpty ? null : Text(desc, maxLines: 3, overflow: TextOverflow.ellipsis),
                      );
                    },
                  );
                },
              ),
            ),
            actions: [TextButton(onPressed: () => Navigator.pop(context), child: Text(nsText(context, 'Fermer', 'Close')))],
          ),
        );
      },
    );
  }
}
