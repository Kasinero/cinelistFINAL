import 'package:flutter/material.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sobre'),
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: 16),
                Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE50914),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: Image.asset(
                      'assets/images/logo.png',
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => const Icon(
                        Icons.movie_filter_rounded,
                        size: 60,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'CineList',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const Text(
                  'Versão 0.9.8',
                  style: TextStyle(color: Colors.grey),
                ),
                const SizedBox(height: 32),
                const _InfoCard(
                  icon: Icons.info_outline,
                  title: 'Objetivo do Aplicativo',
                  content:
                      'O CineList é um aplicativo de gerenciamento de filmes que '
                      'permite aos usuários listar, adicionar, detalhar, favoritar '
                      'e excluir filmes de sua coleção pessoal, com uma interface '
                      'moderna e intuitiva.',
                ),
                const SizedBox(height: 16),
                const _InfoCard(
                  icon: Icons.school_outlined,
                  title: 'Informações Acadêmicas',
                  children: [
                    _InfoRow(
                      label: 'Disciplina',
                      value: 'Programação Mobile II',
                    ),
                    _InfoRow(label: 'Instituição', value: 'UNAERP'),
                    _InfoRow(
                      label: 'Professor',
                      value: 'Rodrigo de Oliveira Plotze',
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                const _InfoCard(
                  icon: Icons.group_outlined,
                  title: 'Equipe de Desenvolvimento',
                  children: [
                    _DeveloperTile(
                      name: 'Fernando',
                      role: 'Desenvolvedor Flutter',
                    ),
                    _DeveloperTile(
                      name: 'Rafael',
                      role: 'Desenvolvedor Flutter',
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                const _InfoCard(
                  icon: Icons.build_outlined,
                  title: 'Tecnologias Utilizadas',
                  children: [
                    _InfoRow(label: 'Framework', value: 'Flutter SDK'),
                    _InfoRow(label: 'Linguagem', value: 'Dart'),
                  ],
                ),
                const SizedBox(height: 32),
                const Text(
                  '© 2025 CineList. Todos os direitos reservados.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey, fontSize: 12),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? content;
  final List<Widget>? children;

  const _InfoCard({
    required this.icon,
    required this.title,
    this.content,
    this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: const Color(0xFFE50914), size: 22),
              const SizedBox(width: 10),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (content != null)
            Text(
              content!,
              style: const TextStyle(
                color: Colors.grey,
                fontSize: 14,
                height: 1.6,
              ),
            ),
          if (children != null) ...children!,
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(
              label,
              style: const TextStyle(color: Colors.grey, fontSize: 14),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(color: Colors.white, fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }
}

class _DeveloperTile extends StatelessWidget {
  final String name;
  final String role;

  const _DeveloperTile({required this.name, required this.role});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: const Color(0xFFE50914).withValues(alpha: 0.2),
            child: Text(
              name[0],
              style: const TextStyle(
                color: Color(0xFFE50914),
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
              Text(
                role,
                style: const TextStyle(color: Colors.grey, fontSize: 13),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
