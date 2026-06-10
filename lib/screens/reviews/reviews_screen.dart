import 'package:flutter/material.dart';

import '../../models/review.dart';
import '../../services/review_service.dart';

class ReviewsScreen extends StatefulWidget {
  const ReviewsScreen({super.key});

  @override
  State<ReviewsScreen> createState() => _ReviewsScreenState();
}

class _ReviewsScreenState extends State<ReviewsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _movieTitleController = TextEditingController();
  final _textController = TextEditingController();
  final _reviewService = ReviewService();
  double _rating = 8;
  String _mood = 'Gostei';
  bool _watchedInCinema = false;
  bool _isSaving = false;

  @override
  void dispose() {
    _movieTitleController.dispose();
    _textController.dispose();
    super.dispose();
  }

  Future<void> _addReview() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);
    try {
      await _reviewService.addReview(
        movieTitle: _movieTitleController.text,
        text: _textController.text,
        rating: _rating,
        mood: _mood,
        watchedInCinema: _watchedInCinema,
      );
      _movieTitleController.clear();
      _textController.clear();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Resenha adicionada.'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Nao foi possivel salvar a resenha.'),
          backgroundColor: Colors.redAccent,
        ),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  String? _required(String? value, String label) {
    if (value == null || value.trim().isEmpty) return 'Informe $label';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Resenhas'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Form(
                key: _formKey,
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E1E1E),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextFormField(
                        controller: _movieTitleController,
                        validator: (value) => _required(value, 'o filme'),
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(
                          labelText: 'Filme',
                          prefixIcon: Icon(Icons.movie, color: Colors.grey),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _textController,
                        validator: (value) => _required(value, 'a resenha'),
                        maxLines: 3,
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(
                          labelText: 'Resenha',
                          alignLabelWithHint: true,
                          prefixIcon: Icon(
                            Icons.rate_review,
                            color: Colors.grey,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue: _mood,
                        dropdownColor: const Color(0xFF1E1E1E),
                        decoration: const InputDecoration(
                          labelText: 'Impressao',
                          prefixIcon: Icon(
                            Icons.mood_outlined,
                            color: Colors.grey,
                          ),
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: 'Gostei',
                            child: Text('Gostei'),
                          ),
                          DropdownMenuItem(
                            value: 'Mediano',
                            child: Text('Mediano'),
                          ),
                          DropdownMenuItem(
                            value: 'Nao gostei',
                            child: Text('Nao gostei'),
                          ),
                        ],
                        onChanged: (value) =>
                            setState(() => _mood = value ?? 'Gostei'),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          const Icon(Icons.star, color: Colors.amber, size: 20),
                          const SizedBox(width: 8),
                          Text(
                            'Nota: ${_rating.toStringAsFixed(1)}',
                            style: const TextStyle(color: Colors.white),
                          ),
                        ],
                      ),
                      Slider(
                        value: _rating,
                        min: 0,
                        max: 10,
                        divisions: 100,
                        activeColor: const Color(0xFFE50914),
                        onChanged: (value) => setState(() => _rating = value),
                      ),
                      SwitchListTile(
                        value: _watchedInCinema,
                        contentPadding: EdgeInsets.zero,
                        activeThumbColor: const Color(0xFFE50914),
                        title: const Text(
                          'Assisti no cinema',
                          style: TextStyle(color: Colors.white),
                        ),
                        onChanged: (value) =>
                            setState(() => _watchedInCinema = value),
                      ),
                      const SizedBox(height: 12),
                      _isSaving
                          ? const Center(
                              child: CircularProgressIndicator(
                                color: Color(0xFFE50914),
                              ),
                            )
                          : ElevatedButton(
                              onPressed: _addReview,
                              child: const Text('Adicionar Resenha'),
                            ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              StreamBuilder<List<Review>>(
                stream: _reviewService.watchReviews(),
                builder: (context, snapshot) {
                  final reviews = snapshot.data ?? [];
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFFE50914),
                      ),
                    );
                  }

                  if (reviews.isEmpty) {
                    return const Padding(
                      padding: EdgeInsets.all(24),
                      child: Text(
                        'Nenhuma resenha cadastrada.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.grey),
                      ),
                    );
                  }

                  return Column(
                    children: reviews
                        .map(
                          (review) => _ReviewCard(
                            review: review,
                            onDelete: () =>
                                _reviewService.deleteReview(review.id),
                          ),
                        )
                        .toList(),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReviewCard extends StatelessWidget {
  final Review review;
  final VoidCallback onDelete;

  const _ReviewCard({required this.review, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  review.movieTitle,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${review.mood} - ${review.rating.toStringAsFixed(1)}',
                  style: const TextStyle(color: Colors.amber, fontSize: 13),
                ),
                const SizedBox(height: 8),
                Text(
                  review.text,
                  style: const TextStyle(color: Colors.grey, height: 1.4),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: onDelete,
            icon: const Icon(Icons.delete_outline, color: Colors.grey),
          ),
        ],
      ),
    );
  }
}
