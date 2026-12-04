import 'dart:async';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mock_exam/domain/repositories/lost_found_respository.dart';
import '../../domain/entities/lost_found_item.dart';
import '../../domain/usecases/usecase.dart';

sealed class ItemsEvent extends Equatable {
  const ItemsEvent();
  @override
  List<Object?> get props => [];
}

class WatchItems extends ItemsEvent { const WatchItems(); }
class _ItemsUpdated extends ItemsEvent {
  final List<LostFoundItem> items;
  const _ItemsUpdated(this.items);
  @override
  List<Object?> get props => [items];
}
class _ItemsError extends ItemsEvent {
  final String msg;
  const _ItemsError(this.msg);
  @override
  List<Object?> get props => [msg];
}
class FilterChanged extends ItemsEvent {
  final String? query, category;
  final StatusFilter? status;
  const FilterChanged({this.query, this.category, this.status});
  @override
  List<Object?> get props => [query, category, status];
}
class CreateItem extends ItemsEvent {
  final LostFoundItem item;
  const CreateItem(this.item);
  @override
  List<Object?> get props => [item];
}
class ClaimItem extends ItemsEvent {
  final String itemId, userId;
  const ClaimItem({required this.itemId, required this.userId});
  @override
  List<Object?> get props => [itemId, userId];
}

enum LoadStatus { initial, loading, loaded, failure }
enum StatusFilter { open, claimed }

class ItemsState extends Equatable {
  final LoadStatus loadStatus;
  final List<LostFoundItem> items;
  final String query, category;
  final StatusFilter statusFilter;
  final String? claimingId, error, notice;

  const ItemsState({
    this.loadStatus = LoadStatus.initial,
    this.items = const [],
    this.query = '',
    this.category = 'All',
    this.statusFilter = StatusFilter.open,
    this.claimingId,
    this.error,
    this.notice,
  });

  List<LostFoundItem> get filtered {
    final q = query.trim().toLowerCase();
    return items.where((i) {
      final okStatus = statusFilter == StatusFilter.open
          ? i.status == ItemStatus.open
          : i.status == ItemStatus.claimed;
      final okCat = category == 'All' || i.category == category;
      final okQ = q.isEmpty ||
          i.title.toLowerCase().contains(q) ||
          i.description.toLowerCase().contains(q) ||
          i.location.toLowerCase().contains(q);
      return okStatus && okCat && okQ;
    }).toList();
  }

  ItemsState copyWith({
    LoadStatus? loadStatus,
    List<LostFoundItem>? items,
    String? query,
    String? category,
    StatusFilter? statusFilter,
    String? claimingId,
    bool clearClaiming = false,
    String? error,
    bool clearError = false,
    String? notice,
    bool clearNotice = false,
  }) =>
      ItemsState(
        loadStatus: loadStatus ?? this.loadStatus,
        items: items ?? this.items,
        query: query ?? this.query,
        category: category ?? this.category,
        statusFilter: statusFilter ?? this.statusFilter,
        claimingId: clearClaiming ? null : (claimingId ?? this.claimingId),
        error: clearError ? null : (error ?? this.error),
        notice: clearNotice ? null : (notice ?? this.notice),
      );

  @override
  List<Object?> get props =>
      [loadStatus, items, query, category, statusFilter, claimingId, error, notice];
}

class ItemsBloc extends Bloc<ItemsEvent, ItemsState> {
  final LostFoundRepository _repo;
  final ClaimItemUseCase _claim;
  StreamSubscription? _sub;

  ItemsBloc(this._repo, this._claim) : super(const ItemsState()) {
    on<WatchItems>((_, emit) {
      emit(state.copyWith(loadStatus: LoadStatus.loading, clearError: true));
      _sub?.cancel();
      _sub = _repo.watchItems().listen(
            (list) => add(_ItemsUpdated(list)),
            onError: (e) => add(_ItemsError(e.toString())),
          );
    });
    on<_ItemsUpdated>((e, emit) =>
        emit(state.copyWith(loadStatus: LoadStatus.loaded, items: e.items, clearError: true)));
    on<_ItemsError>((e, emit) =>
        emit(state.copyWith(loadStatus: LoadStatus.failure, error: e.msg)));
    on<FilterChanged>((e, emit) => emit(state.copyWith(
          query: e.query,
          category: e.category,
          statusFilter: e.status,
        )));
    on<CreateItem>((e, emit) async {
      try {
        await _repo.createItem(e.item);
        emit(state.copyWith(notice: 'Posted'));
      } catch (err) {
        emit(state.copyWith(notice: err.toString()));
      }
    });
    on<ClaimItem>((e, emit) async {
      emit(state.copyWith(claimingId: e.itemId, clearNotice: true));
      try {
        await _claim(itemId: e.itemId, userId: e.userId);
        emit(state.copyWith(clearClaiming: true, notice: 'Claimed'));
      } catch (err) {
        emit(state.copyWith(clearClaiming: true, notice: err.toString()));
      }
    });
  }

  @override
  Future<void> close() {
    _sub?.cancel();
    return super.close();
  }
}