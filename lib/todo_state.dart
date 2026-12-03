import 'package:offline_storage/todo.dart';

class TodoState {
  final List<Todo> todos;
  const TodoState({this.todos = const []});

  TodoState copyWith({List<Todo>? todos}) =>
      TodoState(todos: todos ?? this.todos);
}