import 'package:flutter/material.dart';

import '../../models/movie.dart';
import '../../services/movie_service.dart';

class AddMovieScreen extends StatefulWidget {
  final Movie? movie;

  const AddMovieScreen({super.key, this.movie});

  @override
  State<AddMovieScreen> createState() => _AddMovieScreenState();
}

class _AddMovieScreenState extends State<AddMovieScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _genreController = TextEditingController();
  final _synopsisController = TextEditingController();
  final _posterUrlController = TextEditingController();
  final _backdropUrlController = TextEditingController();
  final _movieService = MovieService();
  double _rating = 7.0;
  int? _selectedYear;
  bool _isSaving = false;

  final List<String> _genres = [
    'Acao',
    'Aventura',
    'Animacao',
    'Comedia',
    'Crime',
    'Drama',
    'Fantasia',
    'Ficcao Cientifica',
    'Terror',
    'Romance',
    'Suspense',
    'Thriller',
  ];

  bool get _isEditing => widget.movie != null;

  @override
  void initState() {
    super.initState();
    final movie = widget.movie;
    if (movie != null) {
      _titleController.text = movie.title;
      _genreController.text = movie.genre;
      _synopsisController.text = movie.synopsis;
      _posterUrlController.text = movie.posterUrl;
      _backdropUrlController.text = movie.backdropUrl;
      _rating = movie.rating;
      _selectedYear = movie.year == 0 ? null : movie.year;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _genreController.dispose();
    _synopsisController.dispose();
    _posterUrlController.dispose();
    _backdropUrlController.dispose();
    super.dispose();
  }

  Future<void> _onSave() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    final baseMovie = widget.movie;
    final movie = Movie(
      id: baseMovie?.id ?? '',
      userId: baseMovie?.userId ?? '',
      title: _titleController.text.trim(),
      genre: _genreController.text.trim(),
      year: _selectedYear!,
      synopsis: _synopsisController.text.trim(),
      rating: _rating,
      posterUrl: _posterUrlController.text.trim(),
      backdropUrl: _backdropUrlController.text.trim(),
      isFavorite: baseMovie?.isFavorite ?? false,
      source: baseMovie?.source ?? 'manual',
    );

    try {
      if (_isEditing) {
        await _movieService.updateMovie(movie);
      } else {
        await _movieService.addMovie(movie);
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isEditing
                ? 'Filme atualizado com sucesso.'
                : 'Filme adicionado com sucesso.',
          ),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Nao foi possivel salvar o filme.'),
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
        title: Text(_isEditing ? 'Editar Filme' : 'Adicionar Filme'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextFormField(
                    controller: _titleController,
                    style: const TextStyle(color: Colors.white),
                    textCapitalization: TextCapitalization.words,
                    validator: (value) => _required(value, 'o titulo'),
                    decoration: const InputDecoration(
                      labelText: 'Titulo do Filme',
                      prefixIcon: Icon(
                        Icons.movie_outlined,
                        color: Colors.grey,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _genreController,
                    style: const TextStyle(color: Colors.white),
                    validator: (value) => _required(value, 'o genero'),
                    decoration: InputDecoration(
                      labelText: 'Genero',
                      prefixIcon: const Icon(
                        Icons.category_outlined,
                        color: Colors.grey,
                      ),
                      suffixIcon: PopupMenuButton<String>(
                        icon: const Icon(
                          Icons.arrow_drop_down,
                          color: Colors.grey,
                        ),
                        color: const Color(0xFF1E1E1E),
                        onSelected: (value) =>
                            setState(() => _genreController.text = value),
                        itemBuilder: (_) => _genres
                            .map(
                              (genre) => PopupMenuItem(
                                value: genre,
                                child: Text(
                                  genre,
                                  style: const TextStyle(color: Colors.white),
                                ),
                              ),
                            )
                            .toList(),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  DropdownButtonFormField<int>(
                    initialValue: _selectedYear,
                    decoration: const InputDecoration(
                      labelText: 'Ano de Lancamento',
                      prefixIcon: Icon(
                        Icons.calendar_today_outlined,
                        color: Colors.grey,
                      ),
                    ),
                    dropdownColor: const Color(0xFF1E1E1E),
                    style: const TextStyle(color: Colors.white, fontSize: 16),
                    isExpanded: true,
                    menuMaxHeight: 300,
                    validator: (value) =>
                        value == null ? 'Selecione o ano' : null,
                    onChanged: (value) => setState(() => _selectedYear = value),
                    items: List.generate(2126 - 1902 + 1, (i) => 2126 - i)
                        .map(
                          (year) => DropdownMenuItem(
                            value: year,
                            child: Text(year.toString()),
                          ),
                        )
                        .toList(),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _synopsisController,
                    style: const TextStyle(color: Colors.white),
                    maxLines: 4,
                    validator: (value) => _required(value, 'a sinopse'),
                    decoration: const InputDecoration(
                      labelText: 'Sinopse',
                      prefixIcon: Icon(
                        Icons.description_outlined,
                        color: Colors.grey,
                      ),
                      alignLabelWithHint: true,
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _posterUrlController,
                    style: const TextStyle(color: Colors.white),
                    decoration: const InputDecoration(
                      labelText: 'Poster ou URL da imagem',
                      hintText:
                          'assets/images/posters/movie.jpg ou https://...',
                      prefixIcon: Icon(
                        Icons.image_outlined,
                        color: Colors.grey,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _backdropUrlController,
                    style: const TextStyle(color: Colors.white),
                    decoration: const InputDecoration(
                      labelText: 'Backdrop ou URL da imagem',
                      hintText:
                          'assets/images/backdrops/movie.jpg ou https://...',
                      prefixIcon: Icon(
                        Icons.panorama_outlined,
                        color: Colors.grey,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      const Icon(Icons.star, color: Colors.amber, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        'Avaliacao: ${_rating.toStringAsFixed(1)}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                        ),
                      ),
                    ],
                  ),
                  Slider(
                    value: _rating,
                    min: 0,
                    max: 10,
                    divisions: 100,
                    activeColor: const Color(0xFFE50914),
                    inactiveColor: Colors.grey[800],
                    onChanged: (value) => setState(() => _rating = value),
                  ),
                  const SizedBox(height: 28),
                  _isSaving
                      ? const Center(
                          child: CircularProgressIndicator(
                            color: Color(0xFFE50914),
                          ),
                        )
                      : ElevatedButton(
                          onPressed: _onSave,
                          child: Text(
                            _isEditing
                                ? 'Salvar Alteracoes'
                                : 'Adicionar Filme',
                          ),
                        ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
