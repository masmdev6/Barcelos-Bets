import 'package:flutter/material.dart';

class ResponsibleGamingBanner extends StatelessWidget {
  const ResponsibleGamingBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 15),
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.5),
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Text(
        'Jogo apenas para entretenimento • Sem apostas com dinheiro real • '
            'Se sentir desconforto, jogue com moderação • jogoresponsavel.pt',
        textAlign: TextAlign.center,
        style: TextStyle(
          color: Colors.white,
          fontSize: 11,
          fontWeight: FontWeight.w500,
    ),
      ),
    );
  }
}
