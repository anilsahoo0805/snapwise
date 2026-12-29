import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/asset.dart';
import '../models/cleanup_category.dart';
import '../providers/app_provider.dart';

class TriageScreen extends ConsumerStatefulWidget {
  final CleanupCategory category;
  const TriageScreen({super.key, required this.category});

  @override
  ConsumerState<TriageScreen> createState() => _TriageScreenState();
}

class _TriageScreenState extends ConsumerState<TriageScreen> {
  late List<CleanupGroup> _groups;
  int _index = 0;
  final List<String> _toTrash = [];
  final List<String> _history = [];
  Offset _dragOffset = Offset.zero;
  bool _isDragging = false;

  @override
  void initState() {
    super.initState();
    _groups = List.from(widget.category.groups);
  }

  CleanupGroup? get _current =>
      _index < _groups.length ? _groups[_index] : null;

  Asset get _primaryAsset => _current!.assets[_current!.suggestedKeepIndex];

  void _trash() {
    final group = _current;
    if (group == null) return;
    final ids = group.assets.map((a) => a.id).toList();
    // trash all except the suggested keep
    final toDelete = ids
        .asMap()
        .entries
        .where((e) => e.key != group.suggestedKeepIndex)
        .map((e) => e.value)
        .toList();
    _toTrash.addAll(toDelete);
    if (toDelete.isNotEmpty) _history.add(toDelete.first);
    setState(() { _index++; _dragOffset = Offset.zero; });
  }

  void _keep() {
    if (_current == null) return;
    _history.add('keep');
    setState(() { _index++; _dragOffset = Offset.zero; });
  }

  void _undo() {
    if (_history.isEmpty || _index == 0) return;
    final last = _history.removeLast();
    if (last != 'keep') _toTrash.remove(last);
    setState(() { _index--; });
  }

  void _finish() {
    context.pushReplacement('/summary', extra: {
      'trashIds': _toTrash,
      'kept': _index - _toTrash.length,
      'deleted': _toTrash.length,
    });
  }

  double get _dragFraction => (_dragOffset.dx / 200).clamp(-1.0, 1.0);

  @override
  Widget build(BuildContext context) {
    final client = ref.read(immichClientProvider);
    if (client == null) return const SizedBox.shrink();

    return Scaffold(
      backgroundColor: const Color(0xFF0F0F0F),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F0F0F),
        title: Text(widget.category.title,
            style: const TextStyle(color: Colors.white)),
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.grey),
          onPressed: () => context.pop(),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Text('${_groups.length - _index} left',
                  style: TextStyle(color: Colors.grey[400])),
            ),
          ),
        ],
      ),
      body: _current == null
          ? _buildDone()
          : _buildCard(client.thumbnailUrl(_primaryAsset.id)),
    );
  }

  Widget _buildCard(String imageUrl) {
    final fraction = _dragFraction;
    final angle = fraction * 0.15;
    final showDelete = fraction < -0.2;
    final showKeep = fraction > 0.2;

    return Stack(
      children: [
        GestureDetector(
          onPanStart: (_) => setState(() => _isDragging = true),
          onPanUpdate: (d) =>
              setState(() => _dragOffset += d.delta),
          onPanEnd: (_) {
            setState(() => _isDragging = false);
            if (_dragFraction < -0.5) {
              _trash();
            } else if (_dragFraction > 0.5) {
              _keep();
            } else {
              setState(() => _dragOffset = Offset.zero);
            }
          },
          child: AnimatedContainer(
            duration: _isDragging
                ? Duration.zero
                : const Duration(milliseconds: 200),
            transform: Matrix4.identity()
              ..translateByDouble(_dragOffset.dx, _dragOffset.dy * 0.3, 0, 0)
              ..rotateZ(angle),
            transformAlignment: Alignment.center,
            child: Stack(
              alignment: Alignment.center,
              children: [
                _PhotoCard(imageUrl: imageUrl, asset: _primaryAsset),
                if (showDelete)
                  _DecisionOverlay(label: 'DELETE', color: Colors.red,
                      opacity: (-fraction - 0.2).clamp(0.0, 1.0)),
                if (showKeep)
                  _DecisionOverlay(label: 'KEEP', color: Colors.green,
                      opacity: (fraction - 0.2).clamp(0.0, 1.0)),
              ],
            ),
          ),
        ),
        Positioned(
          bottom: 40,
          left: 0,
          right: 0,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _ActionButton(
                icon: Icons.delete_outline,
                label: 'Delete',
                color: Colors.red,
                onTap: _trash,
              ),
              if (_history.isNotEmpty)
                _ActionButton(
                  icon: Icons.undo,
                  label: 'Undo',
                  color: Colors.grey,
                  onTap: _undo,
                ),
              _ActionButton(
                icon: Icons.check,
                label: 'Keep',
                color: Colors.green,
                onTap: _keep,
              ),
            ],
          ),
        ),
        if (_current!.assets.length > 1)
          Positioned(
            bottom: 120,
            left: 0,
            right: 0,
            child: Center(
              child: Text(
                '${_current!.assets.length} similar photos',
                style: TextStyle(color: Colors.grey[500], fontSize: 13),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildDone() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('All done! 🎉',
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text('${_toTrash.length} photos ready to delete',
              style: TextStyle(color: Colors.grey[400])),
          const SizedBox(height: 32),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: Colors.black,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
            ),
            onPressed: _finish,
            child: const Text('See Summary',
                style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}

class _PhotoCard extends StatelessWidget {
  final String imageUrl;
  final Asset asset;

  const _PhotoCard({required this.imageUrl, required this.asset});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 160),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          children: [
            CachedNetworkImage(
              imageUrl: imageUrl,
              width: double.infinity,
              height: double.infinity,
              fit: BoxFit.cover,
              placeholder: (_, __) => Container(color: const Color(0xFF1C1C1C)),
              errorWidget: (_, __, ___) =>
                  const Icon(Icons.broken_image, color: Colors.grey),
            ),
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [
                      Colors.black.withOpacity(0.7),
                      Colors.transparent
                    ],
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(asset.displaySize,
                        style: const TextStyle(
                            color: Colors.white, fontSize: 13)),
                    Text(
                      '${asset.fileCreatedAt.year}-'
                      '${asset.fileCreatedAt.month.toString().padLeft(2, '0')}-'
                      '${asset.fileCreatedAt.day.toString().padLeft(2, '0')}',
                      style: const TextStyle(
                          color: Colors.white70, fontSize: 13),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DecisionOverlay extends StatelessWidget {
  final String label;
  final Color color;
  final double opacity;

  const _DecisionOverlay(
      {required this.label, required this.color, required this.opacity});

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 160),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Container(
            color: color.withValues(alpha: opacity * 0.4),
            alignment: Alignment.center,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                border: Border.all(color: color.withValues(alpha: 1.0), width: 3),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(label,
                  style: TextStyle(
                      color: color,
                      fontSize: 32,
                      fontWeight: FontWeight.bold)),
            ),
          ),
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ActionButton(
      {required this.icon,
      required this.label,
      required this.color,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              shape: BoxShape.circle,
              border: Border.all(color: color.withValues(alpha: 0.5)),
            ),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(height: 6),
          Text(label,
              style: TextStyle(color: color, fontSize: 12)),
        ],
      ),
    );
  }
}
