import '../../data/models/chat_model.dart';

abstract class ChatsState {}

class ChatsInitial extends ChatsState {}

class ChatsLoading extends ChatsState {}

class ChatsLoaded extends ChatsState {
  ChatsLoaded({
    required this.all,
    this.filter = ChatsFilter.all,
    this.query = '',
  });

  final List<ChatModel> all;
  final ChatsFilter filter;
  final String query;

  /// Derived list: [all] filtered by [filter] and [query].
  List<ChatModel> get filtered {
    var list = all;

    switch (filter) {
      case ChatsFilter.interviewRequests:
        list = list.where((c) => c.isInterviewRequest).toList();
      case ChatsFilter.companies:
        list = list.where((c) => c.isCompany).toList();
      case ChatsFilter.groups:
        list = list.where((c) => c.isGroup).toList();
      case ChatsFilter.unread:
        list = list.where((c) => c.hasUnread).toList();
      case ChatsFilter.all:
        break;
    }

    if (query.isNotEmpty) {
      final q = query.toLowerCase();
      list = list
          .where((c) => c.participantName.toLowerCase().contains(q))
          .toList();
    }

    return list;
  }

  ChatsLoaded copyWith({
    List<ChatModel>? all,
    ChatsFilter? filter,
    String? query,
  }) =>
      ChatsLoaded(
        all: all ?? this.all,
        filter: filter ?? this.filter,
        query: query ?? this.query,
      );
}

class ChatsError extends ChatsState {
  ChatsError(this.message);
  final String message;
}
