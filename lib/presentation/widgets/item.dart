import 'package:flutter/material.dart';
import '../../domain/entities/lost_found_item.dart';

class ItemCard extends StatelessWidget {
  final LostFoundItem item;
  final bool claiming;
  final VoidCallback onTap;
  final VoidCallback? onClaim;

  const ItemCard({
    super.key,
    required this.item,
    required this.claiming,
    required this.onTap,
    this.onClaim,
  });

  @override
  Widget build(BuildContext context) {
    final claimed = item.isClaimed;
    return Card(
      color: claimed ? Theme.of(context).colorScheme.surfaceContainerHighest : null,
      child: ListTile(
        onTap: onTap,
        title: Text(
          item.title,
          style: TextStyle(decoration: claimed ? TextDecoration.lineThrough : null),
        ),
        subtitle: Text('${item.category} · ${item.location}\n${item.description}'),
        isThreeLine: true,
        trailing: claimed
            ? const Chip(label: Text('CLAIMED'))
            : claiming
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                : FilledButton(onPressed: onClaim, child: const Text('Claim')),
      ),
    );
  }
}