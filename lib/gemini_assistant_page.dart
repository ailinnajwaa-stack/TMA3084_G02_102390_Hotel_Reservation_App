import 'package:flutter/material.dart';
import 'services/gemini_service.dart';

class GeminiAssistantPage extends StatefulWidget {
  const GeminiAssistantPage({super.key, this.service});

  final GeminiService? service;

  @override
  State<GeminiAssistantPage> createState() => _GeminiAssistantPageState();
}

class _GeminiAssistantPageState extends State<GeminiAssistantPage> {
  final TextEditingController _questionController = TextEditingController();
  late final GeminiService _geminiService;

  String _answer = '';
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _geminiService = widget.service ?? GeminiService();
  }

  Future<void> _sendQuestion() async {
    final question = _questionController.text.trim();
    if (question.isEmpty) return;

    setState(() {
      _isLoading = true;
      _answer = '';
    });

    try {
      final reply = await _geminiService.askHotelAssistant(question);
      if (!mounted) return;
      setState(() {
        _answer = reply;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _answer = 'Error: $e';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _questionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gemini Hotel Assistant'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _questionController,
              decoration: const InputDecoration(
                labelText: 'Ask a hotel or travel question',
                hintText: 'e.g. What amenities are best for a family stay?',
                border: OutlineInputBorder(),
              ),
              maxLines: 2,
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: _isLoading ? null : _sendQuestion,
              icon: const Icon(Icons.auto_awesome),
              label: Text(_isLoading ? 'Asking Gemini...' : 'Ask Gemini'),
            ),
            const SizedBox(height: 16),
            if (_isLoading) const LinearProgressIndicator(),
            if (_answer.isNotEmpty)
              Expanded(
                child: Card(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16.0),
                    child: Text(
                      _answer,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}