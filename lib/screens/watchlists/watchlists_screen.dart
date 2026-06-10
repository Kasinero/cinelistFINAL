import 'package:flutter/material.dart';

import '../../models/watchlist.dart';
import '../../services/watchlist_service.dart';

class WatchlistsScreen extends StatefulWidget {
  const WatchlistsScreen({super.key});

  @override
  State<WatchlistsScreen> createState() => _WatchlistsScreenState();
}

class _WatchlistsScreenState extends State<WatchlistsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _watchlistService = WatchlistService();
  String _category = 'Filmes';
  int _priority = 1;
  bool _isPublic = false;
  bool _isSaving = false;

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _addList() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);
    try {
      await _watchlistService.addList(
        name: _nameController.text,
        description: _descriptionController.text,
        category: _category,
        priority: _priority,
        isPublic: _isPublic,
      );
      _nameController.clear();
      _descriptionController.clear();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Lista adicionada.'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Nao foi possivel salvar a lista.'),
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
        title: const Text('Listas'),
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
                        controller: _nameController,
                        validator: (value) => _required(value, 'o nome'),
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(
                          labelText: 'Nome da lista',
                          prefixIcon: Icon(
                            Icons.playlist_add,
                            color: Colors.grey,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _descriptionController,
                        validator: (value) => _required(value, 'a descricao'),
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(
                          labelText: 'Descricao',
                          prefixIcon: Icon(
                            Icons.description,
                            color: Colors.grey,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue: _category,
                        dropdownColor: const Color(0xFF1E1E1E),
                        decoration: const InputDecoration(
                          labelText: 'Categoria',
                          prefixIcon: Icon(Icons.category, color: Colors.grey),
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: 'Filmes',
                            child: Text('Filmes'),
                          ),
                          DropdownMenuItem(
                            value: 'Series',
                            child: Text('Series'),
                          ),
                          DropdownMenuItem(
                            value: 'Documentarios',
                            child: Text('Documentarios'),
                          ),
                        ],
                        onChanged: (value) =>
                            setState(() => _category = value ?? 'Filmes'),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          const Text(
                            'Prioridade',
                            style: TextStyle(color: Colors.white),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Slider(
                              value: _priority.toDouble(),
                              min: 1,
                              max: 5,
                              divisions: 4,
                              label: _priority.toString(),
                              activeColor: const Color(0xFFE50914),
                              onChanged: (value) =>
                                  setState(() => _priority = value.toInt()),
                            ),
                          ),
                        ],
                      ),
                      SwitchListTile(
                        value: _isPublic,
                        contentPadding: EdgeInsets.zero,
                        activeThumbColor: const Color(0xFFE50914),
                        title: const Text(
                          'Lista publica',
                          style: TextStyle(color: Colors.white),
                        ),
                        onChanged: (value) => setState(() => _isPublic = value),
                      ),
                      const SizedBox(height: 12),
                      _isSaving
                          ? const Center(
                              child: CircularProgressIndicator(
                                color: Color(0xFFE50914),
                              ),
                            )
                          : ElevatedButton(
                              onPressed: _addList,
                              child: const Text('Adicionar Lista'),
                            ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              StreamBuilder<List<Watchlist>>(
                stream: _watchlistService.watchLists(),
                builder: (context, snapshot) {
                  final lists = snapshot.data ?? [];
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFFE50914),
                      ),
                    );
                  }

                  if (lists.isEmpty) {
                    return const Padding(
                      padding: EdgeInsets.all(24),
                      child: Text(
                        'Nenhuma lista cadastrada.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.grey),
                      ),
                    );
                  }

                  return Column(
                    children: lists
                        .map(
                          (list) => _WatchlistCard(
                            list: list,
                            onDelete: () =>
                                _watchlistService.deleteList(list.id),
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

class _WatchlistCard extends StatelessWidget {
  final Watchlist list;
  final VoidCallback onDelete;

  const _WatchlistCard({required this.list, required this.onDelete});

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
        children: [
          CircleAvatar(
            backgroundColor: const Color(0xFFE50914).withValues(alpha: 0.2),
            child: Text(
              list.priority.toString(),
              style: const TextStyle(color: Color(0xFFE50914)),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  list.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${list.category} - ${list.isPublic ? 'Publica' : 'Privada'}',
                  style: const TextStyle(color: Colors.grey, fontSize: 13),
                ),
                const SizedBox(height: 4),
                Text(
                  list.description,
                  style: const TextStyle(color: Colors.grey),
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
