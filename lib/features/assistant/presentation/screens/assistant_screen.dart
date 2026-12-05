import 'package:flutter/material.dart';
import 'package:shob_now_app/core/constants/api_endpoints.dart';
import 'package:shob_now_app/core/services/api_client.dart';
import 'package:shob_now_app/core/utils/constants/colors.dart';
import 'package:shob_now_app/core/utils/sizer.dart';

class AssistantScreen extends StatefulWidget {
  const AssistantScreen({super.key});

  @override
  State<AssistantScreen> createState() => _AssistantScreenState();
}

class _AssistantScreenState extends State<AssistantScreen> {
  final _api = ApiClient();
  final _message = TextEditingController();
  final _scroll = ScrollController();
  final List<Map<String, String>> _history = [];
  bool _sending = false;

  @override
  void dispose() {
    _api.close();
    _message.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _message.text.trim();
    if (text.isEmpty || _sending) return;
    setState(() {
      _history.add({'role': 'user', 'text': text});
      _message.clear();
      _sending = true;
    });
    try {
      final historyEnd = _history.length - 1;
      final historyStart = (historyEnd - 8).clamp(0, historyEnd).toInt();
      final response = await _api.post(ApiEndpoints.assistantChat, {
        'message': text,
        'history': _history.sublist(historyStart, historyEnd),
      });
      final data = response is Map ? response['data'] : null;
      final reply = data is Map ? data['reply']?.toString() : null;
      if (reply == null || reply.isEmpty) throw Exception('The assistant did not return a reply.');
      if (mounted) setState(() => _history.add({'role': 'assistant', 'text': reply}));
    } catch (error) {
      if (mounted) {
        setState(() => _history.add({
          'role': 'assistant',
          'text': 'I can’t connect right now. Please try again in a moment. ${error.toString().replaceFirst('Exception: ', '')}',
        }));
      }
    } finally {
      if (mounted) {
        setState(() => _sending = false);
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (_scroll.hasClients) _scroll.animateTo(_scroll.position.maxScrollExtent, duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Beauty assistant'), backgroundColor: AppColors.background, foregroundColor: AppColors.ink, elevation: 0),
    body: SafeArea(child: Column(children: [
      Container(width: double.infinity, margin: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 10.h), padding: EdgeInsets.all(14.r), decoration: BoxDecoration(color: AppColors.primaryLight, borderRadius: BorderRadius.circular(16.r)), child: Text('Ask about skincare routines or products. Suggestions are not a medical diagnosis.', style: TextStyle(color: AppColors.primaryDeep, fontSize: 11.sp, height: 1.35))),
      Expanded(child: _history.isEmpty
        ? Center(child: Padding(padding: EdgeInsets.all(28.r), child: Column(mainAxisSize: MainAxisSize.min, children: [Icon(Icons.auto_awesome_rounded, size: 42.r, color: AppColors.primary), 12.verticalSpace, Text('What would you like help with?', textAlign: TextAlign.center, style: TextStyle(color: AppColors.ink, fontSize: 17.sp, fontWeight: FontWeight.w800)), 7.verticalSpace, Text('Tell us your skin type, concern, or the kind of product you are looking for.', textAlign: TextAlign.center, style: TextStyle(color: AppColors.muted, fontSize: 12.sp))])))
        : ListView.builder(controller: _scroll, padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 130.h), itemCount: _history.length, itemBuilder: (context, index) {
          final item = _history[index];
          final mine = item['role'] == 'user';
          return Align(alignment: mine ? Alignment.centerRight : Alignment.centerLeft, child: Container(margin: EdgeInsets.only(bottom: 10.h), padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 11.h), constraints: BoxConstraints(maxWidth: 300.w), decoration: BoxDecoration(color: mine ? AppColors.primary : Colors.white, borderRadius: BorderRadius.circular(16.r), border: mine ? null : Border.all(color: AppColors.divider)), child: Text(item['text'] ?? '', style: TextStyle(color: mine ? Colors.white : AppColors.text, fontSize: 12.sp, height: 1.4))));
        })),
      if (_sending) Padding(padding: EdgeInsets.fromLTRB(20.w, 4.h, 20.w, 8.h), child: const LinearProgressIndicator(color: AppColors.primary, minHeight: 2)),
      Padding(padding: EdgeInsets.fromLTRB(14.w, 8.h, 14.w, 12.h), child: Row(children: [Expanded(child: TextField(controller: _message, minLines: 1, maxLines: 4, textInputAction: TextInputAction.send, onSubmitted: (_) => _send(), decoration: InputDecoration(hintText: 'Ask a beauty question', filled: true, fillColor: Colors.white, contentPadding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h), border: OutlineInputBorder(borderRadius: BorderRadius.circular(16.r), borderSide: const BorderSide(color: AppColors.divider)), enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16.r), borderSide: const BorderSide(color: AppColors.divider))))), 8.horizontalSpace, IconButton.filled(onPressed: _sending ? null : _send, style: IconButton.styleFrom(backgroundColor: AppColors.primary), icon: const Icon(Icons.arrow_upward_rounded, color: Colors.white))]))
    ])),
  );
}
