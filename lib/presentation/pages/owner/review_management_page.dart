import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../domain/entities/restaurant_entity.dart';
import '../../../domain/entities/review_entity.dart';
import '../../../core/services/ai_service.dart';

class ReviewManagementPage extends StatefulWidget {
  final RestaurantEntity restaurant;

  const ReviewManagementPage({super.key, required this.restaurant});

  @override
  State<ReviewManagementPage> createState() => _ReviewManagementPageState();
}

class _ReviewManagementPageState extends State<ReviewManagementPage> {
  String? _aiSummary;
  bool _isSummarizing = false;
  final _aiService = AiService();

  @override
  void initState() {
    super.initState();
    _fetchAiSummary();
  }

  Future<void> _fetchAiSummary() async {
    setState(() => _isSummarizing = true);
    try {
      final summary = await _aiService.summarizeReviews(widget.restaurant.reviews);
      setState(() => _aiSummary = summary);
    } catch (e) {
      debugPrint('Error getting AI summary: $e');
    } finally {
      setState(() => _isSummarizing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Quản lý đánh giá', style: GoogleFonts.quicksand(fontWeight: FontWeight.bold)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildAiSummaryCard(),
            const SizedBox(height: 32),
            Text('Tất cả đánh giá (${widget.restaurant.reviews.length})', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            ...widget.restaurant.reviews.reversed.map((review) => _buildReviewItem(review)),
          ],
        ),
      ),
    );
  }

  Widget _buildAiSummaryCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.blue[50],
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.blue[100]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.auto_awesome, color: Colors.blue),
              const SizedBox(width: 8),
              const Text('AI Phân tích khách hàng', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue)),
              const Spacer(),
              if (_isSummarizing) const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            _aiSummary ?? (_isSummarizing ? 'Đang phân tích ý kiến khách hàng...' : 'Chưa có đủ đánh giá để phân tích.'),
            style: const TextStyle(fontSize: 13, fontStyle: FontStyle.italic),
          ),
        ],
      ),
    );
  }

  Widget _buildReviewItem(ReviewEntity review) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(child: Text(review.user.name[0])),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(review.user.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                  Row(
                    children: List.generate(5, (index) => Icon(
                      index < review.rating ? Icons.star : Icons.star_border,
                      size: 14,
                      color: Colors.amber,
                    )),
                  ),
                ],
              ),
              const Spacer(),
              Text('${review.createdAt.day}/${review.createdAt.month}', style: const TextStyle(color: Colors.grey, fontSize: 12)),
            ],
          ),
          const SizedBox(height: 12),
          Text(review.comment, style: const TextStyle(fontSize: 14)),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: () {}, // To be implemented: owner reply
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
              minimumSize: const Size(0, 30),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Phản hồi', style: TextStyle(fontSize: 12)),
          ),
        ],
      ),
    );
  }
}
