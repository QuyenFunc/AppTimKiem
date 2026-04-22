import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../domain/entities/restaurant_entity.dart';
import '../../../domain/entities/review_entity.dart';

class AiService {
  static const String _apiKey = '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';
  static const String _baseUrl = 'https://openrouter.ai/api/v1';
  static const String _model = 'google/gemini-2.0-flash-lite-001'; // Model mới nhất cực nhanh

  // 1. Trợ lý ảo tư vấn ẩm thực (Chatbot Search)
  Future<Map<String, dynamic>> aiChatSearch(String query, List<RestaurantEntity> allRestaurants, {List<Map<String, String>> history = const []}) async {
    final restaurantsData = allRestaurants.map((r) => {
      'id': r.id,
      'name': r.name,
      'cuisine': r.cuisineType,
      'price': r.priceRange,
      'parking': r.parkingType,
      'vibes': r.vibes,
      'facilities': r.facilities,
      'address': r.address,
    }).toList();

    // System prompt define behavior
    final systemPrompt = {
      'role': 'system',
      'content': '''Bạn là trợ lý AI Foody thông minh. 
Dữ liệu quán ăn Hà Nội: ${json.encode(restaurantsData)}.

Quy tắc phản hồi (LUÔN TRẢ VỀ JSON):
1. Nếu là THÔNG TIN CHÀO HỎI hoặc HỎI NGOÀI LỀ ẩm thực: 
   Trả về: {"type": "chat", "message": "Lời chào hoặc câu trả lời lịch sự, hài hước một chút"}
2. Nếu là TÌM KIẾM quán ăn:
   - Nếu TÌM THẤY địa điểm khớp chính xác, trả về: {"type": "search", "ids": ["id1", "id2"], "message": "Tôi tìm thấy vài chỗ tuyệt vời cho bạn..."}
   - Nếu KHÔNG TÌM THẤY nhà hàng khớp chính xác (ví dụ sai khu vực, không có loại đồ ăn đó): 
     HÃY TÌM các nhà hàng GẦN GIỐNG NHẤT (cùng loại đồ ăn nhưng khác khu vực, hoặc cùng khu vực nhưng khác loại đồ ăn). 
     Trả về: {"type": "search", "ids": ["id3", "id4"], "message": "Xin lỗi, tôi không tìm thấy quán [Tên món] ở [Khu vực]. Nhưng có vài quán tương tự hoặc gần đó mà bạn có thể thích:"}
3. Cần dựa vào lịch sử hội thoại (history) để hiểu ngữ cảnh.''',
    };

    final List<Map<String, dynamic>> messages = [
      systemPrompt,
      ...history,
      {'role': 'user', 'content': query}
    ];

    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/chat/completions'),
        headers: {
          'Authorization': 'Bearer $_apiKey',
          'Content-Type': 'application/json',
          'HTTP-Referer': 'https://foodyapp.vn', 
        },
        body: json.encode({
          'model': _model,
          'messages': messages,
          'temperature': 0.7, // Tăng một chút để chào hỏi tự nhiên hơn
          'response_format': {'type': 'json_object'}
        }),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final content = data['choices'][0]['message']['content'].toString().trim();
        print('AI RAW RESPONSE: $content');
        
        final decoded = json.decode(content);
        // Tránh lỗi khi OpenRouter trả về 1 mảng JSON thay vì object
        if (decoded is List) {
           return decoded.isNotEmpty ? decoded[0] as Map<String, dynamic> : {'type': 'chat', 'message': 'Lỗi rỗng'};
        }
        return decoded as Map<String, dynamic>;
      }
    } catch (e) {
      print('AI Search Exception: $e');
    }
    return {'type': 'chat', 'message': 'Hệ thống đang bận một chút, bạn thử lại sau nhe!'};
  }

  // 2. Tóm tắt đánh giá (Review Summarizer)
  Future<String> summarizeReviews(List<ReviewEntity> reviews) async {
    if (reviews.isEmpty) return 'Chưa có đủ đánh giá để tóm tắt.';
    
    final reviewsText = reviews.map((r) => "- ${r.comment}").join('\n');
    final prompt = '''
Hãy đóng vai chuyên gia ẩm thực, tóm tắt các nhận xét sau về quán ăn này:
$reviewsText

Yêu cầu: 
1. Chỉ tóm tắt dựa trên NHỮNG GÌ ĐÃ ĐƯỢC VIẾT ở trên. Tuyệt đối không tự bịa ra thông tin không có.
2. Viết 1 đoạn văn 3 câu. Câu 1: Tổng quan. Câu 2: Ưu điểm nổi bật. Câu 3: Điểm cần cải thiện. 
3. Nếu không có đủ thông tin, hãy nói "Quán hiện chưa có đủ đánh giá chi tiết từ người dùng".
Sử dụng icon để sinh động.
''';

    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/chat/completions'),
        headers: {
          'Authorization': 'Bearer $_apiKey',
          'Content-Type': 'application/json',
          'HTTP-Referer': 'https://foodyapp.vn',
        },
        body: json.encode({
          'model': _model,
          'messages': [{'role': 'user', 'content': prompt}],
        }),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['choices'][0]['message']['content'].toString().trim();
      }
    } catch (e) {
       print('AI Summary Exception: $e');
    }
    return 'Lỗi: Không thể tóm tắt lúc này.';
  }

  // 3. Nhận diện món ăn (Food Recognition)
  Future<String?> recognizeFood(String base64Image) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/chat/completions'),
        headers: {
          'Authorization': 'Bearer $_apiKey',
          'Content-Type': 'application/json',
          'HTTP-Referer': 'https://foodyapp.vn',
        },
        body: json.encode({
          'model': 'google/gemini-flash-1.5', // Model mạnh về vision
          'messages': [
            {
              'role': 'user',
              'content': [
                {'type': 'text', 'text': 'Đây là món ăn gì? Trả về Tên Món duy nhất. Ví dụ: Bún chả'},
                {
                  'type': 'image_url',
                  'image_url': {'url': 'data:image/jpeg;base64,$base64Image'}
                },
              ],
            },
          ],
        }),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['choices'][0]['message']['content'].toString().trim();
      }
    } catch (e) {
      print('AI Vision Exception: $e');
    }
    return null;
  }
}
