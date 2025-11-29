import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../theme.dart';

class StudioPage extends StatelessWidget {
  const StudioPage({super.key});

  static final List<Map<String, dynamic>> _studios = [
    {
      'name': 'Studio Ghibli',
      'founded': '1985',
      'location': 'Tokyo, Japan',
      'description': 'Famous for: Spirited Away, My Neighbor Totoro, Princess Mononoke',
      'icon': Icons.nature_people,
      'color': Colors.green,
    },
    {
      'name': 'Kyoto Animation',
      'founded': '1981',
      'location': 'Kyoto, Japan',
      'description': 'Famous for: Violet Evergarden, K-On!, Clannad, A Silent Voice',
      'icon': Icons.brush,
      'color': Colors.purple,
    },
    {
      'name': 'MAPPA',
      'founded': '2011',
      'location': 'Tokyo, Japan',
      'description': 'Famous for: Attack on Titan (Final Season), Jujutsu Kaisen, Chainsaw Man',
      'icon': Icons.movie_creation,
      'color': Colors.red,
    },
    {
      'name': 'ufotable',
      'founded': '2000',
      'location': 'Tokyo, Japan',
      'description': 'Famous for: Demon Slayer, Fate/Zero, Fate/stay night',
      'icon': Icons.auto_awesome,
      'color': Colors.orange,
    },
    {
      'name': 'Bones',
      'founded': '1998',
      'location': 'Tokyo, Japan',
      'description': 'Famous for: My Hero Academia, Fullmetal Alchemist, Mob Psycho 100',
      'icon': Icons.flash_on,
      'color': Colors.yellow,
    },
    {
      'name': 'Production I.G',
      'founded': '1987',
      'location': 'Tokyo, Japan',
      'description': 'Famous for: Haikyuu!!, Psycho-Pass, Ghost in the Shell',
      'icon': Icons.sports_kabaddi,
      'color': Colors.blue,
    },
    {
      'name': 'Madhouse',
      'founded': '1972',
      'location': 'Tokyo, Japan',
      'description': 'Famous for: One Punch Man, Death Note, Hunter x Hunter',
      'icon': Icons.star,
      'color': Colors.cyan,
    },
    {
      'name': 'Wit Studio',
      'founded': '2012',
      'location': 'Tokyo, Japan',
      'description': 'Famous for: Attack on Titan (S1-3), Vinland Saga, Spy x Family',
      'icon': Icons.landscape,
      'color': Colors.teal,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Animation Studios'),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _studios.length,
        itemBuilder: (context, index) {
          final studio = _studios[index];
          return _buildStudioCard(context, studio);
        },
      ),
    );
  }

  Widget _buildStudioCard(BuildContext context, Map<String, dynamic> studio) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: AppTheme.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: (studio['color'] as Color).withOpacity(0.3),
          width: 1.5,
        ),
      ),
      child: InkWell(
        onTap: () {
          showDialog(
            context: context,
            builder: (context) => AlertDialog(
              title: Text(studio['name']),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildInfoRow('Founded', studio['founded']),
                  const SizedBox(height: 8),
                  _buildInfoRow('Location', studio['location']),
                  const SizedBox(height: 12),
                  Text(
                    studio['description'],
                    style: TextStyle(fontSize: 14, color: AppTheme.textSecondary),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Close'),
                ),
              ],
            ),
          );
        },
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: (studio['color'] as Color).withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  studio['icon'],
                  size: 32,
                  color: studio['color'],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      studio['name'],
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Founded: ${studio['founded']}',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      studio['location'],
                      style: TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios,
                size: 16,
                color: AppTheme.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 80,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: AppTheme.textSecondary,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}