import 'package:flutter/material.dart';
import 'package:myportofolio_mobile/models/experience.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:myportofolio_mobile/widgets/left_drawer.dart';
import 'package:provider/provider.dart';

class ExperienceListPage extends StatefulWidget {
  const ExperienceListPage({super.key});

  @override
  State<ExperienceListPage> createState() => _ExperienceListPageState();
}

class _ExperienceListPageState extends State<ExperienceListPage> {
  late Future<List<Experience>> _experiencesFuture;

  @override
  void initState() {
    super.initState();
    _experiencesFuture = context.read<AuthState>().getExperiences();
  }

  void _reload() {
    setState(() {
      _experiencesFuture = context.read<AuthState>().getExperiences();
    });
  }

  String _formatDate(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}/'
      '${date.month.toString().padLeft(2, '0')}/${date.year}';

  Widget _thumbnail(Experience experience) {
    final imageUrl = experience.thumbnailDirectUrl.isNotEmpty
        ? experience.thumbnailDirectUrl
        : experience.thumbnail;
    if (imageUrl == null || imageUrl.isEmpty) {
      return const Icon(Icons.work_outline, color: Colors.indigo, size: 32);
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Image.network(
        imageUrl,
        width: 64,
        height: 64,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) =>
            const Icon(Icons.work_outline, color: Colors.indigo, size: 32),
      ),
    );
  }

  Widget _buildBody() {
    return FutureBuilder<List<Experience>>(
      future: _experiencesFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          final message = snapshot.error is ApiException
              ? (snapshot.error! as ApiException).message
              : 'Terjadi kesalahan saat memuat pengalaman.';
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(message, textAlign: TextAlign.center),
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    onPressed: _reload,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Coba lagi'),
                  ),
                ],
              ),
            ),
          );
        }

        final experiences = snapshot.data ?? const <Experience>[];
        if (experiences.isEmpty) {
          return const Center(child: Text('Belum ada pengalaman.'));
        }

        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: experiences.length,
          separatorBuilder: (context, index) => const SizedBox(height: 8),
          itemBuilder: (context, index) {
            final experience = experiences[index];
            final dates = [
              if (experience.startedAt != null)
                _formatDate(experience.startedAt!),
              experience.endedAt == null
                  ? 'Sekarang'
                  : _formatDate(experience.endedAt!),
            ].join(' - ');

            return Card(
              child: ListTile(
                contentPadding: const EdgeInsets.all(12),
                leading: SizedBox(
                  width: 64,
                  height: 64,
                  child: Center(child: _thumbnail(experience)),
                ),
                title: Text(
                  experience.title,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${experience.category} · $dates'),
                      const SizedBox(height: 4),
                      Text(
                        experience.description,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                isThreeLine: true,
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pengalaman'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: _reload,
            tooltip: 'Muat ulang',
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      drawer: const LeftDrawer(),
      body: _buildBody(),
    );
  }
}
