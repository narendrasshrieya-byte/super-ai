import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

void main() => runApp(const SuperAIApp());

class SuperAIApp extends StatelessWidget {
  const SuperAIApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'SUPER AI',
    theme: ThemeData.dark().copyWith(
      scaffoldBackgroundColor: const Color(0xFF090D18),
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF6C63FF), brightness: Brightness.dark),
    ),
    home: const ChatPage(),
  );
}

class ChatPage extends StatefulWidget {
  const ChatPage({super.key});
  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final _controller = TextEditingController();
  final _scroll = ScrollController();
  final _speech = stt.SpeechToText();
  final _tts = FlutterTts();
  final List<Map<String, String>> _messages = [
    {'role': 'assistant', 'text': 'नमस्ते! मैं SUPER AI हूँ। आप हिंदी या English में बात कर सकते हैं। अभी यह शुरुआती डेमो है।'}
  ];
  bool _hindi = true;
  bool _listening = false;

  Future<void> _speak(String text) async {
    await _tts.setLanguage(_hindi ? 'hi-IN' : 'en-US');
    await _tts.speak(text);
  }

  Future<void> _listen() async {
    final available = await _speech.initialize();
    if (!available) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Speech service उपलब्ध नहीं है। Android में microphone permission और speech service जाँचें.')));
      return;
    }
    setState(() => _listening = true);
    await _speech.listen(
      localeId: _hindi ? 'hi_IN' : 'en_US',
      onResult: (result) {
        setState(() => _controller.text = result.recognizedWords);
      },
    );
  }

  Future<void> _send() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _messages.add({'role': 'user', 'text': text});
      _messages.add({'role': 'assistant', 'text': _hindi
        ? 'आपका संदेश मिल गया। यह SUPER AI का शुरुआती डेमो है; असली AI जवाबों के लिए सुरक्षित सर्वर/API जोड़ना बाकी है।'
        : 'Message received. This is an early SUPER AI demo; a secure server/API is still needed for real AI answers.'});
      _controller.clear();
      _listening = false;
    });
    await _speech.stop();
    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) _scroll.animateTo(_scroll.position.maxScrollExtent,
        duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _scroll.dispose();
    _speech.stop();
    _tts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Row(children: [
        Icon(Icons.auto_awesome, color: Color(0xFF9D96FF)),
        SizedBox(width: 9),
        Text('SUPER AI', style: TextStyle(fontWeight: FontWeight.bold)),
      ]),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 12),
          child: DropdownButton<bool>(
            value: _hindi, underline: const SizedBox(),
            items: const [
              DropdownMenuItem(value: true, child: Text('हिंदी')),
              DropdownMenuItem(value: false, child: Text('English')),
            ],
            onChanged: (v) => setState(() => _hindi = v ?? true),
          ),
        )
      ],
    ),
    body: Column(children: [
      Container(
        margin: const EdgeInsets.fromLTRB(16, 12, 16, 8),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [Color(0xFF25205A), Color(0xFF142B48)]),
          borderRadius: BorderRadius.circular(18),
        ),
        child: const Row(children: [
          Icon(Icons.bolt, size: 30, color: Colors.amber),
          SizedBox(width: 10),
          Expanded(child: Text('Your all-in-one AI assistant', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600))),
        ]),
      ),
      Expanded(
        child: ListView.builder(
          controller: _scroll, padding: const EdgeInsets.all(16),
          itemCount: _messages.length,
          itemBuilder: (context, i) {
            final m = _messages[i];
            final isUser = m['role'] == 'user';
            return Align(
              alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
              child: Container(
                constraints: const BoxConstraints(maxWidth: 310),
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: isUser ? const Color(0xFF5148C8) : const Color(0xFF192235),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(m['text'] ?? ''),
                  if (!isUser) Align(
                    alignment: Alignment.centerRight,
                    child: IconButton(
                      visualDensity: VisualDensity.compact,
                      icon: const Icon(Icons.volume_up, size: 19),
                      onPressed: () => _speak(m['text'] ?? ''),
                    ),
                  )
                ]),
              ),
            );
          },
        ),
      ),
      SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
          child: Row(children: [
            IconButton.filledTonal(
              onPressed: () async {
                if (_listening) {
                  await _speech.stop();
                  setState(() => _listening = false);
                } else {
                  await _listen();
                }
              },
              icon: Icon(_listening ? Icons.mic : Icons.mic_none),
            ),
            const SizedBox(width: 8),
            Expanded(child: TextField(
              controller: _controller,
              minLines: 1, maxLines: 4,
              decoration: InputDecoration(
                hintText: _hindi ? 'अपना संदेश लिखें...' : 'Type your message...',
                filled: true, fillColor: const Color(0xFF192235),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
              onSubmitted: (_) => _send(),
            )),
            const SizedBox(width: 8),
            IconButton.filled(
              onPressed: _send,
              icon: const Icon(Icons.send),
            ),
          ]),
        ),
      )
    ]),
  );
}
