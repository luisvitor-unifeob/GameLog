import 'package:flutter/material.dart';
import '../models/game_model.dart';

class GameCardWidget extends StatelessWidget {
  final GameModel game;
  final VoidCallback? onTap;

  const GameCardWidget({
    super.key,
    required this.game,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(color: Colors.black12, blurRadius: 6, offset: const Offset(0, 2)),
          ],
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                bottomLeft: Radius.circular(12),
              ),
              child: game.capa != null
                  ? Image.network(game.capa!, width: 90, height: 75, fit: BoxFit.cover)
                  : Container(width: 90, height: 75, color: Colors.grey[200]),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(game.nome,
                      style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.bold),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
                  if (game.genero != null)
                    Text(game.genero!,
                        style: const TextStyle(color: Colors.grey, fontSize: 12),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis),
                  if (game.nota != null)
                    Row(
                      children: [
                        const Icon(Icons.star, color: Colors.amber, size: 14),
                        Text(' ${game.nota!.toStringAsFixed(1)}',
                            style: const TextStyle(color: Colors.black54, fontSize: 12)),
                      ],
                    ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios, color: Colors.grey, size: 14),
            const SizedBox(width: 12),
          ],
        ),
      ),
    );
  }
}