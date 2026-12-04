import 'package:equatable/equatable.dart';

enum ItemType { lost, found }

enum ItemStatus { open, claimed }

class LostFoundItem extends Equatable {
  final String id;
  final String title;
  final String description;
  final String category;
  final String location;
  final ItemType type;
  final ItemStatus status;
  final String creatorId;
  final String? claimedById;

  const LostFoundItem({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.location,
    required this.type,
    required this.status,
    required this.creatorId,
    this.claimedById,
  });

  bool get isClaimed => status == ItemStatus.claimed;

 @override
  List<Object?> get props =>
      [id, title, description, category, location, type, status, creatorId, claimedById];
}