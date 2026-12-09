import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../data/medical_store.dart';
import '../core/assistant_responder.dart';
import '../core/assistant_llm.dart';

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
    emit(AssistantChatState(
      messages: List.unmodifiable([...state.messages, ChatMessage.user(text)]),
      pending: state.pending + 1,
    ));
    _persist();
    await _answer(text);
  }

  Future<void> _answer(String text) async {
    final generation = _generation;
    final medical = MedicalStore.instance.state;
    final allergies =
        medical.allergies.map((a) => '${a.name} (${a.severity})').toList();
    final conditions = medical.conditions;

    // شبكة أمان: الطوارئ بتظهر فوراً حتى من غير نت (الكود القديم لسه بيكشفها)
    final local = AssistantResponder.reply(text,
        allergies: allergies, conditions: conditions);
    ChatMessage answer;
    if (local.kind == ReplyKind.emergency) {
      answer = local;
    } else {
      try {
        answer = await AssistantLlm.ask(text,
            allergies: allergies, conditions: conditions);
      } catch (e) {
        debugPrint('ASSISTANT ERROR: $e');
        answer = ChatMessage.assistant(
          'Could not reach the assistant. Check your connection and try again.',
          kind: ReplyKind.error,
        );
      }
    }
    if (isClosed || generation != _generation) return;
    emit(AssistantChatState(
      messages: List.unmodifiable([...state.messages, answer]),
      pending: state.pending > 0 ? state.pending - 1 : 0,
    ));
    _persist();
  }

  void retry(ChatMessage failed) {
    final index = state.messages.indexOf(failed);
    if (index <= 0 || !state.messages[index - 1].isUser) return;
    final question = state.messages[index - 1].text;
    final next = _copyMessages();
    next[index].resolved = true;
    emit(AssistantChatState(
        messages: List.unmodifiable(next), pending: state.pending + 1));
    _persist();
    _answer(question);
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
