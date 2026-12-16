import 'package:another_iptv_player/l10n/localization_extension.dart';
import 'package:flutter/material.dart';

class PlaylistLoadingState extends StatelessWidget {
  const PlaylistLoadingState({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(),
          SizedBox(height: 16),
          Text(context.loc.loading_playlists),
        ],
      ),
    );
  }
}

class PlaylistErrorState extends StatelessWidget {
  final String error;
  final VoidCallback onRetry;

  const PlaylistErrorState({
    super.key,
    required this.error,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text(
              context.loc.error_occurred,
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              error,
              style: const TextStyle(color: Colors.red),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: Text(context.loc.try_again),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class PlaylistEmptyState extends StatelessWidget {
  final VoidCallback onCreatePlaylist;
  const PlaylistEmptyState({super.key, required this.onCreatePlaylist});

  @override
  Widget build(BuildContext context) {
    final french = Localizations.localeOf(context).languageCode == 'fr';
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 34),
                decoration: BoxDecoration(
                  color: const Color(0xFF102C40),
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(color: const Color(0xFF245167)),
                ),
                child: Column(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: Image.asset('assets/logo.png', width: 100, height: 100),
                    ),
                    const SizedBox(height: 18),
                    const Text('NovaStream', style: TextStyle(
                      fontSize: 38, fontWeight: FontWeight.w700, color: Colors.white)),
                    const SizedBox(height: 8),
                    Text(french ? 'Ta télévision, tes films et tes séries au même endroit.'
                      : 'Your live TV, movies and series in one place.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 17, color: Color(0xFFC1DCE7))),
                    const SizedBox(height: 24),
                    const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Icon(Icons.live_tv, color: Color(0xFF71DDEB), size: 28),
                      SizedBox(width: 24),
                      Icon(Icons.movie_outlined, color: Color(0xFF71DDEB), size: 28),
                      SizedBox(width: 24),
                      Icon(Icons.video_library_outlined, color: Color(0xFF71DDEB), size: 28),
                    ]),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Text(context.loc.empty_playlist_message,
                textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyLarge),
              const SizedBox(height: 22),
              FilledButton.icon(
                onPressed: onCreatePlaylist,
                icon: const Icon(Icons.add),
                label: Text(context.loc.empty_playlist_button),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 17)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
