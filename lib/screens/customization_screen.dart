import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../game/game_state.dart';

class CustomizationScreen extends StatelessWidget {
  const CustomizationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE8F5E9),
      appBar: AppBar(
        title: Text(
          'КАСТОМІЗАЦІЯ',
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
          return Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'СКІН ГРАВЦЯ',
                  style: GoogleFonts.pressStart2p(
                    fontSize: 13,
                    color: const Color(0xFF2B2B2B),
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  height: 100,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: 5,
                    itemBuilder: (context, index) {
                      final isSelected = state.character.skin == index;
                      return GestureDetector(
                        onTap: () {
                          state.updateCharacterSkin(index);
                        },
                        child: Container(
                          width: 86,
                          margin: const EdgeInsets.only(right: 14, bottom: 6),
                          decoration: BoxDecoration(
                            color: isSelected ? const Color(0xFFD9381E) : const Color(0xFFF7E9CE),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: const Color(0xFF2B2B2B),
                              width: 3,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF2B2B2B),
                                offset: isSelected ? const Offset(2, 2) : const Offset(3, 4),
                                blurRadius: 0,
                              ),
                            ],
                          ),
                          child: Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.face_rounded,
                                  color: isSelected ? Colors.white : const Color(0xFF2B2B2B),
                                  size: 30,
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'Скін $index',
                                  style: GoogleFonts.vt323(
                                    fontSize: 16,
                                    color: isSelected ? Colors.white : const Color(0xFF2B2B2B),
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 32),
                Text(
                  'ПОРОДА СОБАКИ',
                  style: GoogleFonts.pressStart2p(
                    fontSize: 13,
                    color: const Color(0xFF2B2B2B),
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  height: 100,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: 3,
                    itemBuilder: (context, index) {
                      final isSelected = state.dog.breed == index;
                      return GestureDetector(
                        onTap: () {
                          state.updateDogBreed(index);
                        },
                        child: Container(
                          width: 86,
                          margin: const EdgeInsets.only(right: 14, bottom: 6),
                          decoration: BoxDecoration(
                            color: isSelected ? const Color(0xFFE5A93C) : const Color(0xFFF7E9CE),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: const Color(0xFF2B2B2B),
                              width: 3,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF2B2B2B),
                                offset: isSelected ? const Offset(2, 2) : const Offset(3, 4),
                                blurRadius: 0,
                              ),
                            ],
                          ),
                          child: Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(
                                  Icons.pets_rounded,
                                  color: Color(0xFF2B2B2B),
                                  size: 30,
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'Порода $index',
                                  style: GoogleFonts.vt323(
                                    fontSize: 16,
                                    color: const Color(0xFF2B2B2B),
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
