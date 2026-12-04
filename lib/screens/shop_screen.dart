import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../game/game_state.dart';

class ShopScreen extends StatelessWidget {
  const ShopScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE8F5E9),
      appBar: AppBar(
        title: Text(
          'МАГАЗИН',
          style: GoogleFonts.pressStart2p(
            fontSize: 16,
            color: const Color(0xFF2B2B2B),
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFFF7E9CE),
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF2B2B2B)),
        shape: const Border(
          bottom: BorderSide(color: Color(0xFF2B2B2B), width: 3),
        ),
      ),
      body: Consumer<GameState>(
        builder: (context, state, child) {
          return Column(
            children: [
              // Coins Header Banner
              Container(
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
                decoration: BoxDecoration(
                  color: const Color(0xFFF7E9CE),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFF2B2B2B), width: 3),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0xFF2B2B2B),
                      offset: Offset(3, 4),
                      blurRadius: 0,
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.monetization_on_rounded, color: Color(0xFFE5A93C), size: 28),
                    const SizedBox(width: 10),
                    Text(
                      '${state.progress.coins} МОНЕТ',
                      style: GoogleFonts.pressStart2p(
                        fontSize: 14,
                        color: const Color(0xFF2B2B2B),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              // Items List
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  children: [
                    _buildShopItem(context, 'КРУТА КАПЕЛЮШКА', 200, Icons.checkroom_rounded, state),
                    _buildShopItem(context, 'НАШИЙНИК ДЛЯ СОБАКИ', 150, Icons.pets_rounded, state),
                    _buildShopItem(context, 'СУПЕР СКІН', 500, Icons.face_rounded, state),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildShopItem(BuildContext context, String name, int price, IconData icon, GameState state) {
    final canAfford = state.progress.coins >= price;
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF2B2B2B), width: 3),
        boxShadow: const [
          BoxShadow(
            color: Color(0xFF2B2B2B),
            offset: Offset(3, 4),
            blurRadius: 0,
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFF7E9CE),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFF2B2B2B), width: 2),
            ),
            child: Icon(icon, color: const Color(0xFF2B2B2B), size: 26),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: GoogleFonts.pressStart2p(
                    fontSize: 11,
                    color: const Color(0xFF2B2B2B),
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(Icons.monetization_on_rounded, color: Color(0xFFE5A93C), size: 16),
                    const SizedBox(width: 4),
                    Text(
                      '$price',
                      style: GoogleFonts.vt323(
                        fontSize: 18,
                        color: const Color(0xFF5D4037),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: canAfford
                ? () {
                    final success = state.spendCoins(price);
                    if (success) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Придбано: $name!',
                            style: GoogleFonts.vt323(fontSize: 18),
                          ),
                          backgroundColor: const Color(0xFF2E7D32),
                        ),
                      );
                    }
                  }
                : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: canAfford ? const Color(0xFFD9381E) : const Color(0xFFD7CCC8),
              foregroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
                side: const BorderSide(color: Color(0xFF2B2B2B), width: 2),
              ),
            ),
            child: Text(
              'КУПИТИ',
              style: GoogleFonts.pressStart2p(fontSize: 10),
            ),
          ),
        ],
      ),
    );
  }
}
