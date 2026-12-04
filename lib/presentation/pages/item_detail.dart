import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/lost_found_item.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/items_bloc.dart';

class ItemDetailPage extends StatelessWidget {
  final LostFoundItem item;
  const ItemDetailPage({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final uid = context.read<AuthBloc>().state.userId ?? '';
    return Scaffold(
      appBar: AppBar(title: Text(item.title)),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${item.type.name.toUpperCase()} · ${item.status.name.toUpperCase()}'),
            Text('${item.category} · ${item.location}'),
            const SizedBox(height: 12),
            Text(item.description),
            const Spacer(),
            if (!item.isClaimed)
              FilledButton(
                onPressed: () {
                  context.read<ItemsBloc>().add(ClaimItem(itemId: item.id, userId: uid));
                  Navigator.pop(context);
                },
                child: const Text('Claim'),
              ),
          ],
        ),
      ),
    );
  }
}