import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/lost_found_item.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/items_bloc.dart';

class AddItemPage extends StatefulWidget {
  const AddItemPage({super.key});
  @override
  State<AddItemPage> createState() => _AddItemPageState();
}

class _AddItemPageState extends State<AddItemPage> {
  final _key = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _desc = TextEditingController();
  final _loc = TextEditingController();
  String _cat = 'ID Cards';
  ItemType _type = ItemType.lost;

  @override
  void dispose() {
    _title.dispose();
    _desc.dispose();
    _loc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final uid = context.read<AuthBloc>().state.userId ?? '';
    return Scaffold(
      appBar: AppBar(title: const Text('New Post')),
      body: Form(
        key: _key,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            SegmentedButton<ItemType>(
              segments: const [
                ButtonSegment(value: ItemType.lost, label: Text('Lost')),
                ButtonSegment(value: ItemType.found, label: Text('Found')),
              ],
              selected: {_type},
              onSelectionChanged: (s) => setState(() => _type = s.first),
            ),
            TextFormField(
              controller: _title,
              decoration: const InputDecoration(labelText: 'Title'),
              validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
            ),
            TextFormField(
              controller: _desc,
              decoration: const InputDecoration(labelText: 'Description'),
              validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
            ),
            DropdownButtonFormField<String>(
              initialValue: _cat,
              items: const ['ID Cards', 'Bottles', 'Chargers', 'Umbrellas', 'Other']
                  .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                  .toList(),
              onChanged: (v) => setState(() => _cat = v ?? _cat),
            ),
            TextFormField(
              controller: _loc,
              decoration: const InputDecoration(labelText: 'Location'),
              validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () {
                if (!_key.currentState!.validate()) return;
                context.read<ItemsBloc>().add(CreateItem(LostFoundItem(
                      id: '',
                      title: _title.text,
                      description: _desc.text,
                      category: _cat,
                      location: _loc.text,
                      type: _type,
                      status: ItemStatus.open,
                      creatorId: uid,
                    )));
                Navigator.pop(context);
              },
              child: const Text('Post'),
            ),
          ],
        ),
      ),
    );
  }
}