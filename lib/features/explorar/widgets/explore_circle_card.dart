import 'package:flutter/material.dart';

import '../../../models/circulo_model.dart';
import '../../circulos/pages/circulo_detail_page.dart';

class ExploreCircleCard extends StatelessWidget {
  final CirculoModel circulo;

  const ExploreCircleCard({super.key, required this.circulo});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final colors = theme.colorScheme;

    final esOscuro = theme.brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(16),

      decoration: BoxDecoration(
        color: colors.surface,

        borderRadius: BorderRadius.circular(18),

        border: Border.all(
          color: esOscuro
              ? Colors.white.withValues(alpha: 0.08)
              : Colors.black.withValues(alpha: 0.05),
        ),

        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: esOscuro ? 0.25 : 0.06),

            blurRadius: 12,

            offset: const Offset(0, 4),
          ),
        ],
      ),

      child: Row(
        children: [
          Container(
            width: 52,

            height: 52,

            decoration: BoxDecoration(
              color: colors.primary.withValues(alpha: 0.15),

              borderRadius: BorderRadius.circular(15),
            ),

            child: Icon(Icons.groups_outlined, color: colors.primary, size: 28),
          ),

          const SizedBox(width: 15),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                Text(
                  circulo.nombre,

                  maxLines: 1,

                  overflow: TextOverflow.ellipsis,

                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 6),

                Text(
                  circulo.curso?.isNotEmpty == true
                      ? circulo.curso!
                      : 'Sin curso',

                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),

                const SizedBox(height: 4),

                Text(
                  '${circulo.miembros} miembros',

                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),

          IconButton(
            icon: Icon(
              Icons.arrow_forward_ios,

              size: 18,

              color: colors.onSurfaceVariant,
            ),

            onPressed: () {
              Navigator.push(
                context,

                MaterialPageRoute(
                  builder: (_) => CirculoDetailPage(circuloId: circulo.id),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
