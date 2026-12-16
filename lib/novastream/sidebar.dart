import 'package:flutter/material.dart';
import 'offline.dart';

class NovaSidebar extends StatelessWidget {
  final List<IconData> icons;
  final List<String> labels;
  final int selected;
  final ValueChanged<int> onSelect;
  const NovaSidebar({super.key, required this.icons, required this.labels, required this.selected, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: 227,
      color: scheme.surface,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(children: [
                ClipRRect(borderRadius: BorderRadius.circular(10), child: Image.asset('assets/logo.png', width: 42, height: 42)),
                const SizedBox(width: 11),
                Text('NovaStream', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
              ]),
              const SizedBox(height: 32),
              Expanded(child: ListView.separated(
                itemCount: labels.length,
                separatorBuilder: (_, __) => const SizedBox(height: 5),
                itemBuilder: (context, index) {
                  final active = selected == index;
                  return Material(
                    color: active ? scheme.primaryContainer : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () => onSelect(index),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 14),
                        child: Row(children: [
                          Icon(icons[index], size: 23, color: active ? scheme.onPrimaryContainer : scheme.onSurfaceVariant),
                          const SizedBox(width: 12),
                          Expanded(child: Text(labels[index], maxLines: 2, overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                              color: active ? scheme.onPrimaryContainer : scheme.onSurface))),
                        ]),
                      ),
                    ),
                  );
                },
              )),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () => openOfflineLibrary(context),
                icon: const Icon(Icons.download_outlined, size: 20),
                label: Text(nsText(context, 'Téléchargements', 'Downloads')),
                style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
