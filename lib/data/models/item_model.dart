import '../../domain/entities/lost_found_item.dart';

class ItemModel {
  static LostFoundItem fromMap(String id, Map<String, dynamic> m) => LostFoundItem(
        id: id,
        title: (m['title'] ?? '') as String,
        description: (m['description'] ?? '') as String,
        category: (m['category'] ?? 'General') as String,
        location: (m['location'] ?? '') as String,
        type: m['type'] == 'found' ? ItemType.found : ItemType.lost,
        status: m['status'] == 'claimed' ? ItemStatus.claimed : ItemStatus.open,
        creatorId: (m['creatorId'] ?? '') as String,
        claimedById: m['claimedById'] as String?,
      );

  static Map<String, dynamic> toMap(LostFoundItem item) => {
        'title': item.title.trim(),
        'description': item.description.trim(),
        'category': item.category.trim(),
        'location': item.location.trim(),
        'type': item.type.name,
        'status': ItemStatus.open.name,
        'creatorId': item.creatorId,
        'claimedById': null,
      };
}