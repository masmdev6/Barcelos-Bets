import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

const Color _gradientStart = Color(0xFFE53935);
const Color _gradientEnd = Color(0xFFEF9A9A);
const Color _selectedOddColor = Colors.blue;
const Color _primaryTextColor = Color(0xFF333333);
const Color _boostColor = Color(0xFF0072FF);

class GradientBackground extends StatelessWidget {
  final Widget child;
  const GradientBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [_gradientStart, _gradientEnd],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: child,
    );
  }
}

class MinhasApostasScreen extends StatefulWidget {
  final String userNome;
  const MinhasApostasScreen({super.key, required this.userNome});

  @override
  State<MinhasApostasScreen> createState() => _MinhasApostasScreenState();
}

class _MinhasApostasScreenState extends State<MinhasApostasScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  // 🟢 Mapeamento local das equipas para as imagens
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
      {'nome': 'AD Milhazes', 'img': 'assets/equipas/2divisaoa/milhazes.png'},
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
  };

  // ⭐️ NOVO MAPA DE FÁCIL ACESSO: equipa_nome -> equipa_img_path
  late Map<String, String> equipasMap;


  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    // 1. Inicializa equipasMap
    equipasMap = _buildEquipasMap();
  }

  // 2. Função para construir o mapa de equipas
  Map<String, String> _buildEquipasMap() {
    final Map<String, String> map = {};
    for (var list in equipasPorDivisao.values) {
      for (var team in list) {
        map[team['nome']!] = team['img']!;
      }
    }
    return map;
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Color _getStateColor(String estado) {
    switch (estado) {
      case 'ganha':
        return Colors.green.shade600;
      case 'perdida':
        return Colors.red.shade600;
      default:
        return Colors.orange.shade600;
    }
  }

  void _showBetDetails(Map<String, dynamic> aposta) {
    // 3. Tipagem das seleções corrigida para List<dynamic>
    final List<dynamic> selecoes = aposta['selecoes'] is List ? (aposta['selecoes'] as List) : [];
    final isBoost = aposta['tipo'] == 'boost_bet';
    final isCampeao = aposta['tipo'] == 'campeao';

    showDialog(
      context: context,
      builder: (context) {
        final String title = isBoost
            ? 'Detalhes da Boost: ${aposta['boost_title'] ?? 'Aposta Especial'}'
            : 'Detalhes da Aposta:';

        return AlertDialog(
          title: Text(title,
              style: const TextStyle(fontWeight: FontWeight.bold, color: _primaryTextColor)),
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildDetailRow(
                  'Odd Total',
                  ' ${(aposta['odd_total'] is num ? (aposta['odd_total'] as num).toStringAsFixed(2) : aposta['odd_total']?.toString() ?? '-') }',
                  color: isBoost ? _boostColor : _selectedOddColor,
                ),
                _buildDetailRow(
                  'Valor Apostado',
                  '€${(aposta['valor'] is num ? (aposta['valor'] as num).toStringAsFixed(2) : aposta['valor']?.toString() ?? '-') }',
                ),
                _buildDetailRow(
                  'Potencial Retorno',
                  '€${(aposta['potencial_retorno'] is num ? (aposta['potencial_retorno'] as num).toStringAsFixed(2) : aposta['potencial_retorno']?.toString() ?? '-') }',
                  color: Colors.green,
                ),
                const Divider(height: 25),
                const Text('Seleções:',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: _primaryTextColor)),
                const SizedBox(height: 10),

                ...selecoes.map((s) {
                  final selecaoMap = s as Map<String, dynamic>; // 4. Cast para Map<String, dynamic>
                  final resultado = selecaoMap['resultado'] ?? 'pendente';
                  final corResultado = _getStateColor(resultado);
                  String apostaDetalhe = '';

                  // LÓGICA ATUALIZADA PARA apostaDetalhe
                  if (isCampeao) {
                    apostaDetalhe = 'Campeão'; // Texto para aposta de campeão
                  } else if (isBoost) {
                    apostaDetalhe = 'BOOST';
                  } else {
                    final tipo = selecaoMap['equipa_escolhida'];
                    switch (tipo) {
                      case 'casa':
                        apostaDetalhe = ' ${selecaoMap['equipa_casa']}';
                        break;
                      case 'fora':
                        apostaDetalhe = ' ${selecaoMap['equipa_fora']}';
                        break;
                      case 'empate':
                        apostaDetalhe = ' Empate';
                        break;
                      case 'btts_sim':
                        apostaDetalhe = ' Ambas Marcam — Sim';
                        break;
                      case 'btts_nao':
                        apostaDetalhe = ' Ambas Marcam — Não';
                        break;
                      case 'over25':
                        apostaDetalhe = ' Mais de 2.5 Golos';
                        break;
                      case 'under25':
                        apostaDetalhe = ' Menos de 2.5 Golos';
                        break;
                      case 'dupla_1x':
                        apostaDetalhe = ' Dupla Chance 1X';
                        break;
                      case 'dupla_x2':
                        apostaDetalhe = ' Dupla Chance X2';
                        break;
                      case 'dupla_12':
                        apostaDetalhe = ' Dupla Chance 12';
                        break;
                      default:
                        apostaDetalhe = ' ${tipo ?? '-'}';
                    }
                  }

                  // 5. Usa o novo equipasMap
                  final imgCasa = equipasMap[selecaoMap['equipa_casa']] ?? 'assets/default_team.png';
                  final imgFora = equipasMap[selecaoMap['equipa_fora']] ?? 'assets/default_team.png';
                  final equipaCampeaoNome = selecaoMap['equipa_casa'] ?? 'Desconhecida';


                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8.0),
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: corResultado.withOpacity(0.3)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // ➡️ LÓGICA ATUALIZADA PARA EXIBIR A LINHA DE EQUIPAS/BOOST
                          if (isCampeao)
                          // 1. Aposta de Campeão
                            Row(
                              children: [
                                ClipOval(
                                  child: Image.asset(
                                    imgCasa, // Assume que 'equipa_casa' é a equipa campeã
                                    width: 28,
                                    height: 28,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) =>
                                    const Icon(Icons.emoji_events, size: 22, color: Colors.amber),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    '$equipaCampeaoNome Campeão',
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold, color: _boostColor),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            )
                          else if (isBoost)
                          // 2. Aposta Boost (Nova alteração: mostra apenas ícone e título)
                            Row(
                              children: [
                                const Icon(Icons.bolt, color: _boostColor, size: 28),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    aposta['boost_title'] ?? 'Aposta Boost Especial',
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold, color: _boostColor),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            )
                          else
                          // 3. Aposta Simples/Múltipla (Mantém o 'vs')
                            Row(
                              children: [
                                ClipOval(
                                  child: Image.asset(
                                    imgCasa,
                                    width: 28,
                                    height: 28,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) =>
                                    const Icon(Icons.sports_soccer, size: 22, color: Colors.grey),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                const Text('vs', style: TextStyle(fontWeight: FontWeight.bold)),
                                const SizedBox(width: 8),
                                ClipOval(
                                  child: Image.asset(
                                    imgFora,
                                    width: 28,
                                    height: 28,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) =>
                                    const Icon(Icons.sports_soccer, size: 22, color: Colors.grey),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    '${selecaoMap['equipa_casa']} vs ${selecaoMap['equipa_fora']}',
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold, color: _primaryTextColor), // Corrigida para primaryTextColor
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          // ⬅️ FIM DA LÓGICA ATUALIZADA (Row de Equipas)

                          const SizedBox(height: 6),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                // 6. Correção de segurança: 'odd' pode ser num ou string
                                child: Text(
                                  '$apostaDetalhe ${(selecaoMap['odd'] as num?)?.toStringAsFixed(2) ?? '-'}',
                                  style: const TextStyle(fontSize: 13, color: _primaryTextColor),
                                ),
                              ),
                              Chip(
                                label: Text(
                                  resultado.toUpperCase(),
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold),
                                ),
                                backgroundColor: corResultado,
                                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 0),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Fechar', style: TextStyle(color: _gradientStart)),
            ),
          ],
        );
      },
    );
  }

  Widget _buildDetailRow(String label, String value, {Color color = _primaryTextColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text('$label:', style: const TextStyle(fontSize: 15)),
          Text(value,
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: color)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: _gradientStart,
          foregroundColor: Colors.white,
          title: const Text('Minhas Apostas'),
          bottom: TabBar(
            controller: _tabController,
            labelStyle: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
            unselectedLabelStyle:
            const TextStyle(fontWeight: FontWeight.normal, color: Colors.white70),
            indicatorColor: Colors.white,
            tabs: const [
              Tab(text: 'Pendentes'),
              Tab(text: 'Terminadas'),
              Tab(text: 'Ganhos'),
            ],
          ),
        ),
        body: TabBarView(
          controller: _tabController,
          children: [
            _buildApostasList('pendente'),
            _buildApostasList('ganha', extra: 'perdida'),
            _buildApostasList('ganha'),
          ],
        ),
      ),
    );
  }

  Widget _buildApostasList(String estado, {String? extra}) {
    final betsRef = FirebaseFirestore.instance
        .collection('bets')
        .where('user_nome', isEqualTo: widget.userNome);

    return StreamBuilder<QuerySnapshot>(
      stream: betsRef.snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: Colors.white));
        }

        if (snapshot.hasError) {
          return const Center(
              child: Text('Erro ao carregar apostas', style: TextStyle(color: Colors.white)));
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const Center(
              child: Text('Sem apostas encontradas', style: TextStyle(color: Colors.white70)));
        }

        final docs = snapshot.data!.docs.where((d) {
          final estadoAposta = d['estado'];

          if (estado == 'pendente') {
            // Só mostra pendentes de verdade
            return estadoAposta == 'pendente';
          } else if (estado == 'ganha' && extra == 'perdida') {
            // Aba "Terminadas": inclui ganhas e perdidas
            return estadoAposta == 'ganha' || estadoAposta == 'perdida';
          } else if (estado == 'ganha' && extra == null) {
            // Aba "Ganhos": só ganhas
            return estadoAposta == 'ganha';
          }
          return false;
        }).toList();


        if (docs.isEmpty) {
          String msg = estado == 'pendente'
              ? 'Nenhuma aposta pendente'
              : estado == 'ganha' && extra == null
              ? 'Nenhuma aposta ganha'
              : 'Nenhuma aposta terminada';
          return Center(child: Text(msg, style: const TextStyle(color: Colors.white70)));
        }

        docs.sort((a, b) {
          final dataA = (a['data'] is Timestamp)
              ? (a['data'] as Timestamp).toDate()
              : DateTime.tryParse(a['data']?.toString() ?? '') ?? DateTime(0);
          final dataB = (b['data'] is Timestamp)
              ? (b['data'] as Timestamp).toDate()
              : DateTime.tryParse(b['data']?.toString() ?? '') ?? DateTime(0);
          return dataB.compareTo(dataA);
        });

        return ListView.builder(
          itemCount: docs.length,
          itemBuilder: (context, i) {
            final aposta = docs[i].data() as Map<String, dynamic>;
            final estadoAtual = aposta['estado'];
            final corEstado = _getStateColor(estadoAtual);
            final List selecoes = aposta['selecoes'] is List ? (aposta['selecoes'] as List) : [];
            final bool isMultipla = selecoes.length > 1;
            final Map<String, dynamic>? primeiraSelecao = selecoes.isNotEmpty
                ? (selecoes.first is Map ? selecoes.first as Map<String, dynamic> : null)
                : null;

            final imgCasa = equipasMap[primeiraSelecao?['equipa_casa']] ?? 'assets/default_team.png';
            final imgFora = equipasMap[primeiraSelecao?['equipa_fora']] ?? 'assets/default_team.png';


            return Card(
              margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
                side: BorderSide(color: corEstado.withOpacity(0.4), width: 1),
              ),
              child: ListTile(
                onTap: () => _showBetDetails(aposta),
                contentPadding: const EdgeInsets.all(15),
                leading: Builder(
                  builder: (_) {
                    final tipo = aposta['tipo'] ?? '';
                    final isBoost = tipo == 'boost_bet';
                    final isCampeao = tipo == 'campeao';

                    if (isMultipla) {
                      // 🟡 Ícone de lista para apostas múltiplas
                      return const Icon(Icons.list_alt, color: _primaryTextColor, size: 30);
                    }

                    if (isCampeao) {
                      // 🟢 Apenas imagem da equipa campeã (sem VS)
                      final img = equipasMap[primeiraSelecao?['equipa_casa']] ?? 'assets/default_team.png';
                      return ClipOval(
                        child: Image.asset(
                          img,
                          width: 32,
                          height: 32,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) =>
                          const Icon(Icons.emoji_events, color: Colors.amber, size: 30),
                        ),
                      );
                    }

                    if (isBoost) {
                      // 🔵 Boost aposta (mantém como está)
                      return const Icon(Icons.bolt, color: _boostColor, size: 30);
                    }

                    // ⚪ Aposta simples (duas equipas)
                    return Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ClipOval(
                          child: Image.asset(
                            imgCasa,
                            width: 28,
                            height: 28,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) =>
                            const Icon(Icons.sports_soccer, color: Colors.grey),
                          ),
                        ),
                        const SizedBox(width: 4),
                        ClipOval(
                          child: Image.asset(
                            imgFora,
                            width: 28,
                            height: 28,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) =>
                            const Icon(Icons.sports_soccer, color: Colors.grey),
                          ),
                        ),
                      ],
                    );
                  },
                ),

                title: Text(
                  'Ganhos possíveis: €${(aposta['potencial_retorno'] as num?)?.toStringAsFixed(2) ?? '-'}',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: aposta['estado'] == 'ganha'
                        ? Colors.green.shade700 // Cor um pouco mais escura para contraste
                        : aposta['estado'] == 'perdida'
                        ? Colors.red.shade700 // Cor um pouco mais escura para contraste
                        : _primaryTextColor,
                  ),
                ),
                subtitle: Text(
                      () {
                    final tipo = aposta['tipo'] ?? '';
                    if (tipo == 'campeao') {
                      // 🏆 Mostra só o nome da equipa e "Campeão"
                      return '${primeiraSelecao?['equipa_casa'] ?? 'Equipa Desconhecida'} Campeão';
                    } else if (isMultipla) {
                      // 🧾 Múltipla
                      return 'MÚLTIPLA (${selecoes.length} jogos)';
                    } else if (tipo == 'boost_bet') {
                      // ⚡ Boost aposta
                      return aposta['boost_title'] ?? 'Boost Especial';
                    } else {
                      // ⚽ Simples
                      return '${primeiraSelecao?['equipa_casa'] ?? 'N/A'} vs ${primeiraSelecao?['equipa_fora'] ?? 'N/A'}';
                    }
                  }(),
                  style: const TextStyle(fontSize: 14),
                ),
                trailing: Chip(
                  label: Text(
                    estadoAtual.toUpperCase(),
                    style: const TextStyle(
                        color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                  ),
                  backgroundColor: corEstado,
                ),
              ),
            );
          },
        );
      },
    );
  }
}
