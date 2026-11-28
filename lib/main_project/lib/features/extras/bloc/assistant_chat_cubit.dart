import 'dart:convert';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../data/medical_store.dart';
import '../core/assistant_responder.dart';

class AssistantChatState {
  const AssistantChatState({this.messages = const [], this.pending = 0});

  final List<ChatMessage> messages;
  final int pending;
}

class AssistantChatCubit extends Cubit<AssistantChatState> {
  AssistantChatCubit._() : super(const AssistantChatState());
  static final AssistantChatCubit instance = AssistantChatCubit._();

  String? _account;
  int _generation = 0;

  Future<void> loadFor(String email) async {
    final generation = ++_generation;
    _account = email.trim().toLowerCase();
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('assistant_chat_${_account!}');
    if (generation != _generation) return;
    if (raw == null) {
      emit(const AssistantChatState());
      return;
    }
    try {
      final messages = (jsonDecode(raw) as List)
          .map((item) =>
              ChatMessage.fromJson(Map<String, dynamic>.from(item as Map)))
          .toList();
      emit(AssistantChatState(messages: List.unmodifiable(messages)));
    } catch (_) {
      emit(const AssistantChatState());
    }
  }

  Future<void> send(String question) async {
    final text = question.trim();
    if (text.isEmpty) return;
    final generation = _generation;
    emit(AssistantChatState(
      messages: List.unmodifiable([...state.messages, ChatMessage.user(text)]),
      pending: state.pending + 1,
    ));
    _persist();
    await Future<void>.delayed(const Duration(milliseconds: 400));
    if (isClosed || generation != _generation) return;
    final medical = MedicalStore.instance.state;
    final answer = AssistantResponder.reply(
      text,
      allergies:
          medical.allergies.map((a) => '${a.name} (${a.severity})').toList(),
      conditions: medical.conditions,
    );
    emit(AssistantChatState(
      messages: List.unmodifiable([...state.messages, answer]),
      pending: state.pending > 0 ? state.pending - 1 : 0,
    ));
    _persist();
  }

  void retry(ChatMessage failed) {
    final next = _copyMessages();
    final index = state.messages.indexOf(failed);
    if (index >= 0) next[index].resolved = true;
    next.add(AssistantResponder.lowConfidenceReply());
    emit(AssistantChatState(
        messages: List.unmodifiable(next), pending: state.pending));
    _persist();
  }

  void feedback(ChatMessage target, bool useful) {
    final next = _copyMessages();
    final index = state.messages.indexOf(target);
    if (index < 0) return;
    next[index].helpful = useful;
    emit(AssistantChatState(
        messages: List.unmodifiable(next), pending: state.pending));
    _persist();
  }

  Future<void> clear() async {
    _generation++;
    emit(const AssistantChatState());
    await _persist();
  }

  void clearSession() {
    _generation++;
    _account = null;
    emit(const AssistantChatState());
  }

  List<ChatMessage> _copyMessages() => state.messages
      .map((message) => ChatMessage.fromJson(message.toJson()))
      .toList();

  Future<void> _persist() async {
    final account = _account;
    if (account == null) return;
    final payload =
        jsonEncode(state.messages.map((message) => message.toJson()).toList());
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString('assistant_chat_$account', payload);
  }
}
