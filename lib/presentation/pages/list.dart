import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/items_bloc.dart';
import '../widgets/item.dart';
import 'add_itwm.dart';
import 'item_detail.dart';

class LostFoundListPage extends StatelessWidget {
  const LostFoundListPage({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = context.read<AuthBloc>().state.userId ?? '';
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lost & Found'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => context.read<AuthBloc>().add(const AuthSignedOut()),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AddItemPage())),
        child: const Icon(Icons.add),
      ),
      body: BlocConsumer<ItemsBloc, ItemsState>(
        listener: (context, s) {
          if (s.notice != null) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(s.notice!)));
          }
        },
        builder: (context, s) {
          if (s.loadStatus == LoadStatus.loading || s.loadStatus == LoadStatus.initial) {
            return const Center(child: CircularProgressIndicator());
          }
          if (s.loadStatus == LoadStatus.failure) {
            return Center(child: Text(s.error ?? 'Error'));
          }
          final list = s.filtered;
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(8),
                child: TextField(
                  decoration: const InputDecoration(hintText: 'Search', prefixIcon: Icon(Icons.search)),
                  onChanged: (q) => context.read<ItemsBloc>().add(FilterChanged(query: q)),
                ),
              ),
              Row(
                children: [
                  const SizedBox(width: 8),
                  SegmentedButton<StatusFilter>(
                    segments: const [
                      ButtonSegment(value: StatusFilter.open, label: Text('Open')),
                      ButtonSegment(value: StatusFilter.claimed, label: Text('Claimed')),
                    ],
                    selected: {s.statusFilter},
                    onSelectionChanged: (v) => context.read<ItemsBloc>().add(FilterChanged(status: v.first)),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: DropdownButton<String>(
                      isExpanded: true,
                      value: s.category,
                      items: const ['All', 'ID Cards', 'Bottles', 'Chargers', 'Umbrellas', 'Other']
                          .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                          .toList(),
                      onChanged: (c) => context.read<ItemsBloc>().add(FilterChanged(category: c)),
                    ),
                  ),
                ],
              ),
              Expanded(
                child: list.isEmpty
                    ? const Center(child: Text('No items'))
                    : ListView.builder(
                        itemCount: list.length,
                        itemBuilder: (_, i) {
                          final item = list[i];
                          return ItemCard(
                            item: item,
                            claiming: s.claimingId == item.id,
                            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ItemDetailPage(item: item))),
                            onClaim: () => context.read<ItemsBloc>().add(ClaimItem(itemId: item.id, userId: uid)),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}