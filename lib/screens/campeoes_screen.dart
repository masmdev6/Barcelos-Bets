import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class CampeoesScreen extends StatefulWidget {
  final void Function(Map<String, dynamic> jogo)? onOpenModal;
  final bool isAdmin;
  final List<Map<String, dynamic>> boletimAtual;

  const CampeoesScreen({
    super.key,
    this.onOpenModal,
    this.isAdmin = false,
    required this.boletimAtual,
  });

  @override
  State<CampeoesScreen> createState() => _CampeoesScreenState();
}

class _CampeoesScreenState extends State<CampeoesScreen> {
  int? selectedDivisao;

  final Map<int, bool> apostasFechadas = {};
  final Map<int, String?> selectedUsuarioPorDivisao = {};

  final Map<int, List<Map<String, String>>> equipasPorDivisao = {
    1: [
      {'nome': 'GDR Campo', 'img': 'assets/equipas/1divisao/campo.png'},
      {'nome': 'ADRC Fonte Coberta', 'img': 'assets/equipas/1divisao/fontecoberta.jpg'},
      {'nome': 'FC Negreiros', 'img': 'assets/equipas/1divisao/negreiros.png'},
      {'nome': 'Leões da Serra FC', 'img': 'assets/equipas/1divisao/leoesdaserra.jpg'},
      {'nome': 'ADC Remelhe', 'img': 'assets/equipas/1divisao/remelhe.jpg'},
      {'nome': 'ACD Carapeços', 'img': 'assets/equipas/1divisao/carapeços.png'},
      {'nome': 'GDR Leocadenses', 'img': 'assets/equipas/1divisao/leocadenses.png'},
      {'nome': 'FC Oliveira', 'img': 'assets/equipas/1divisao/oliveira.png'},
      {'nome': 'GD Águas Santas', 'img': 'assets/equipas/1divisao/aguassantas.jpg'},
      {'nome': 'JCR Perelhal', 'img': 'assets/equipas/1divisao/perelhal.png'},
      {'nome': 'ACD Pereira', 'img': 'assets/equipas/1divisao/pereira.png'},
      {'nome': 'GDRM Paradela', 'img': 'assets/equipas/1divisao/paradela.png'},
      {'nome': 'ADC Bastuço S. João', 'img': 'assets/equipas/1divisao/bastuco.jpg'},
      {'nome': 'Palme FC', 'img': 'assets/equipas/1divisao/palme.jpg'},
      {'nome': 'GD Macieira', 'img': 'assets/equipas/1divisao/macieira.png'},
      {'nome': 'ND Silva', 'img': 'assets/equipas/1divisao/silva.png'},
    ],
    2: [
      {'nome': 'AD Carvalhal', 'img': 'assets/equipas/2divisaoa/carvalhal.png'},
      {'nome': 'GD Creixomil', 'img': 'assets/equipas/2divisaoa/creixomil.png'},
      {'nome': 'GD Feitos', 'img': 'assets/equipas/2divisaoa/feitos.png'},
      {'nome': 'ARC Cossourado', 'img': 'assets/equipas/2divisaoa/cossourado.png'},
      {'nome': 'Carvalhas FC', 'img': 'assets/equipas/2divisaoa/carvalhasfc.png'},
      {'nome': 'ND Andorinhas', 'img': 'assets/equipas/2divisaoa/andorinhas.jpg'},
      {'nome': 'GDC Cristelo', 'img': 'assets/equipas/2divisaoa/cristelo.jpg'},
      {'nome': 'ND Águias do Neiva', 'img': 'assets/equipas/2divisaoa/aguiasneiva.png'},
      {'nome': 'ADCR Silveiros', 'img': 'assets/equipas/2divisaoa/silveiros.png'},
      {'nome': 'Lijó FC', 'img': 'assets/equipas/2divisaoa/lijo.png'},
      {'nome': 'ADRJ S. Martinho', 'img': 'assets/equipas/2divisaoa/smartinho.png'},
      {'nome': 'ARC Sequeade', 'img': 'assets/equipas/2divisaoa/sequeade.png'},
      {'nome': 'AD Milhazes', 'img': 'assets/equipas/2divisaoa/milhazes.jpg'},
      {'nome': 'AD Grimancelos', 'img': 'assets/equipas/2divisaoa/grimancelos.jpg'}
    ],
    3: [
      {'nome': 'GD Fragoso', 'img': 'assets/equipas/2divisaob/fragoso.jpg'},
      {'nome': 'ADCR Águias S. Mamede', 'img': 'assets/equipas/2divisaob/aguiassmamede.png'},
      {'nome': 'A Baluganense CD', 'img': 'assets/equipas/2divisaob/baluganense.png'},
      {'nome': 'ACDR Cambeses', 'img': 'assets/equipas/2divisaob/cambeses.jpg'},
      {'nome': 'Necessidades FC', 'img': 'assets/equipas/2divisaob/necessidadesfc.jpg'},
      {'nome': 'Marca', 'img': 'assets/equipas/2divisaob/marca.png'},
      {'nome': 'UCRA Aborim', 'img': 'assets/equipas/2divisaob/aborim.png'},
      {'nome': 'ARC Várzea', 'img': 'assets/equipas/2divisaob/varzea.png'},
      {'nome': 'GDR Estrelas', 'img': 'assets/equipas/2divisaob/estrelas.jpg'},
      {'nome': 'ND Sta. Eugénia', 'img': 'assets/equipas/2divisaob/staeugenia.jpg'},
      {'nome': 'GD Pedra Furada', 'img': 'assets/equipas/2divisaob/pedrafurada.png'},
      {'nome': 'AD Chorente', 'img': 'assets/equipas/2divisaob/chorente.png'},
      {'nome': 'Lírio do Neiva', 'img': 'assets/equipas/2divisaob/lirioneiva.png'}
    ],
    4: [
      {'nome': 'GDR Campo', 'img': 'assets/equipas/1divisao/campo.png'},
      {'nome': 'ADRC Fonte Coberta', 'img': 'assets/equipas/1divisao/fontecoberta.jpg'},
      {'nome': 'FC Negreiros', 'img': 'assets/equipas/1divisao/negreiros.png'},
      {'nome': 'Leões da Serra FC', 'img': 'assets/equipas/1divisao/leoesdaserra.jpg'},
      {'nome': 'ADC Remelhe', 'img': 'assets/equipas/1divisao/remelhe.jpg'},
      {'nome': 'ACD Carapeços', 'img': 'assets/equipas/1divisao/carapeços.png'},
      {'nome': 'GDR Leocadenses', 'img': 'assets/equipas/1divisao/leocadenses.png'},
      {'nome': 'FC Oliveira', 'img': 'assets/equipas/1divisao/oliveira.png'},
      {'nome': 'GD Águas Santas', 'img': 'assets/equipas/1divisao/aguassantas.jpg'},
      {'nome': 'JCR Perelhal', 'img': 'assets/equipas/1divisao/perelhal.png'},
      {'nome': 'ACD Pereira', 'img': 'assets/equipas/1divisao/pereira.png'},
      {'nome': 'GDRM Paradela', 'img': 'assets/equipas/1divisao/paradela.png'},
      {'nome': 'ADC Bastuço S. João', 'img': 'assets/equipas/1divisao/bastuco.jpg'},
      {'nome': 'Palme FC', 'img': 'assets/equipas/1divisao/palme.jpg'},
      {'nome': 'GD Macieira', 'img': 'assets/equipas/1divisao/macieira.png'},
      {'nome': 'ND Silva', 'img': 'assets/equipas/1divisao/silva.png'},
      {'nome': 'AD Carvalhal', 'img': 'assets/equipas/2divisaoa/carvalhal.png'},
      {'nome': 'GD Creixomil', 'img': 'assets/equipas/2divisaoa/creixomil.png'},
      {'nome': 'GD Feitos', 'img': 'assets/equipas/2divisaoa/feitos.png'},
      {'nome': 'ARC Cossourado', 'img': 'assets/equipas/2divisaoa/cossourado.png'},
      {'nome': 'Carvalhas FC', 'img': 'assets/equipas/2divisaoa/carvalhasfc.png'},
      {'nome': 'ND Andorinhas', 'img': 'assets/equipas/2divisaoa/andorinhas.jpg'},
      {'nome': 'GDC Cristelo', 'img': 'assets/equipas/2divisaoa/cristelo.jpg'},
      {'nome': 'ND Águias do Neiva', 'img': 'assets/equipas/2divisaoa/aguiasneiva.png'},
      {'nome': 'ADCR Silveiros', 'img': 'assets/equipas/2divisaoa/silveiros.png'},
      {'nome': 'Lijó FC', 'img': 'assets/equipas/2divisaoa/lijo.png'},
      {'nome': 'ADRJ S. Martinho', 'img': 'assets/equipas/2divisaoa/smartinho.png'},
      {'nome': 'ARC Sequeade', 'img': 'assets/equipas/2divisaoa/sequeade.png'},
      {'nome': 'AD Milhazes', 'img': 'assets/equipas/2divisaoa/milhazes.jpg'},
      {'nome': 'AD Grimancelos', 'img': 'assets/equipas/2divisaoa/grimancelos.jpg'},
      {'nome': 'GD Fragoso', 'img': 'assets/equipas/2divisaob/fragoso.jpg'},
      {'nome': 'ADCR Águias S. Mamede', 'img': 'assets/equipas/2divisaob/aguiassmamede.png'},
      {'nome': 'A Baluganense CD', 'img': 'assets/equipas/2divisaob/baluganense.png'},
      {'nome': 'ACDR Cambeses', 'img': 'assets/equipas/2divisaob/cambeses.jpg'},
      {'nome': 'Necessidades FC', 'img': 'assets/equipas/2divisaob/necessidadesfc.jpg'},
      {'nome': 'Marca', 'img': 'assets/equipas/2divisaob/marca.png'},
      {'nome': 'UCRA Aborim', 'img': 'assets/equipas/2divisaob/aborim.png'},
      {'nome': 'ARC Várzea', 'img': 'assets/equipas/2divisaob/varzea.png'},
      {'nome': 'GDR Estrelas', 'img': 'assets/equipas/2divisaob/estrelas.jpg'},
      {'nome': 'ND Sta. Eugénia', 'img': 'assets/equipas/2divisaob/staeugenia.jpg'},
      {'nome': 'GD Pedra Furada', 'img': 'assets/equipas/2divisaob/pedrafurada.png'},
      {'nome': 'AD Chorente', 'img': 'assets/equipas/2divisaob/chorente.png'},
      {'nome': 'Lírio do Neiva', 'img': 'assets/equipas/2divisaob/lirioneiva.png'}
    ],
  };

  @override
  void initState() {
    super.initState();
    for (var jogo in widget.boletimAtual) {
      try {
        if (jogo['tipo'] == 'campeao' && jogo['divisao'] is int) {
          final divisao = jogo['divisao'] as int;
          final equipa = (jogo['equipa_casa'] ?? '') as String;
          if (equipa.isNotEmpty) selectedUsuarioPorDivisao[divisao] = equipa;
        }
      } catch (_) {}
    }
  }

  // 1. 🌟 FUNÇÃO AUXILIAR PARA O NOME DA DIVISÃO (1, 2A, 2B)
  String _getDivisionName(int divNum) {
    switch (divNum) {
      case 1:
        return '1ª Divisão';
      case 2:
        return '2ªDivisão A';
      case 3:
        return '2ªDivisão B ';
      case 4:
        return 'Taça Barcelos';
      default:
        return '${divNum}ª Divisão';
    }
  }

  @override
  Widget build(BuildContext context) {
    selectedDivisao ??= 1;
    final div = selectedDivisao;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: widget.isAdmin
          ? AppBar(
        backgroundColor: Colors.black,
        title: const Text('Campeões'),
        actions: [
          if (div != null)
            TextButton.icon(
              icon: Icon(
                apostasFechadas[div] == true ? Icons.lock : Icons.lock_open,
                color: Colors.white,
              ),
              label: Text(
                apostasFechadas[div] == true
                    ? 'Apostas Fechadas'
                    : 'Fechar Apostas',
                style: const TextStyle(color: Colors.white),
              ),
              onPressed: () async {
                final novoEstado = !(apostasFechadas[div] ?? false);
                setState(() {
                  apostasFechadas[div] = novoEstado;
                });

                final snap = await FirebaseFirestore.instance
                    .collection('campeoes')
                    .where('divisao', isEqualTo: div)
                    .get();

                for (var doc in snap.docs) {
                  await doc.reference.update({'campeao': novoEstado});
                }

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    backgroundColor:
                    novoEstado ? Colors.orangeAccent : Colors.green,
                    content: Text(
                      novoEstado
                          ? 'Apostas da ${_getDivisionName(div)} foram fechadas.'
                          : 'Apostas da ${_getDivisionName(div)} foram reabertas.',
                    ),
                  ),
                );
              },
            ),
          if (div != null)
            IconButton(
              icon: const Icon(Icons.undo, color: Colors.white),
              tooltip: 'Anular Campeão (repor pendente)',
              onPressed: () async {
                final snapVencedor = await FirebaseFirestore.instance
                    .collection('campeoes')
                    .where('divisao', isEqualTo: div)
                    .where('campeao_vencedor', isEqualTo: true)
                    .get();

                if (snapVencedor.docs.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content: Text(
                            'Não existe campeão declarado nesta divisão.')),
                  );
                  return;
                }

                for (var doc in snapVencedor.docs) {
                  await doc.reference.update({'campeao_vencedor': false});
                }

                final betsSnapshot = await FirebaseFirestore.instance
                    .collection('bets')
                    .where('mercado', isEqualTo: 'campeao')
                    .get();

                for (var doc in betsSnapshot.docs) {
                  await doc.reference.update({'estado': 'pendente'});
                }

                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                          'Campeão anulado e apostas repostas para "pendente".'),
                    ),
                  );
                }

                setState(() {});
              },
            ),
        ],
      )
          : null,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(4, (i) {
                  final divNum = i + 1;
                  final isSelected = selectedDivisao == divNum;
                  return Expanded(
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          selectedDivisao = divNum;
                        });
                      },
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        decoration: BoxDecoration(
                          color: isSelected ? Colors.amber : Colors.grey[900],
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: isSelected
                              ? [
                            BoxShadow(
                              color: Colors.amber.withOpacity(0.5),
                              blurRadius: 6,
                              offset: const Offset(0, 3),
                            )
                          ]
                              : [],
                        ),
                        child: Center(
                          child: Text(
                            // 2. 🌟 APLICAR A FUNÇÃO AQUI
                            _getDivisionName(divNum),
                            style: TextStyle(
                              color: isSelected ? Colors.black : Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                child: _buildEquipasList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEquipasList() {
    final div = selectedDivisao!;
    final equipasDiv = equipasPorDivisao[div] ?? [];

    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('campeoes')
          .where('divisao', isEqualTo: div)
          .snapshots(),
      builder: (context, snapshot) {
        final data = snapshot.data?.docs ?? [];

        if (data.isNotEmpty) {
          final primeiro = data.first.data() as Map<String, dynamic>;
          apostasFechadas[div] = (primeiro['campeao'] == true);
        }

        final Map<String, Map<String, dynamic>> firebaseEquipas = {};
        for (var doc in data) {
          final d = doc.data() as Map<String, dynamic>?;
          final nome = d?['equipa_casa'];
          if (nome == null || nome is! String) continue;
          firebaseEquipas[nome] = {...d!, 'id': doc.id};
        }

        final equipasComOdds = equipasDiv.map((equipaLocal) {
          final nome = equipaLocal['nome'] ?? 'Sem Nome';
          final img = equipaLocal['img'] ?? 'assets/placeholder.png';
          final firebaseData = firebaseEquipas[nome];
          final odd = firebaseData?['odd'] as num?;
          final id = firebaseData?['id'] as String?;
          final vencedor = firebaseData?['campeao_vencedor'] == true;
          final eliminado = firebaseData?['eliminado'] == true;

          if (eliminado) return null;

          return {
            'nome': nome,
            'img': img,
            'odd': odd,
            'id': id,
            'vencedor': vencedor
          };
        }).where((e) => e != null).map((e) => e!).toList();


        equipasComOdds.sort((a, b) {
          final oddA = a['odd'] ?? double.infinity;
          final oddB = b['odd'] ?? double.infinity;
          return (oddA as num).compareTo(oddB as num);
        });

        return ListView.builder(
          itemCount: equipasComOdds.length,
          itemBuilder: (context, index) {
            final equipa = equipasComOdds[index];
            final nome = equipa['nome'] as String;
            final img = equipa['img'] as String;
            final odd = equipa['odd'] as num?;
            final id = equipa['id'] as String?;
            final vencedor = (equipa['vencedor'] ?? false) as bool;
            final estaSelecionada =
                (selectedUsuarioPorDivisao[div] ?? '') == nome;

            final corCard = vencedor
                ? Colors.greenAccent[100]
                : (estaSelecionada ? Colors.blue[200] : Colors.white);

            return Card(
              color: corCard,
              margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: ListTile(
                leading: Stack(
                  alignment: Alignment.center,
                  children: [
                    CircleAvatar(backgroundImage: AssetImage(img), radius: 22),
                    if (vencedor)
                      const Positioned(
                        right: -2,
                        bottom: -2,
                        child: Icon(Icons.emoji_events,
                            color: Colors.amber, size: 22),
                      ),
                  ],
                ),
                title: Text(
                  nome,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: vencedor ? Colors.green[800] : Colors.black,
                  ),
                ),
                subtitle: (apostasFechadas[div] ?? false)
                    ? const Text('Apostas fechadas',
                    style: TextStyle(color: Colors.grey))
                    : null,
                trailing: widget.isAdmin
                    ? Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      odd != null ? odd.toStringAsFixed(2) : '--',
                      style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                          color: Colors.black),
                    ),
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: () async {
                        if (id == null) return;
                        // ELIMINAR EQUIPA
                        await FirebaseFirestore.instance.collection('campeoes').doc(id).update({
                          'eliminado': true
                        });
                      },
                      child: const Icon(Icons.delete_forever, color: Colors.red, size: 22),
                    ),
                    const SizedBox(width: 8),
                    const Icon(Icons.edit, size: 18, color: Colors.grey),
                  ],
                )
                    : Text(
                  odd != null ? odd.toStringAsFixed(2) : '--',
                  style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      color: Colors.black),
                ),
                onTap: () async {
                  // ADMIN
                  if (widget.isAdmin) {
                    if (apostasFechadas[div] ?? false) {
                      if (id == null) return;
                      final confirm = await showDialog<bool>(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          title: const Text('Confirmar Campeão'),
                          content: Text(
                              'Desejas declarar "$nome" como campeão da ${_getDivisionName(div)}?'), // 💡 Texto atualizado
                          actions: [
                            TextButton(
                                onPressed: () => Navigator.pop(ctx, false),
                                child: const Text('Cancelar')),
                            ElevatedButton(
                                onPressed: () => Navigator.pop(ctx, true),
                                child: const Text('Confirmar')),
                          ],
                        ),
                      );
                      if (confirm != true) return;

                      // ✅ Define campeão vencedor
                      final snap = await FirebaseFirestore.instance
                          .collection('campeoes')
                          .where('divisao', isEqualTo: div)
                          .get();
                      for (var doc in snap.docs) {
                        await doc.reference.update({
                          'campeao_vencedor': doc.id == id,
                          'campeao': true
                        });
                      }

// ✅ Atualiza apostas do tipo "campeao"
                      final betsSnap = await FirebaseFirestore.instance
                          .collection('bets')
                          .where('tipo', isEqualTo: 'campeao')
                          .get();

                      for (var betDoc in betsSnap.docs) {
                        final selecoes = List<Map<String, dynamic>>.from(betDoc['selecoes'] ?? []);
                        bool acertou = false;

                        for (var sel in selecoes) {
                          // Note: O sel['jogo_id'] deve conter o ID do documento 'campeoes' (id)
                          // O seu código atual verifica 'sel['jogo_id'] == id'
                          if (sel['mercado'] == 'campeao' && sel['jogo_id'] == id) {
                            // Ganhou esta seleção
                            sel['resultado'] = 'ganha';
                            acertou = true;
                          } else if (sel['mercado'] == 'campeao') {
                            sel['resultado'] = 'perdida';
                          }
                        }

                        // Atualiza o estado da Aposta principal (documento 'bets')
                        // A aposta de campeão é sempre de uma seleção, então o estado é direto.
                        if(selecoes.length == 1) {
                          await betDoc.reference.update({
                            'selecoes': selecoes,
                            'estado': acertou ? 'ganha' : 'perdida',
                          });
                        }
                      }


                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                          content: Text(
                              '$nome foi declarado campeão da ${_getDivisionName(div)}!'), // 💡 Texto atualizado
                          backgroundColor: Colors.green,
                        ));
                      }

                      setState(() {});
                      return;
                    } else {
                      final novoValor = await _editarOddDialog(
                          context, nome, (odd ?? 0).toDouble());
                      if (novoValor != null) {
                        final docRef = id != null
                            ? FirebaseFirestore.instance
                            .collection('campeoes')
                            .doc(id)
                            : FirebaseFirestore.instance
                            .collection('campeoes')
                            .doc();
                        await docRef.set({
                          'id': docRef.id,
                          'equipa_casa': nome,
                          'divisao': div,
                          'odd': novoValor,
                          'campeao': apostasFechadas[div] ?? false,
                        }, SetOptions(merge: true));
                      }
                      return;
                    }
                  }

                  // USER
                  if (!widget.isAdmin &&
                      !(apostasFechadas[div] ?? false)) {
                    if (selectedUsuarioPorDivisao[div] == nome) {
                      setState(() {
                        selectedUsuarioPorDivisao[div] = null;
                        widget.boletimAtual.removeWhere((jogo) =>
                        jogo['tipo'] == 'campeao' &&
                            jogo['divisao'] == div &&
                            (jogo['equipa_casa'] ?? '') == nome);
                      });
                      widget.onOpenModal?.call({
                        'remover': true,
                        'equipa_casa': nome,
                        'divisao': div
                      });
                      return;
                    }

                    final jaTemCampeaoMesmaDivisao =
                    widget.boletimAtual.any((jogo) {
                      final tipo = jogo['tipo'] ?? '';
                      final divisao = jogo['divisao'];
                      return tipo == 'campeao' && divisao == div;
                    });

                    if (jaTemCampeaoMesmaDivisao) {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                        content: Text(
                            'Já escolheste uma equipa da ${_getDivisionName(div)}. Remove-a primeiro.'), // 💡 Texto atualizado
                        backgroundColor: Colors.redAccent,
                        duration: const Duration(seconds: 2),
                      ));
                      return;
                    }

                    if (odd == null) return;

                    final novoJogo = {
                      'id': id ?? '',
                      'equipa_casa': nome,
                      'equipa_fora': '',
                      'odd': odd.toDouble(),
                      'divisao': div,
                      'data': Timestamp.fromDate(DateTime(2027, 6, 30)),
                      'tipo': 'campeao',
                      // Adicionar mercado e jogo_id para corresponder à lógica de avaliação (verificação na lógica do ADMIN)
                      'mercado': 'campeao',
                      'jogo_id': id,
                    };

                    setState(() {
                      selectedUsuarioPorDivisao[div] = nome;
                      widget.boletimAtual
                          .add(Map<String, dynamic>.from(novoJogo));
                    });

                    widget.onOpenModal?.call(novoJogo);
                  }
                },
              ),
            );
          },
        );
      },
    );
  }

  Future<double?> _editarOddDialog(
      BuildContext context, String equipa, double oddAtual) async {
    final controller =
    TextEditingController(text: oddAtual > 0 ? oddAtual.toStringAsFixed(2) : '');
    return showDialog<double>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Editar Odd - $equipa'),
          content: TextField(
            controller: controller,
            keyboardType:
            const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(labelText: 'Nova Odd'),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancelar')),
            ElevatedButton(
              onPressed: () {
                final novoValor = double.tryParse(controller.text);
                if (novoValor != null && novoValor > 0) {
                  Navigator.pop(context, novoValor);
                }
              },
              child: const Text('Salvar'),
            ),
          ],
        );
      },
    );
  }
}
