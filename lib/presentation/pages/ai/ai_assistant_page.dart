import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../../providers/restaurant_provider.dart';
import '../../providers/ai_provider.dart';
import '../../../core/services/ai_service.dart';
import '../../../domain/entities/restaurant_entity.dart';
import '../../widgets/restaurant_card.dart';
import '../detail/detail_page.dart';

class AiAssistantPage extends StatefulWidget {
  const AiAssistantPage({super.key});

  @override
  State<AiAssistantPage> createState() => _AiAssistantPageState();
}

class _AiAssistantPageState extends State<AiAssistantPage> {
  final TextEditingController _controller = TextEditingController();
  final AiService _aiService = AiService();
  bool _isLoading = false;

  void _sendMessage() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    final aiProvider = context.read<AiProvider>();
    aiProvider.addMessage({'role': 'user', 'content': text});

    setState(() => _isLoading = true);
    _controller.clear();

    final allRestaurants = context.read<RestaurantProvider>().restaurants;
    
    final apiHistory = aiProvider.chatHistory.map((m) => {
      'role': m['role']!,
      'content': m['content']!,
    }).toList();

    final result = await _aiService.aiChatSearch(text, allRestaurants, history: apiHistory);
    
    final type = result['role'] != null ? 'chat' : result['type'] as String; // Fallback
    final message = result['message'] as String;

    aiProvider.updateHistory({'role': 'user', 'content': text});

    setState(() {
      if (type == 'search' && result['ids'] != null) {
        final List ids = result['ids'];
        final results = allRestaurants.where((r) => ids.contains(r.id)).toList();
        aiProvider.setRecommendations(results);
        aiProvider.addMessage({'role': 'ai', 'content': message});
        aiProvider.updateHistory({'role': 'assistant', 'content': message});
      } else {
        aiProvider.setRecommendations([]);
        aiProvider.addMessage({'role': 'ai', 'content': message});
        aiProvider.updateHistory({'role': 'assistant', 'content': message});
      }
      _isLoading = false;
    });
  }

  void _pickAndRecognizeFood() async {
    final picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    if (image == null) return;

    final aiProvider = context.read<AiProvider>();
    aiProvider.addMessage({'role': 'user', 'content': 'Gửi ảnh món ăn...', 'image': image.path});
    setState(() => _isLoading = true);

    try {
      final bytes = await File(image.path).readAsBytes();
      final base64Image = base64Encode(bytes);
      final foodName = await _aiService.recognizeFood(base64Image);

      if (foodName != null) {
        aiProvider.addMessage({'role': 'ai', 'content': 'Đây có vẻ là món **$foodName**. Để mình tìm các quán bán món này cho bạn nhé!'});
        _controller.text = 'Quán bán $foodName ngon nhất';
        _sendMessage();
      } else {
        aiProvider.addMessage({'role': 'ai', 'content': 'Mình không nhận diện được món ăn này. Bạn có thể cho mình biết tên món không?'});
      }
    } catch (e) {
      aiProvider.addMessage({'role': 'ai', 'content': 'Gặp lỗi khi xử lý ảnh.'});
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final aiProvider = context.watch<AiProvider>();
    final messages = aiProvider.messages;
    final recommended = aiProvider.recommendedRestaurants;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Trợ lý AI Foody', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        actions: [
          IconButton(icon: const Icon(Icons.delete_sweep_outlined), onPressed: () => aiProvider.clearHistory()),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: messages.length,
              itemBuilder: (context, index) {
                final msg = messages[index];
                final isAi = msg['role'] == 'ai' || msg['role'] == 'assistant';
                return Column(
                  crossAxisAlignment: isAi ? CrossAxisAlignment.start : CrossAxisAlignment.end,
                  children: [
                    if (msg['image'] != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.file(File(msg['image']), height: 150, fit: BoxFit.cover),
                        ),
                      ),
                    Container(
                      constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.8),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: isAi ? Colors.grey[100] : Colors.red,
                        borderRadius: BorderRadius.only(
                          topLeft: const Radius.circular(20),
                          topRight: const Radius.circular(20),
                          bottomLeft: Radius.circular(isAi ? 0 : 20),
                          bottomRight: Radius.circular(isAi ? 20 : 0),
                        ),
                      ),
                      child: Text(
                        msg['content'],
                        style: TextStyle(color: isAi ? Colors.black87 : Colors.white),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          if (recommended.isNotEmpty)
            Container(
              height: 350,
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                border: Border(top: BorderSide(color: Colors.grey[200]!)),
              ),
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                scrollDirection: Axis.horizontal,
                itemCount: recommended.length,
                itemBuilder: (context, index) {
                  final res = recommended[index];
                  return GestureDetector(
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => DetailPage(restaurant: res))),
                    child: Container(
                      width: 280,
                      margin: const EdgeInsets.only(right: 16),
                      child: RestaurantCard(restaurant: res),
                    ),
                  );
                },
              ),
            ),
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.all(8.0),
              child: LinearProgressIndicator(color: Colors.red, backgroundColor: Colors.white),
            ),
          _buildInputSection(),
        ],
      ),
    );
  }

  Widget _buildInputSection() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -5))],
      ),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.camera_alt_outlined, color: Colors.blue),
            onPressed: _pickAndRecognizeFood,
          ),
          Expanded(
            child: TextField(
              controller: _controller,
              decoration: const InputDecoration(hintText: 'Nhập yêu cầu...', border: InputBorder.none),
              onSubmitted: (_) => _sendMessage(),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.send, color: Colors.red),
            onPressed: _sendMessage,
          ),
        ],
      ),
    );
  }
}
