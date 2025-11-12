// home_screen.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'dart:async';
import 'login_screen.dart';
import 'minhas_apostas_screen.dart';
import 'ranking_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'rewarded_ad_widget.dart';
import 'campeoes_screen.dart';
import 'package:auto_size_text/auto_size_text.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

// --- CORES TEMA ---
const Color _gradientStart = Color(0xFFB71C1C); // Vermelho escuro
const Color _gradientEnd   = Color(0xFFE53935); // Vermelho vibrante
const Color _selectedOddColor = Colors.blue;    // Azul para seleção de Odds
const Color _primaryTextColor = Color(0xFF333333); // Texto Principal (Preto Escuro)

// CORES DE RANKING (Mantidas aqui para acesso da HomeScreen e GradientBackground)


// Widget para o Fundo Gradiente (Mantido aqui, é a base visual)
class GradientBackground extends StatelessWidget {
  final Widget child;
  const GradientBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            _gradientStart,
            _gradientEnd,
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: child,
    );
  }
}

// =========================================================================
// WIDGET NOVO: ANIMAÇÃO DE DETALHES DA VITÓRIA (CONTAGEM DE TOKENS)
// =========================================================================
class WinDetailsOverlay extends StatefulWidget {
  final List<QueryDocumentSnapshot> winBets;
  final double totalWinAmount;
  final VoidCallback onDismiss;

  const WinDetailsOverlay({
    super.key,
    required this.winBets,
    required this.totalWinAmount,
    required this.onDismiss,
  });

  @override
  State<WinDetailsOverlay> createState() => _WinDetailsOverlayState();
}

class _WinDetailsOverlayState extends State<WinDetailsOverlay> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _countAnimation;

  // Estado para controlar a exibição da lista de detalhes
  bool _showDetails = false;

  // Valor atualmente sendo exibido no contador
  double _animatedValue = 0.0;

  @override
  void initState() {
    super.initState();
    // A duração total da animação deve ser reduzida (e.g., de 3s para 1.5s)
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500), // <-- ALTERADO PARA 1.5 SEGUNDOS
    );

    // 1. Animação de escala para o efeito "raios"/explosão (0s a 0.5s)
    _scaleAnimation = Tween<double>(begin: 0.1, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.5, curve: Curves.elasticOut),
      ),
    );

    // 2. Animação de contagem do valor ganho
    _countAnimation = Tween<double>(begin: 0.0, end: widget.totalWinAmount).animate(
      CurvedAnimation(
        parent: _controller,
        // CORREÇÃO: Começa em 0.0 (início) e termina em 1.0 (fim dos 1.5 segundos)
        curve: const Interval(0.0, 1.0, curve: Curves.easeInQuad),
      ),
    )..addListener(() {
      if (mounted) {
        setState(() {
          // Atualiza o valor enquanto a animação do contador corre
          _animatedValue = _countAnimation.value;
        });
      }
    });

    // Inicia a animação
    _controller.forward().whenComplete(() {
      // Mostra a lista de detalhes após a contagem terminar
      if (mounted) {
        setState(() {
          _showDetails = true;
        });
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // Helper para formatar o nome da aposta
  String _formatarApostaNome(Map<String, dynamic> aposta) {
    if (aposta['tipo'] == 'boost_bet') {
      return '⚡ Boost: ${aposta['boost_title'] ?? 'Aposta Especial'}';
    }

    final selections = aposta['selecoes'] as List;
    if (selections.length == 1) {
      final sel = selections.first;
      return '${sel['equipa_casa']} vs ${sel['equipa_fora']}';
    }

    return 'Múltipla de ${selections.length} jogos';
  }


  @override
  Widget build(BuildContext context) {
    return Container(
      // Fundo escuro semi-transparente
      color: Colors.black.withOpacity(0.8),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Efeito de Raios/Explosão (Sempre visível, mas desvanece no final)
          Positioned.fill(
            child: Center(
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, child) {
                  // A opacidade diminui após a explosão inicial
                  final double opacity = _controller.value < 0.5 ? 1.0 : (1.0 - (_controller.value - 0.5) * 2).clamp(0.0, 1.0);

                  return Opacity(
                    opacity: opacity,
                    child: ScaleTransition(
                      scale: _scaleAnimation,
                      child: const Icon(
                        Icons.bolt,
                        color: Colors.yellow,
                        size: 300,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),

          // Conteúdo central (Valor Ganho e Detalhes)
          Center(
            child: Container(
              constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.9),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: Colors.green.shade700, width: 4),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.emoji_events, color: Colors.amber, size: 40),
                  const Text(
                    'PARABÉNS! VOCÊ GANHOU!',
                    style: TextStyle(
                      color: Color(0xFF388E3C), // Dark Green
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 10),

                  // Contador de Tokens
                  AnimatedBuilder(
                    animation: _controller,
                    builder: (context, child) {
                      return Text(
                        '€${_animatedValue.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontSize: 48,
                          fontWeight: FontWeight.bold,
                          color: _selectedOddColor,
                        ),
                      );
                    },
                  ),

                  // Lista de Apostas (Aparece após a animação)
                  AnimatedOpacity(
                    opacity: _showDetails ? 1.0 : 0.0,
                    duration: const Duration(milliseconds: 500),
                    child: _showDetails
                        ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Divider(height: 30),
                        const Text('Apostas resolvidas como GANHAS:', style: TextStyle(fontWeight: FontWeight.bold)),

                        ...widget.winBets.map((doc) {
                          final aposta = doc.data() as Map<String, dynamic>;
                          final retorno = (aposta['potencial_retorno'] as num).toDouble();
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4.0),
                            child: Row(
                              children: [
                                const Icon(Icons.check_circle, color: Colors.green, size: 18),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    _formatarApostaNome(aposta),
                                    style: const TextStyle(fontSize: 14),
                                  ),
                                ),
                                Text(
                                  '+€${retorno.toStringAsFixed(2)}',
                                  style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green),
                                ),
                              ],
                            ),
                          );
                        }).toList(),

                        const SizedBox(height: 20),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: widget.onDismiss,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _gradientStart,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                            child: const Text('OK, Ver Apostas'),
                          ),
                        )
                      ],
                    )
                        : const SizedBox(
                      height: 100,
                      child: Center(child: CircularProgressIndicator()),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// =========================================================================
// FIM DO WIDGET DE DETALHES DA VITÓRIA
// =========================================================================


// Classe BetSelection (Mantida)
class BetSelection {
  final String jogoId;
  final String equipaCasa;
  final String equipaFora;
  final String equipaEscolhida;
  final double odd;
  final String mercado;
  final DateTime dataJogo;

  // novo campo opcional
  final int? divisao;

  BetSelection({
    required this.jogoId,
    required this.equipaCasa,
    required this.equipaFora,
    required this.equipaEscolhida,
    required this.odd,
    required this.mercado,
    required this.dataJogo,
    this.divisao, // opcional para compatibilidade
  });


  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          other is BetSelection &&
              runtimeType == other.runtimeType &&
              jogoId == other.jogoId &&
              equipaEscolhida == other.equipaEscolhida;

  @override
  int get hashCode => Object.hash(jogoId, equipaEscolhida);
}

// Classe HomeScreen
// Adiciona WidgetsBindingObserver para monitorizar o ciclo de vida da app
class HomeScreen extends StatefulWidget {
  final Map<String, dynamic> userData;
  const HomeScreen({super.key, required this.userData});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

// =========================================================================
// CLASSE STATE COM NOVIDADES DE CICLO DE VIDA E ANIMAÇÃO PERSISTENTE
// =========================================================================
class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {

  int _selectedIndex = 0;


  Stream<QuerySnapshot> _getGamesStream() {
    return FirebaseFirestore.instance
        .collection('jogos')
        .where('estado', isEqualTo: 'aberto')
        .where('divisao', isEqualTo: (_selectedIndex + 1).toInt())
        .orderBy('data')
        .snapshots();
  }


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
    5: [
      // equipas da liga dos campeões
    ],
  };



  final gamesRef = FirebaseFirestore.instance.collection('jogos');
  final betsRef = FirebaseFirestore.instance.collection('bets');
  bool showingAd = false;
//aaa
  List<BetSelection> betSlip = [];
  Map<String, dynamic>? boostData;
  Duration boostRemaining = Duration.zero;
  Timer? _boostTimer;
  // Variável de estado para a animação de vitória
  bool _showWinAnimation = false;

  // NOVO: Dados para o overlay da vitória
  List<QueryDocumentSnapshot>? _pendingWinBets;
  double _totalWinAmount = 0.0;


  @override
  void initState() {
    super.initState();
    // Adiciona o Observer para saber quando a app é reativada
    WidgetsBinding.instance.addObserver(this);
    _fetchBoost();

    // NOVO: Verifica imediatamente se há vitórias pendentes ao iniciar
    _checkAndShowPendingWinAnimation();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this); // Remove o Observer
    _boostTimer?.cancel();
    super.dispose();
  }

  // NOVO: Lida com a reativação da app
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // A aplicação voltou para o primeiro plano
      _checkAndShowPendingWinAnimation();
    }
  }

  // =========================================================================
  // MÉTODO: VERIFICA E MOSTRA ANIMAÇÃO PENDENTE (ATUALIZADO)
  // =========================================================================
  // home_screen.dart -> _checkAndShowPendingWinAnimation
  Future<void> _checkAndShowPendingWinAnimation() async {
    if (!mounted || _showWinAnimation) return;

    // 1. Procura apostas ganhas pelo utilizador, mas com animacao_vista: false
    final winSnap = await FirebaseFirestore.instance
        .collection('bets')
        .where('user_nome', isEqualTo: widget.userData['nome'])
        .where('estado', isEqualTo: 'ganha')
        .where('animacao_vista', isEqualTo: false)
        .get();

    if (winSnap.docs.isNotEmpty) {
      final List<QueryDocumentSnapshot> docsToUpdate = winSnap.docs;
      double totalReturn = 0.0;

      for (var doc in docsToUpdate) {
        // CORREÇÃO: Cast explícito de doc.data() para Map
        final aposta = doc.data() as Map<String, dynamic>;
        totalReturn += (aposta['potencial_retorno'] as num).toDouble();

        // 3. Marca a aposta como "vista" ANTES de acionar o overlay.
        // ...
        await doc.reference.update({'animacao_vista': true});
      }

      // ... (restante do código)
      setState(() {
        _pendingWinBets = docsToUpdate;
        _totalWinAmount = totalReturn;
        _showWinAnimation = true;
      });
    }
  }
  // ----------------------------------------------------
  // --- MÉTODO PRINCIPAL PARA TERMINAR SESSÃO (LOGOUT) ---
  // ----------------------------------------------------
  Future<void> _logout() async { // 💡 MUDANÇA 2: Método de Logout
    final prefs = await SharedPreferences.getInstance(); //

    // 1. Limpa o estado de login guardado (Assumindo as chaves do login_page.dart)
    await prefs.setBool('is_logged_in', false); //
    await prefs.remove('user_id'); //

    // 2. Navega para a LoginPage limpando toda a pilha de navegação
    if (mounted) {
      // Navega para a rota de login ('/') e remove todas as rotas anteriores,
      // prevenindo que o utilizador consiga voltar à Home com o botão 'voltar'.
      Navigator.of(context).pushNamedAndRemoveUntil(
        '/', // Altere para o nome da sua rota de Login se não for '/'
            (Route<dynamic> route) => false,
      );
    }
  }

  // =========================================================================
  // MÉTODO PARA VISIBILIDADE DO BOOST (Mantido)
  // =========================================================================
  Future<void> _fetchBoost() async {
    try {
      final query = await FirebaseFirestore.instance
          .collection('boost_bet')
          .where('divisao', isEqualTo: _selectedIndex + 1)
          .where('is_active', isEqualTo: true)
          .orderBy('end_time', descending: false)
          .limit(1)
          .get();

      if (query.docs.isNotEmpty) {
        final doc = query.docs.first;
        final data = doc.data();
        final endTime = (data['end_time'] as Timestamp).toDate();
        final now = DateTime.now();
        final isResolved = data['result'] != null;
        final isExpired = now.isAfter(endTime);
        final isRunning = data['is_active'] == true && !isResolved && !isExpired;
        final isAdmin = widget.userData['role'] == 'admin';

        _boostTimer?.cancel();

        if (isRunning) {
          setState(() {
            boostData = data;
            boostRemaining = endTime.difference(now);
          });
          _startBoostCountdown(endTime);
        } else if (isAdmin && isExpired && !isResolved) {
          setState(() {
            boostData = data;
            boostRemaining = Duration.zero;
          });
        } else {
          setState(() => boostData = null);
        }
      } else {
        setState(() => boostData = null);
      }
    } catch (e) {
      debugPrint("Erro ao buscar boost: $e");
      setState(() => boostData = null);
    }
  }



  void _startBoostCountdown(DateTime endTime) {
    _boostTimer?.cancel();
    _boostTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      final now = DateTime.now();
      if (now.isAfter(endTime)) {
        timer.cancel();
        _fetchBoost();
      } else {
        setState(() => boostRemaining = endTime.difference(now));
      }
    });
  }

  String _formatDuration(Duration duration) {
    final m = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
    return "$m:$s";
  }

  // =========================================================================
  // MÉTODO: RESOLVER BOOST (CORRIGIDO PARA LEITURA SEGURA DO SALDO)
  // =========================================================================
  Future<void> _resolveBoostBet(String result) async {
    if (boostData == null) return;

    try {
      final boostQuery = await FirebaseFirestore.instance
          .collection('boost_bet')
          .where('divisao', isEqualTo: _selectedIndex + 1)
          .where('is_active', isEqualTo: true)
          .limit(1)
          .get();

      if (boostQuery.docs.isEmpty) return;

      final boostDocRef = boostQuery.docs.first.reference;
      final isWinner = result == 'ganha';

      // 1. Marca a boost como resolvida e inativa
      await boostDocRef.update({
        'is_active': false,
        'result': result, // 'ganha' or 'perdida'
        'resolution_time': Timestamp.now(),
      });

      // 2. Encontra todas as apostas boost pendentes
      final pendingBoostBetsSnap = await FirebaseFirestore.instance
          .collection('bets')
          .where('estado', isEqualTo: 'pendente')
          .where('tipo', isEqualTo: 'boost_bet')
          .get();

      // 3. Atualiza o estado de cada aposta e credita os ganhos se ganhou
      for (var betDoc in pendingBoostBetsSnap.docs) {
        final aposta = betDoc.data();
        final estadoFinal = isWinner ? 'ganha' : 'perdida';

        // 3a. Atualiza o estado da aposta
        final updatedSelections = (aposta['selecoes'] as List).map((sel) {
          sel['resultado'] = estadoFinal;
          return sel;
        }).toList();

        await betDoc.reference.update({
          'estado': estadoFinal,
          'selecoes': updatedSelections,
          // NOVO: Define animacao_vista como false se for ganha
          if (isWinner) 'animacao_vista': false,
        });

        // 3b. Credita os ganhos
        if (isWinner) {
          final userNome = aposta['user_nome'] as String;
          final retorno = (aposta['potencial_retorno'] as num).toDouble();

          final userSnap = await FirebaseFirestore.instance.collection('users')
              .where('nome', isEqualTo: userNome)
              .limit(1)
              .get();

          if (userSnap.docs.isNotEmpty) {
            final userDocRef = userSnap.docs.first.reference;
            final userDataDoc = userSnap.docs.first.data();

            // CORREÇÃO: Acede o saldo de forma segura, tratando null ou ausência como 0.0
            final currentSaldo = (userDataDoc['saldo'] as num?)?.toDouble() ?? 0.0;final novoSaldo = currentSaldo + retorno;

// Dados essenciais para garantir que o documento NÃO é criado apenas com 'saldo'.
            final Map<String, dynamic> updateData = {
              'saldo': novoSaldo,
            };

// --- Inclusão de Campos Base (Segurança) ---
// Estes campos são obtidos da data de login (widget.userData)
            if (widget.userData.containsKey('nome')) {
              updateData['nome'] = widget.userData['nome'];
            }
            if (widget.userData.containsKey('password')) {
              updateData['password'] = widget.userData['password'];
            }
            if (widget.userData.containsKey('role')) {
              updateData['role'] = widget.userData['role'];
            }
            if (widget.userData.containsKey('ipAddress')) {
              updateData['ipAddress'] = widget.userData['ipAddress'];
            }
// -------------------------------------------

// Atualiza o saldo do utilizador, garantindo que o documento tem todos os campos base,
// caso seja recriado pelo SetOptions(merge: true).
            await userDocRef.set(
                updateData, // Agora contém saldo + campos base
                SetOptions(merge: true)
            );

            // NOVO: Verifica se o vencedor é o utilizador logado e aciona a verificação da animação
            if (aposta['user_nome'] == widget.userData['nome']) {
              _checkAndShowPendingWinAnimation();
            }
          }
        }
      }

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Boost marcada como '$result' e ${pendingBoostBetsSnap.size} apostas resolvidas.")),
        );
      }

      _fetchBoost();


    } catch (e) {
      debugPrint("Erro ao resolver boost: $e");
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Erro ao resolver boost: ${e.toString()}")),
        );
      }
    }
  }

  // ... (Outros métodos _resolveBoostDialog, createBoostBetDialog, _showBoostBetDialog permanecem inalterados)

  Future<void> _resolveBoostDialog(BuildContext context) async {
    if (boostData == null) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Nenhuma Boost ativa ou para resolver.")),
        );
      }
      return;
    }

    final isExpired = boostRemaining.inSeconds <= 0;

    if (boostData?['result'] != null) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Esta Boost já foi resolvida como ${boostData!['result']}")),
        );
      }
      return;
    }

    if (!isExpired) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("A Boost ainda está ativa. Espere que o tempo termine.")),
        );
      }
      return;
    }


    await showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('Resolver Boost Bet'),
          content: Text('Marcar a Boost "${boostData!['title']}" como:'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(ctx);
                _resolveBoostBet('perdida'); // Lost
              },
              child: const Text('🔴 Perdida', style: TextStyle(color: Colors.red)),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(ctx);
                _resolveBoostBet('ganha'); // Won
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
              child: const Text('🟢 Ganha'),
            ),
          ],
        );
      },
    );
  }


  Future<void> createBoostBetDialog(BuildContext context) async {
    final titleController = TextEditingController();
    final descController = TextEditingController();
    final oddController = TextEditingController(text: '2.00'); // Odd default

    await showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text(
            '⚡ Criar Boost Bet',
            style: TextStyle(color: _primaryTextColor, fontWeight: FontWeight.bold),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleController,
                  style: const TextStyle(color: _primaryTextColor),
                  decoration: const InputDecoration(
                    labelText: 'Título da Boost',
                    labelStyle: TextStyle(color: Colors.black54),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: descController,
                  style: const TextStyle(color: _primaryTextColor),
                  decoration: const InputDecoration(
                    labelText: 'Descrição',
                    labelStyle: TextStyle(color: Colors.black54),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: oddController,
                  keyboardType: TextInputType.number,
                  style: const TextStyle(color: _primaryTextColor),
                  decoration: const InputDecoration(
                    labelText: 'Odd da Boost (Ex: 2.00)',
                    labelStyle: TextStyle(color: Colors.black54),
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  "Limite de aposta: 10 tokens\nDuração: 30 minutos",
                  style: TextStyle(color: Colors.black54, fontSize: 12),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancelar', style: TextStyle(color: Colors.redAccent)),
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blueAccent,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              onPressed: () async {
                final now = DateTime.now();
                final endTime = now.add(const Duration(minutes: 30));
                final oddValue = double.tryParse(oddController.text) ?? 1.0;

                if (titleController.text.isEmpty || oddValue < 1.0) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Título e Odd são obrigatórios e Odd deve ser >= 1.0')),
                    );
                  }
                  return;
                }

                await FirebaseFirestore.instance.collection('boost_bet').add({
                  'title': titleController.text,
                  'description': descController.text,
                  'max_bet': 10,
                  'is_active': true,
                  'odds': oddValue,
                  'start_time': Timestamp.fromDate(now),
                  'end_time': Timestamp.fromDate(endTime),
                  'result': null,
                  'resolution_time': null,
                  'divisao': _selectedIndex + 1, // ✅ guarda a divisão correta
                });


                if (context.mounted) {
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Boost criada com sucesso ⚡')),
                  );
                }

                // Força o recarregamento do banner na HomeScreen
                _fetchBoost();
              },
              icon: const Icon(Icons.bolt, color: Colors.white),
              label: const Text('Ativar Boost'),
            ),
          ],
        );
      },
    );
  }


  Future<void> _showBoostBetDialog(BuildContext context) async {
    if (boostData == null || !mounted) return;

    final controller = TextEditingController();
    final boostMaxBet = (boostData!['max_bet'] as num).toDouble();
    final currentOdds = (boostData!['odds'] as num?)?.toDouble() ?? 1.0;
    final userDocRef = FirebaseFirestore.instance.collection('users').doc(widget.userData['id']);

    // Obter saldo atualizado em tempo real (boa prática)
    final userSnap = await userDocRef.get();

    // CORREÇÃO: Acede o saldo de forma segura, tratando null ou ausência
    final saldoAtual = (userSnap.data()?['saldo'] as num?)?.toDouble() ?? (widget.userData['saldo'] as num).toDouble();

    await showDialog(
      context: context,
      builder: (ctx) {
        // Estado local para recalcular retorno
        double valorAposta = 0.0;
        double potencialRetorno = 0.0;

        // Inicializa o valor da aposta se o usuário já tiver digitado algo antes
        if (controller.text.isNotEmpty) {
          valorAposta = double.tryParse(controller.text.trim()) ?? 0.0;
          potencialRetorno = valorAposta * currentOdds;
        }


        return StatefulBuilder(
          builder: (context, setStateLocal) {
            void updatePotencialRetorno(String text) {
              valorAposta = double.tryParse(text.trim()) ?? 0.0;
              potencialRetorno = valorAposta * currentOdds;
              setStateLocal(() {}); // Atualiza o widget
            }

            // Força a atualização do retorno potencial se houver valor inicial
            if (valorAposta == 0.0 && controller.text.isNotEmpty) {
              updatePotencialRetorno(controller.text);
            }


            return AlertDialog(
              backgroundColor: Colors.white,
              title: Text(
                "Apostar na ${boostData?['title'] ?? 'Boost'}",
                style: const TextStyle(color: _primaryTextColor, fontWeight: FontWeight.bold),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text("Odd: ${currentOdds.toStringAsFixed(2)}", style: const TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  TextField(
                    controller: controller,
                    onChanged: updatePotencialRetorno,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: "Quantidade de tokens (Max: ${boostMaxBet.toStringAsFixed(0)})",
                      labelStyle: const TextStyle(color: Colors.black54),
                      hintText: "Ex: 5",
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Retorno Potencial: €${potencialRetorno.toStringAsFixed(2)}',
                    style: const TextStyle(fontWeight: FontWeight.w500, color: Colors.green),
                  ),
                  const SizedBox(height: 5),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text("Cancelar", style: TextStyle(color: Colors.redAccent)),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.blueAccent, foregroundColor: Colors.white),
                  onPressed: () async {
                    final value = double.tryParse(controller.text.trim()) ?? 0.0;

                    if (value <= 0 || value > boostMaxBet) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text("Valor inválido ou excede o máximo de ${boostMaxBet.toStringAsFixed(0)} tokens")),
                        );
                      }
                      return;
                    }

                    if (value > saldoAtual) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text("Saldo insuficiente para esta aposta.")),
                        );
                      }
                      return;
                    }

                    try {
                      // 1. DESCONTO DE SALDO (USANDO SET/MERGE PARA EVITAR NOT_FOUND)
                      final novoSaldo = saldoAtual - value;

                      await userDocRef.set(
                          {'saldo': novoSaldo},
                          SetOptions(merge: true)
                      );

                      // 2. CRIA ENTRADA NA COLEÇÃO 'bets'
                      await FirebaseFirestore.instance.collection('bets').add({
                        'user_nome': widget.userData['nome'],
                        'valor': value,
                        'odd_total': currentOdds,
                        'potencial_retorno': potencialRetorno,
                        'data': Timestamp.now(),
                        'estado': 'pendente',
                        'tipo': 'boost_bet',
                        'boost_title': boostData?['title'],
                        'selecoes': [{
                          'jogo_id': 'BOOST_GLOBAL',
                          'equipa_escolhida': 'BOOST_APOSTA',
                          'odd': currentOdds,
                          'mercado': 'boost',
                          'resultado': 'pendente',
                        }],
                      });

                      // 3. SUCESSO
                      if (context.mounted) {
                        Navigator.pop(ctx);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text("Aposta na Boost realizada! O saldo foi descontado.")),
                        );
                      }

                    } catch (e) {
                      // 4. FALHA - MOSTRA ERRO
                      debugPrint("Erro ao processar aposta Boost: $e");
                      if (context.mounted) {
                        Navigator.pop(ctx);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text("Falha ao registrar aposta. Erro: ${e.toString()}"),
                            backgroundColor: Colors.red,
                          ),
                        );
                      }
                    }
                  },
                  child: const Text("Confirmar Aposta"),
                ),
              ],
            );
          },
        );
      },
    );
  }


  Widget _buildBoostBanner() {
    if (boostData == null) return const SizedBox.shrink();

    final currentOdds = (boostData?['odds'] as num?)?.toDouble() ?? 1.0;

    // Checa estado da Boost
    final isExpired = boostRemaining.inSeconds <= 0;
    final isResolved = boostData?['result'] != null;
    final isRunning = boostData?['is_active'] == true && !isResolved && !isExpired;
    final isAdmin = widget.userData['role'] == 'admin';
    final result = boostData?['result'] ?? '';


    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF00C6FF), Color(0xFF0072FF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.blueAccent.withOpacity(0.4),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Título com Ícone e Timer
          Row(
            children: [
              const Icon(Icons.bolt, color: Colors.yellow, size: 24),
              const SizedBox(width: 8),
              Text(
                "Boooooooooost ${isRunning ? '! (${_formatDuration(boostRemaining)})' : isResolved ? 'Resolvida' : 'Expirada'}",
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            boostData?['title'] ?? 'Boost Especial',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            boostData?['description'] ?? 'Aproveite a promoção limitada!',
            style: const TextStyle(color: Colors.white70),
          ),

          // --- DISPLAY DA ODD EM DESTAQUE ---
          if (isRunning || (isExpired && !isResolved)) ...[
            const SizedBox(height: 15),
            Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text.rich(
                  TextSpan(
                      text: 'ODD: ',
                      style: const TextStyle(
                          color: Color(0xFF0072FF),
                          fontWeight: FontWeight.bold,
                          fontSize: 16
                      ),
                      children: [
                        TextSpan(
                          text: currentOdds.toStringAsFixed(2),
                          style: const TextStyle(
                              color: Color(0xFF0072FF),
                              fontWeight: FontWeight.w900,
                              fontSize: 24
                          ),
                        ),
                      ]
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
          ],

          // Linha de Status (visível se isResolved, mas o banner some em _fetchBoost)
          if (isResolved)
            Center(
              child: Text(
                "✅ RESOLVIDA (${result.toUpperCase()})",
                style: TextStyle(
                  color: result == 'ganha' ? Colors.green.shade50 : Colors.red.shade50,
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                ),
              ),
            ),

          const SizedBox(height: 10),

          // Lógica do botão
          Center(
            child: isRunning
                ? SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: Colors.blueAccent,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: () => _showBoostBetDialog(context),
                icon: const Icon(Icons.flash_on),
                label: const Text("APOSTAR NA BOOST", style: TextStyle(fontSize: 16)),
              ),
            )
                : isExpired && !isResolved && isAdmin // Botão de RESOLVER (se expirada e admin)
                ? SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: () => _resolveBoostDialog(context),
                icon: const Icon(Icons.check_circle_outline),
                label: const Text("RESOLVER BOOST (Ganha/Perdida)", style: TextStyle(fontSize: 16)),
              ),
            )
                : const SizedBox.shrink(), // Não mostra nada se inativa/não admin/não expirada
          ),
        ],
      ),
    );
  }


  double get totalOdd {
    if (betSlip.isEmpty) return 0.0;
    return betSlip.fold(1.0, (previousValue, element) => previousValue * element.odd);
  }

  void toggleBetSelection(Map<String, dynamic> jogo, String tipoAposta, double odd) {
    // ✅ Aceita Timestamp (jogos normais) e DateTime (campeões)
    final DateTime dataJogo = jogo['data'] is Timestamp
        ? (jogo['data'] as Timestamp).toDate()
        : (jogo['data'] as DateTime);

    setState(() {
      // Procura se já há alguma aposta neste mesmo jogo
      final existingIndex = betSlip.indexWhere((s) => s.jogoId == jogo['id']);

      if (existingIndex != -1) {
        final existing = betSlip[existingIndex];

        // Se clicou na mesma opção, desmarca
        if (existing.equipaEscolhida == tipoAposta) {
          betSlip.removeAt(existingIndex);
          return;
        }

        // Se clicou noutra opção do mesmo jogo, substitui
        betSlip[existingIndex] = BetSelection(
          jogoId: jogo['id'],
          equipaCasa: jogo['equipa_casa'],
          equipaFora: jogo['equipa_fora'],
          equipaEscolhida: tipoAposta,
          odd: odd,
          dataJogo: dataJogo,
          mercado: _definirMercado(tipoAposta),
          divisao: jogo['divisao'],
        );
      } else {
        // Nenhuma aposta neste jogo ainda — adiciona nova
        betSlip.add(BetSelection(
          jogoId: jogo['id'],
          equipaCasa: jogo['equipa_casa'],
          equipaFora: jogo['equipa_fora'],
          equipaEscolhida: tipoAposta,
          odd: odd,
          dataJogo: dataJogo,
          mercado: _definirMercado(tipoAposta),
          divisao: jogo['divisao'],
        ));
      }
    });
  }

  /// Define o mercado com base no tipo de aposta
  String _definirMercado(String tipoAposta) {
    if (['casa', 'empate', 'fora'].contains(tipoAposta)) return 'resultado';
    if (['btts_sim', 'btts_nao'].contains(tipoAposta)) return 'btts';
    if (['over25', 'under25'].contains(tipoAposta)) return 'golos';
    if (['dupla_1x', 'dupla_x2', 'dupla_12'].contains(tipoAposta)) return 'dupla';
    if (tipoAposta == 'campeao') return 'campeao';
    return 'outro';
  }

  // =========================================================================
  // MÉTODO: FECHAR JOGO (ATUALIZADO PARA PERSISTÊNCIA DA ANIMAÇÃO)
  // =========================================================================
  Future<void> fecharJogo(String jogoId, {int? scoreCasa, int? scoreFora}) async {
    final jogoDocRef = FirebaseFirestore.instance.collection('jogos').doc(jogoId);

    if (scoreCasa == null || scoreFora == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Placar inválido. Informe ambos os resultados.')),
      );
      return;
    }

    // Define resultados automáticos
    String vencedor;
    if (scoreCasa > scoreFora) {
      vencedor = 'casa';
    } else if (scoreCasa < scoreFora) {
      vencedor = 'fora';
    } else {
      vencedor = 'empate';
    }

    final btts = (scoreCasa > 0 && scoreFora > 0) ? 'btts_sim' : 'btts_nao';
    final overUnder = (scoreCasa + scoreFora > 2) ? 'over25' : 'under25';
    final duplaVencedoras = (vencedor == 'casa')
        ? ['dupla_1x', 'dupla_12']
        : (vencedor == 'fora')
        ? ['dupla_x2', 'dupla_12']
        : ['dupla_1x', 'dupla_x2'];

    await jogoDocRef.update({
      'estado': 'fechado',
      'vencedor': vencedor,
      'score_casa': scoreCasa,
      'score_fora': scoreFora,
    });

    final apostasSnap = await FirebaseFirestore.instance
        .collection('bets')
        .where('estado', isEqualTo: 'pendente')
        .get();

    for (var apostaDoc in apostasSnap.docs) {
      final aposta = apostaDoc.data();
      final List<dynamic> selecoes = aposta['selecoes'] ?? [];

      // Ignora apostas Boost, pois são resolvidas separadamente
      if (aposta['tipo'] == 'boost_bet') continue;

      bool todosCalculados = true;
      bool ganhouTudo = true;

      for (var i = 0; i < selecoes.length; i++) {
        final sel = selecoes[i];
        if (sel['jogo_id'] != jogoId) continue;

        final tipo = sel['equipa_escolhida'] as String;
        String resultadoSelecao = 'pendente';

        if (tipo == vencedor) resultadoSelecao = 'ganha';
        else if (tipo == btts) resultadoSelecao = 'ganha';
        else if (tipo == overUnder) resultadoSelecao = 'ganha';
        else if (duplaVencedoras.contains(tipo)) resultadoSelecao = 'ganha';
        else resultadoSelecao = 'perdida';

        selecoes[i]['resultado'] = resultadoSelecao;
      }

      todosCalculados = selecoes.every((s) => s['resultado'] != null && s['resultado'] != 'pendente');
      ganhouTudo = selecoes.every((s) => s['resultado'] == 'ganha');

      await apostaDoc.reference.update({
        'selecoes': selecoes,
        if (todosCalculados) 'estado': ganhouTudo ? 'ganha' : 'perdida',
        // NOVO: Adiciona o campo de controlo da animação se ganhou
        if (todosCalculados && ganhouTudo) 'animacao_vista': false,
      });

      // Atualiza saldo se ganhou
      if (todosCalculados && ganhouTudo) {
        final userSnap = await FirebaseFirestore.instance
            .collection('users')
            .where('nome', isEqualTo: aposta['user_nome'])
            .limit(1)
            .get();

        if (userSnap.docs.isNotEmpty) {
          final userDoc = userSnap.docs.first;
          final userDataDoc = userDoc.data();

          // CORREÇÃO: Acede o saldo de forma segura, tratando null ou ausência como 0.0
          final saldoAtual = (userDataDoc['saldo'] as num?)?.toDouble() ?? 0.0;
          final novoSaldo = saldoAtual + (aposta['potencial_retorno'] as num).toDouble();

          await userDoc.reference.set(
              {'saldo': novoSaldo},
              SetOptions(merge: true)
          );

          // NOVO: Verifica se o vencedor é o utilizador logado e aciona a verificação da animação
          if (aposta['user_nome'] == widget.userData['nome']) {
            _checkAndShowPendingWinAnimation();
          }
        }
      }
    }

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Jogo fechado e apostas calculadas.')),
      );
    }
  }

  void criarNovoJogoDialog() {
    final casaController = TextEditingController();
    final foraController = TextEditingController();
    // Odds principais
    final oddCasaController = TextEditingController(text: '1.00');
    final oddEmpateController = TextEditingController(text: '1.00');
    final oddForaController = TextEditingController(text: '1.00');

    // Novos campos
    final oddBttsSimController = TextEditingController(text: '1.90');
    final oddBttsNaoController = TextEditingController(text: '1.90');
    final oddOver25Controller = TextEditingController(text: '1.90');
    final oddUnder25Controller = TextEditingController(text: '1.90');
    final oddDupla1XController = TextEditingController(text: '1.30');
    final oddDuplaX2Controller = TextEditingController(text: '1.30');
    final oddDupla12Controller = TextEditingController(text: '1.30');
    final oddsTextoController = TextEditingController();
    DateTime? dataSelecionada;

    if (!mounted) return;

    // Função interna para preencher odds padrão
    void _fillDefaultOdds() {
      oddBttsSimController.text = '1.90';
      oddBttsNaoController.text = '1.90';
      oddOver25Controller.text = '1.90';
      oddUnder25Controller.text = '1.90';
      oddDupla1XController.text = '1.30';
      oddDuplaX2Controller.text = '1.30';
      oddDupla12Controller.text = '1.30';
      oddCasaController.text = '1.00';
      oddEmpateController.text = '1.00';
      oddForaController.text = '1.00';
    }

    showDialog(
      context: context,
      builder: (context) {
        final equipasDivisao = equipasPorDivisao[_selectedIndex + 1] ?? [];

        return StatefulBuilder(
          builder: (context, setStateLocal) {
            return AlertDialog(
              title: const Text('Novo Jogo', style: TextStyle(fontWeight: FontWeight.bold)),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // EQUIPA DA CASA
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            value: casaController.text.isNotEmpty ? casaController.text : null,
                            decoration: const InputDecoration(labelText: 'Equipa da Casa'),
                            items: equipasDivisao.map((equipa) {
                              return DropdownMenuItem<String>(
                                value: equipa['nome'],
                                child: Row(
                                  children: [
                                    if (equipa['img']!.isNotEmpty)
                                      Image.asset(equipa['img']!, width: 24, height: 24),
                                    const SizedBox(width: 8),
                                    Text(equipa['nome']!),
                                  ],
                                ),
                              );
                            }).toList(),
                            onChanged: (value) {
                              casaController.text = value ?? '';
                            },
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.edit),
                          tooltip: 'Editar nome manualmente',
                          onPressed: () {
                            final tempController = TextEditingController(text: casaController.text);
                            showDialog(
                              context: context,
                              builder: (_) => AlertDialog(
                                title: const Text('Editar nome da equipa'),
                                content: TextField(controller: tempController),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(context),
                                    child: const Text('Cancelar'),
                                  ),
                                  ElevatedButton(
                                    onPressed: () {
                                      casaController.text = tempController.text;
                                      Navigator.pop(context);
                                    },
                                    child: const Text('OK'),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ],
                    ),

                    const SizedBox(height: 10),

                    // EQUIPA DE FORA
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            value: foraController.text.isNotEmpty ? foraController.text : null,
                            decoration: const InputDecoration(labelText: 'Equipa de Fora'),
                            items: equipasDivisao.map((equipa) {
                              return DropdownMenuItem<String>(
                                value: equipa['nome'],
                                child: Row(
                                  children: [
                                    if (equipa['img']!.isNotEmpty)
                                      Image.asset(equipa['img']!, width: 24, height: 24),
                                    const SizedBox(width: 8),
                                    Text(equipa['nome']!),
                                  ],
                                ),
                              );
                            }).toList(),
                            onChanged: (value) {
                              foraController.text = value ?? '';
                            },
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.edit),
                          tooltip: 'Editar nome manualmente',
                          onPressed: () {
                            final tempController = TextEditingController(text: foraController.text);
                            showDialog(
                              context: context,
                              builder: (_) => AlertDialog(
                                title: const Text('Editar nome da equipa'),
                                content: TextField(controller: tempController),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(context),
                                    child: const Text('Cancelar'),
                                  ),
                                  ElevatedButton(
                                    onPressed: () {
                                      foraController.text = tempController.text;
                                      Navigator.pop(context);
                                    },
                                    child: const Text('OK'),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ],
                    ),

                    const SizedBox(height: 15),

                    // COLAR ODDS
                    const Text('Colar Odds em Texto', style: TextStyle(fontWeight: FontWeight.bold)),
                    TextField(
                      controller: oddsTextoController,
                      decoration: const InputDecoration(
                        hintText: 'Ex: Casa 1.85, Empate 3.40, Fora 4.20, BTTS Sim 1.95...',
                      ),
                      maxLines: 3,
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.paste),
                        label: const Text('Importar Odds'),
                        onPressed: () {
                          final text = oddsTextoController.text.toLowerCase();

                          double? extract(String label) {
                            final regex = RegExp('$label\\s*[:=]?\\s*(\\d+(?:[.,]\\d+)?)');
                            final match = regex.firstMatch(text);
                            if (match != null) {
                              return double.tryParse(match.group(1)!.replaceAll(',', '.'));
                            }
                            return null;
                          }

                          setStateLocal(() {
                            oddCasaController.text = extract('casa')?.toString() ?? '';
                            oddEmpateController.text = extract('empate')?.toString() ?? '';
                            oddForaController.text = extract('fora')?.toString() ?? '';
                            oddBttsSimController.text = extract('btts sim')?.toString() ?? extract('sim')?.toString() ?? '';
                            oddBttsNaoController.text = extract('btts não')?.toString() ?? extract('nao')?.toString() ?? '';
                            oddOver25Controller.text = extract('over 2.5')?.toString() ?? '';
                            oddUnder25Controller.text = extract('under 2.5')?.toString() ?? '';
                            oddDupla1XController.text = extract('1x')?.toString() ?? '';
                            oddDuplaX2Controller.text = extract('x2')?.toString() ?? '';
                            oddDupla12Controller.text = extract('12')?.toString() ?? '';
                          });
                        },
                      ),
                    ),

                    const Divider(height: 30),
                    const Text('Odds Vencedor', style: TextStyle(fontWeight: FontWeight.bold)),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: oddCasaController,
                            decoration: const InputDecoration(labelText: 'Casa (1)'),
                            keyboardType: TextInputType.number,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: oddEmpateController,
                            decoration: const InputDecoration(labelText: 'Empate (X)'),
                            keyboardType: TextInputType.number,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: oddForaController,
                            decoration: const InputDecoration(labelText: 'Fora (2)'),
                            keyboardType: TextInputType.number,
                          ),
                        ),
                      ],
                    ),

                    const Divider(height: 30),
                    const Text('Mercados Secundários', style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 10),

                    ElevatedButton.icon(
                      onPressed: () {
                        setStateLocal(() => _fillDefaultOdds());
                      },
                      icon: const Icon(Icons.flash_on),
                      label: const Text('Preencher Odds Padrão'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.amber,
                        foregroundColor: Colors.black,
                      ),
                    ),

                    const SizedBox(height: 10),
                    const Text('Ambas Marcam', style: TextStyle(fontWeight: FontWeight.w600)),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: oddBttsSimController,
                            decoration: const InputDecoration(labelText: 'Sim'),
                            keyboardType: TextInputType.number,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: oddBttsNaoController,
                            decoration: const InputDecoration(labelText: 'Não'),
                            keyboardType: TextInputType.number,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 10),
                    const Text('Golos (Total)', style: TextStyle(fontWeight: FontWeight.w600)),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: oddOver25Controller,
                            decoration: const InputDecoration(labelText: 'Over 2.5'),
                            keyboardType: TextInputType.number,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: oddUnder25Controller,
                            decoration: const InputDecoration(labelText: 'Under 2.5'),
                            keyboardType: TextInputType.number,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 10),
                    const Text('Dupla Chance', style: TextStyle(fontWeight: FontWeight.w600)),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: oddDupla1XController,
                            decoration: const InputDecoration(labelText: '1X'),
                            keyboardType: TextInputType.number,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: oddDuplaX2Controller,
                            decoration: const InputDecoration(labelText: 'X2'),
                            keyboardType: TextInputType.number,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: oddDupla12Controller,
                            decoration: const InputDecoration(labelText: '12'),
                            keyboardType: TextInputType.number,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),
                    ElevatedButton.icon(
                      onPressed: () async {
                        final data = await showDatePicker(
                          context: context,
                          initialDate: DateTime.now(),
                          firstDate: DateTime(2020),
                          lastDate: DateTime(2100),
                        );
                        if (data == null) return;

                        final hora = await showTimePicker(
                          context: context,
                          initialTime: TimeOfDay.now(),
                        );
                        if (hora == null) return;

                        dataSelecionada = DateTime(
                          data.year,
                          data.month,
                          data.day,
                          hora.hour,
                          hora.minute,
                        );

                        setStateLocal(() {});
                      },
                      icon: const Icon(Icons.calendar_today),
                      label: const Text('Selecionar Data e Hora'),
                    ),
                    const SizedBox(height: 8),
                    if (dataSelecionada != null)
                      Text(
                        'Data selecionada: ${DateFormat('dd/MM/yyyy HH:mm').format(dataSelecionada!)}',
                        style: const TextStyle(fontWeight: FontWeight.w500),
                      ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancelar', style: TextStyle(color: Colors.redAccent)),
                ),
                ElevatedButton(
                  onPressed: () async {
                    if (casaController.text.isEmpty ||
                        foraController.text.isEmpty ||
                        dataSelecionada == null) return;

                    final equipaCasa = equipasDivisao.firstWhere(
                          (e) => e['nome'] == casaController.text,
                      orElse: () => {'img': ''},
                    );
                    final equipaFora = equipasDivisao.firstWhere(
                          (e) => e['nome'] == foraController.text,
                      orElse: () => {'img': ''},
                    );

                    await FirebaseFirestore.instance.collection('jogos').add({
                      'equipa_casa': casaController.text,
                      'equipa_fora': foraController.text,
                      'odd_casa': double.tryParse(oddCasaController.text) ?? 1.0,
                      'odd_empate': double.tryParse(oddEmpateController.text) ?? 1.0,
                      'odd_fora': double.tryParse(oddForaController.text) ?? 1.0,
                      'btts_sim': double.tryParse(oddBttsSimController.text) ?? 1.0,
                      'btts_nao': double.tryParse(oddBttsNaoController.text) ?? 1.0,
                      'over25': double.tryParse(oddOver25Controller.text) ?? 1.0,
                      'under25': double.tryParse(oddUnder25Controller.text) ?? 1.0,
                      'dupla_1x': double.tryParse(oddDupla1XController.text) ?? 1.0,
                      'dupla_x2': double.tryParse(oddDuplaX2Controller.text) ?? 1.0,
                      'dupla_12': double.tryParse(oddDupla12Controller.text) ?? 1.0,
                      'data': Timestamp.fromDate(dataSelecionada!),
                      'estado': 'aberto',
                      'img_casa': equipaCasa['img'],
                      'img_fora': equipaFora['img'],
                      'divisao': _selectedIndex + 1,
                    });

                    if (context.mounted) Navigator.pop(context);
                  },
                  child: const Text('Salvar'),
                ),
              ],
            );
          },
        );
      },
    );
  }



  @override
  Widget build(BuildContext context) {
    final userData = widget.userData;
    final isAdmin = userData['role'] == 'admin';
    bool _isProcessingReward = false;
    bool _rewardGiven = false;


    return GradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: _gradientStart,
          foregroundColor: Colors.white,
          leading: IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _logout,
            tooltip: 'Terminar Sessão',
          ),
          title: Text('Bem vindo ${userData['nome']}'),
          actions: [
            IconButton(
              icon: const Icon(Icons.leaderboard),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => RankingScreen(currentUserName: userData['nome']),
                  ),
                );
              },
              tooltip: 'Ranking de Apostadores',
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              margin: const EdgeInsets.only(right: 8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  const Icon(Icons.monetization_on, color: Colors.white, size: 20),
                  const SizedBox(width: 4),
                  StreamBuilder<DocumentSnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection('users')
                        .doc(widget.userData['id'])
                        .snapshots(),
                    builder: (context, snapshot) {
                      if (snapshot.hasData && snapshot.data!.exists) {
                        final dataMap = snapshot.data!.data() as Map<String, dynamic>?;
                        final newBalance = (dataMap?['saldo'] as num?) ?? widget.userData['saldo'];
                        return Text(
                          '€${(newBalance as num).toStringAsFixed(2)}',
                          style: const TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                        );
                      }
                      return Text(
                        '€${(userData['saldo'] as num).toStringAsFixed(2)}',
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                      );
                    },
                  ),
                ],
              ),
            ),
            StreamBuilder<QuerySnapshot>(
              stream: betsRef
                  .where('user_nome', isEqualTo: userData['nome'])
                  .where('estado', isEqualTo: 'pendente')
                  .snapshots(),
              builder: (context, snapshot) {
                final count = snapshot.data?.docs.length ?? 0;
                return Stack(
                  alignment: Alignment.center,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.history),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => MinhasApostasScreen(userNome: userData['nome']),
                          ),
                        );
                      },
                    ),
                    if (count > 0)
                      Positioned(
                        right: 4,
                        top: 4,
                        child: Container(
                          padding: const EdgeInsets.all(2),
                          decoration: BoxDecoration(
                            color: Colors.red,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          constraints: const BoxConstraints(
                            minWidth: 16,
                            minHeight: 16,
                          ),
                          child: Text(
                            '$count',
                            style: const TextStyle(color: Colors.white, fontSize: 10),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
            if (isAdmin)
              IconButton(
                icon: const Icon(Icons.bolt, color: Colors.yellow),
                onPressed: () => createBoostBetDialog(context),
                tooltip: 'Criar Boost Bet',
              ),
            if (isAdmin)
              IconButton(
                icon: const Icon(Icons.add_circle_outline),
                onPressed: criarNovoJogoDialog,
                tooltip: 'Criar Novo Jogo',
              ),
            IconButton(
              icon: const Icon(Icons.play_circle_fill, color: Colors.amber),
              tooltip: 'Ver anúncio e ganhar tokens',
              onPressed: () async {
                final saldo = (userData['saldo'] as num).toDouble();

                // 🔹 1️⃣ Bloqueia se tiver saldo igual ou superior a 10
                if (saldo >= 10) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        "❌ Não podes ver anúncios com 10 ou mais tokens.",
                        style: TextStyle(color: Colors.white),
                      ),
                      backgroundColor: Colors.redAccent,
                    ),
                  );
                  return;
                }

                // 🔹 2️⃣ Buscar apostas pendentes do utilizador
                final snapshot = await FirebaseFirestore.instance
                    .collection('bets')
                    .where('user_nome', isEqualTo: userData['nome'].toString().trim())
                    .where('estado', isEqualTo: 'pendente')
                    .get();

                // 🔹 3️⃣ Se não tem apostas pendentes, pode ver anúncio
                if (snapshot.docs.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        "🎥 Podes ver o anúncio agora!",
                        style: TextStyle(color: Colors.white),
                      ),
                      backgroundColor: Colors.green,
                    ),
                  );
                  setState(() {
                    showingAd = true;
                    _rewardGiven = false;
                  });
                  return;
                }

                // 🔹 4️⃣ Se tem apostas pendentes, verifica se todas são do tipo "campeao"
                bool temApostaNaoCampeao = false;

                for (var doc in snapshot.docs) {
                  final aposta = doc.data() as Map<String, dynamic>;

                  final tipo = aposta['tipo'];
                  final selecoes = (aposta['selecoes'] as List<dynamic>? ?? []);

                  // É campeao se tipo == 'campeao' ou se alguma seleção for mercado 'campeao'
                  final ehCampeao = tipo == 'campeao' ||
                      selecoes.any((s) =>
                      s['mercado'] == 'campeao' || s['equipa_escolhida'] == 'campeao');

                  if (!ehCampeao) {
                    temApostaNaoCampeao = true;
                    break;
                  }
                }

                // 🔹 5️⃣ Se existir alguma aposta pendente não-campeao → bloquear
                if (temApostaNaoCampeao) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        "❌ Tens apostas pendentes sem ser de campeão, espere que sejam resolvidas para ver o anúncio",
                        style: TextStyle(color: Colors.white),
                      ),
                      backgroundColor: Colors.redAccent,
                    ),
                  );
                  return;
                }

                // 🔹 6️⃣ Caso todas as pendentes sejam de campeao → permitir anúncio


                setState(() {
                  showingAd = true;
                  _rewardGiven = false;
                });
              },
            ),
          ],
        ),

        // ===========================================================
        // CORPO COM AS QUATRO DIVISÕES
        // ===========================================================
        body: showingAd
            ? RewardedAdWidget(
          userId: widget.userData['id'],
          onAdFinished: (bool rewarded) {
            setState(() {
              showingAd = false;
            });
          },
        )
            : _selectedIndex == 4
            ? CampeoesScreen(
          boletimAtual: betSlip
              .map((s) => {
            'divisao': s.divisao,
            'equipa_casa': s.equipaCasa, // garante que o nome da equipa vem aqui
            'tipo': 'campeao',
          })
              .toList(),
          onOpenModal: (jogo) {
            setState(() {
              // Verifica se já existe uma aposta igual no boletim
              final existe = betSlip.any((s) =>
              s.divisao == jogo['divisao'] &&
                  s.equipaCasa == jogo['equipa_casa']);

              if (existe) {
                // 👉 Se já existe, remove (clicou segunda vez)
                betSlip.removeWhere((s) =>
                s.divisao == jogo['divisao'] &&
                    s.equipaCasa == jogo['equipa_casa']);
              } else {
                // 👉 Caso contrário, adiciona nova aposta
                toggleBetSelection(jogo, 'campeao', jogo['odd']);
              }
            });
          },
          isAdmin: isAdmin,
        )
            : Stack(
          children: [
            Column(
              children: [
                _buildBoostBanner(),
                Expanded(
                  child: StreamBuilder<QuerySnapshot>(
                    stream: _getGamesStream(),
                    builder: (context, snapshot) {
                      if (!snapshot.hasData) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      final docs = snapshot.data!.docs;
                      if (docs.isEmpty) {
                        return const Center(
                          child: Text(
                            'Nenhum jogo disponível nesta divisão',
                            style: TextStyle(color: Colors.white),
                          ),
                        );
                      }

                      return ListView.builder(
                        itemCount: docs.length,
                        itemBuilder: (context, i) {
                          final jogo = docs[i].data() as Map<String, dynamic>;
                          jogo['id'] = docs[i].id;
                          final data = (jogo['data'] as Timestamp).toDate();
                          final dataFormatada =
                          DateFormat('dd/MM/yyyy HH:mm').format(data);
                          return _buildGameCard(jogo, dataFormatada, isAdmin);
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
            if (_showWinAnimation && _pendingWinBets != null)
              WinDetailsOverlay(
                winBets: _pendingWinBets!,
                totalWinAmount: _totalWinAmount,
                onDismiss: () {
                  setState(() {
                    _showWinAnimation = false;
                    _pendingWinBets = null;
                    _totalWinAmount = 0.0;
                  });
                },
              ),
          ],
        ),


        // ===========================================================
        // BOTTOM NAVIGATION BAR DAS DIVISÕES
        // ===========================================================
        bottomNavigationBar: BottomNavigationBar(
          type: BottomNavigationBarType.fixed,
          currentIndex: _selectedIndex,
          selectedItemColor: Colors.amber,
          unselectedItemColor: Colors.white,
          backgroundColor: Colors.black,
          onTap: (index) {
            setState(() {
              _selectedIndex = index;
            });
            _fetchBoost(); // 🔥 Atualiza a boost visível conforme a divisão atual
          },

          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.sports_soccer),
              label: '1ª Divisão',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.sports),
              label: '2ª Divisão -Série A',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.flag),
              label: '2ª Divisão -Série B',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.emoji_events),
              label: 'Taça Barcelos',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.star),
              label: 'Campeões',
            ),
          ],
        ),

        // ===========================================================
        // BOTÃO DO BOLETIM DE APOSTAS
        // ===========================================================
        floatingActionButton: betSlip.isNotEmpty
            ? FloatingActionButton.extended(
          onPressed: () async {
            final result = await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => BetSlipScreen(
                  selections: betSlip,
                  userData: widget.userData,
                ),
              ),
            );
            if (result is List<BetSelection>) {
              setState(() {
                betSlip = result;
              });
            } else if (result == true) {
              setState(() {
                betSlip.clear();
              });
            }
          },
          icon: const Icon(Icons.shopping_cart, color: Colors.black),
          label: Text(
            '${betSlip.length} Jogos | ${totalOdd.toStringAsFixed(2)}',
            style: const TextStyle(color: Colors.black),
          ),
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
        )
            : null,
        floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      ),
    );
  }

  Widget _buildOddButton(
      String tipoAposta,
      double? odd,
      String label,
      Map<String, dynamic> jogo, [
        void Function(void Function())? setModalState,
      ]) {
    final selected = betSlip.any((s) => s.jogoId == jogo['id'] && s.equipaEscolhida == tipoAposta);
    final displayOdd = odd == null ? '-' : odd.toString();

    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: ElevatedButton(
          onPressed: odd == null
              ? null
              : () {
            toggleBetSelection(jogo, tipoAposta, odd);
            // força rebuild do modal, se existir
            setModalState?.call(() {});
            // força rebuild do widget principal
            setState(() {});
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: selected ? _selectedOddColor : Colors.white,
            foregroundColor: selected ? Colors.white : _primaryTextColor,
            elevation: selected ? 4 : 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
              side: BorderSide(color: selected ? _selectedOddColor : Colors.grey.shade300),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            minimumSize: const Size(0, 50),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                label,
                style: TextStyle(fontSize: 12, color: selected ? Colors.white : Colors.black54),
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                displayOdd,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: selected ? Colors.white : _primaryTextColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }


  /// ============================================================
  ///  CARD DE JOGO
  /// ============================================================
  Widget _buildGameCard(Map<String, dynamic> jogo, String dataFormatada, bool isAdmin) {
    return Card(
      margin: const EdgeInsets.all(10),
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Linha com imagens e nomes das equipas
          Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (jogo['img_casa'] != null)
              Image.asset(
                jogo['img_casa'],
                width: 40,
                height: 40,
              ),
            const SizedBox(width: 8),
            Flexible(
              child: AutoSizeText(
                jogo['equipa_casa'] ?? '',
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                maxLines: 1,
                minFontSize: 10,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.end,
              ),
            ),
            const SizedBox(width: 10),
            const Text(
              'vs',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(width: 10),
            Flexible(
              child: AutoSizeText(
                jogo['equipa_fora'] ?? '',
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                maxLines: 1,
                minFontSize: 10,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.start,
              ),
            ),
            const SizedBox(width: 8),
            if (jogo['img_fora'] != null)
              Image.asset(
                jogo['img_fora'],
                width: 40,
                height: 40,
              ),
          ],
        ),

            const SizedBox(height: 8),
            Center(
              child: Text(
                dataFormatada,
                style: const TextStyle(fontSize: 14, color: Colors.black54),
              ),
            ),
            const Divider(height: 20),

            // Odds principais
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildOddButton('casa', (jogo['odd_casa'] as num?)?.toDouble(), jogo['equipa_casa'], jogo),
                _buildOddButton('empate', (jogo['odd_empate'] as num?)?.toDouble(), 'Empate', jogo),
                _buildOddButton('fora', (jogo['odd_fora'] as num?)?.toDouble(), jogo['equipa_fora'], jogo),
              ],
            ),

            TextButton(
              onPressed: () => _abrirDetalhesMercados(jogo),
              child: const Text('Ver mais Odds', style: TextStyle(color: Colors.blueAccent)),
            ),

            if (isAdmin) ...[
              const Divider(height: 20),
              const Text(
                'Fechar Jogo',
                style: TextStyle(fontWeight: FontWeight.bold, color: Colors.red),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Center(
                child: ElevatedButton(
                  onPressed: () async {
                    final scores = await _askForScoreDialog(
                      jogo['equipa_casa'],
                      jogo['equipa_fora'],
                    );
                    if (scores != null) {
                      await fecharJogo(
                        jogo['id'],
                        scoreCasa: scores['casa'],
                        scoreFora: scores['fora'],
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black12,
                    foregroundColor: Colors.black,
                  ),
                  child: const Text('Inserir Resultado Final'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }


  /// ============================================================
  ///  DETALHES DE MERCADOS (BOTTOM SHEET)
  /// ============================================================
  void _abrirDetalhesMercados(Map<String, dynamic> jogo) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    '${jogo['equipa_casa']} vs ${jogo['equipa_fora']}',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const Divider(),

                  // Ambas Marcam
                  Row(
                    children: [
                      _buildOddButton('btts_sim', (jogo['btts_sim'] as num?)?.toDouble(), 'Ambas Marcam: Sim', jogo, setModalState),
                      _buildOddButton('btts_nao', (jogo['btts_nao'] as num?)?.toDouble(), 'Ambas Marcam: Não', jogo, setModalState),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // Over / Under
                  Row(
                    children: [
                      _buildOddButton('over25', (jogo['over25'] as num?)?.toDouble(), 'Mais de 2.5', jogo, setModalState),
                      _buildOddButton('under25', (jogo['under25'] as num?)?.toDouble(), 'Menos de 2.5', jogo, setModalState),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // Dupla Chance
                  Row(
                    children: [
                      _buildOddButton('dupla_1x', (jogo['dupla_1x'] as num?)?.toDouble(), 'Dupla 1X', jogo, setModalState),
                      _buildOddButton('dupla_x2', (jogo['dupla_x2'] as num?)?.toDouble(), 'Dupla X2', jogo, setModalState),
                      _buildOddButton('dupla_12', (jogo['dupla_12'] as num?)?.toDouble(), 'Dupla 12', jogo, setModalState),
                    ],
                  ),

                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.redAccent,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Fechar'),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }



  // dialog helper para pedir scores ao admin
  Future<Map<String, int>?> _askForScoreDialog(String casa, String fora) async {
    final casaCtrl = TextEditingController();
    final foraCtrl = TextEditingController();

    final result = await showDialog<Map<String, int>?>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('Inserir Placar Final'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('$casa vs $fora'),
              TextField(controller: casaCtrl, decoration: const InputDecoration(labelText: 'Golos Casa'), keyboardType: TextInputType.number),
              TextField(controller: foraCtrl, decoration: const InputDecoration(labelText: 'Golos Fora'), keyboardType: TextInputType.number),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, null), child: const Text('Cancelar')),
            ElevatedButton(
              onPressed: () {
                final sCasa = int.tryParse(casaCtrl.text);
                final sFora = int.tryParse(foraCtrl.text);
                if (sCasa == null || sFora == null) return;
                Navigator.pop(ctx, {'casa': sCasa, 'fora': sFora});
              },
              child: const Text('Fechar Jogo'),
            ),
          ],
        );
      },
    );

    return result;
  }
}

class BetSlipScreen extends StatefulWidget {
  final List<BetSelection> selections;
  final Map<String, dynamic> userData;

  const BetSlipScreen({
    super.key,
    required this.selections,
    required this.userData,
  });

  @override
  State<BetSlipScreen> createState() => _BetSlipScreenState();
}

class _BetSlipScreenState extends State<BetSlipScreen> {
  final valorController = TextEditingController();
  double potencialRetorno = 0.0;

  late List<BetSelection> currentSelections;
  double totalOdd = 0.0;
  late double saldoAtual;
  late String userNome;

  InterstitialAd? _interstitialAd;

  // ✅ CARREGAR O INTERSTITIAL DO ADMOB
  void _loadInterstitialAd() {
    InterstitialAd.load(
      adUnitId: 'ca-app-pub-6834682978687629/2411289962', // <-- o teu ID oficial
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (InterstitialAd ad) {
          _interstitialAd = ad;
          debugPrint('✅ Interstitial carregado com sucesso.');
        },
        onAdFailedToLoad: (LoadAdError error) {
          debugPrint('❌ Erro ao carregar Interstitial: $error');
          _interstitialAd = null;
        },
      ),
    );
  }

  @override
  void initState() {
    super.initState();

    currentSelections = List.from(widget.selections);
    _recalculateOdd();

    saldoAtual = (widget.userData['saldo'] as num).toDouble();
    userNome = widget.userData['nome'];

    valorController.addListener(_calculatePotencialRetorno);

    _loadInterstitialAd(); // ✅ IMPORTANTE: carrega o anúncio ao iniciar a tela
  }

  @override
  void dispose() {
    valorController.dispose();
    _interstitialAd?.dispose(); // ✅ libera memória
    super.dispose();
  }

  void _recalculateOdd() {
    setState(() {
      if (currentSelections.isEmpty) {
        totalOdd = 0.0;
      } else {
        totalOdd = currentSelections.fold(1.0, (prev, e) => prev * e.odd);
      }
      _calculatePotencialRetorno();
    });
  }

  void _removeSelection(BetSelection selection) {
    setState(() {
      currentSelections.remove(selection);
      _recalculateOdd();
    });

    if (currentSelections.isEmpty && context.mounted) {
      Navigator.pop(context, currentSelections);
    }
  }

  void _calculatePotencialRetorno() {
    final valor = double.tryParse(valorController.text) ?? 0.0;
    setState(() {
      potencialRetorno = valor * totalOdd;
    });
  }

  String _formatarTipoAposta(BetSelection s) {
    switch (s.equipaEscolhida) {
      case 'casa':
        return '${s.equipaCasa} vence';
      case 'fora':
        return '${s.equipaFora} vence';
      case 'empate':
        return 'Empate';
      case 'btts_sim':
        return 'Ambas marcam: Sim';
      case 'btts_nao':
        return 'Ambas marcam: Não';
      case 'over25':
        return 'Mais de 2.5 Golos';
      case 'under25':
        return 'Menos de 2.5 Golos';
      case 'dupla_1x':
        return '${s.equipaCasa} ou Empate';
      case 'dupla_x2':
        return 'Empate ou ${s.equipaFora}';
      case 'dupla_12':
        return '${s.equipaCasa} ou ${s.equipaFora}';
      default:
        return s.equipaEscolhida;
    }
  }

  Future<void> _placeBet() async {
    final valor = double.tryParse(valorController.text);
    if (valor == null || valor <= 0 || valor > saldoAtual) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(valor == null || valor <= 0
                ? 'Insira um valor válido.'
                : 'Saldo insuficiente!'),
          ),
        );
      }
      return;
    }

    if (currentSelections.isEmpty) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('O boletim está vazio!')));
      }
      return;
    }

    final now = DateTime.now();
    final hasExpiredGame = currentSelections.any((s) {
      try {
        if (s.dataJogo == null) return false;
        if (s.dataJogo is! DateTime) return false;
        return (s.dataJogo as DateTime).isBefore(now);
      } catch (_) {
        return false;
      }
    });

    if (hasExpiredGame) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Não é possível confirmar. Um jogo já começou!')),
        );
      }
      return;
    }

    try {
      final firestoreSelections = currentSelections
          .map((s) => {
        'jogo_id': s.jogoId,
        'equipa_casa': s.equipaCasa,
        'equipa_fora': s.equipaFora,
        'equipa_escolhida': s.equipaEscolhida,
        'odd': s.odd,
        'mercado': s.mercado,
        'resultado': 'pendente',
      })
          .toList();

      final userDocRef =
      FirebaseFirestore.instance.collection('users').doc(widget.userData['id']);
      final novoSaldo = saldoAtual - valor;

      await userDocRef.set({'saldo': novoSaldo}, SetOptions(merge: true));

      await FirebaseFirestore.instance.collection('bets').add({
        'user_nome': userNome,
        'tipo': currentSelections.every((s) => s.mercado == 'campeao')
            ? 'campeao'
            : 'normal',
        'odd_total': totalOdd,
        'valor': valor,
        'potencial_retorno': potencialRetorno,
        'estado': 'pendente',
        'data': FieldValue.serverTimestamp(),
        'selecoes': firestoreSelections,
      });

      widget.userData['saldo'] = novoSaldo;

      // ✅ MOSTRAR INTERSTITIAL APÓS CONFIRMAR APOSTA
      if (_interstitialAd != null) {
        _interstitialAd!.fullScreenContentCallback = FullScreenContentCallback(
          onAdDismissedFullScreenContent: (ad) {
            ad.dispose();
            _loadInterstitialAd(); // ✅ recarrega o próximo anúncio
          },
          onAdFailedToShowFullScreenContent: (ad, error) {
            ad.dispose();
            _loadInterstitialAd();
          },
        );

        _interstitialAd!.show();
        _interstitialAd = null;
      } else {
        debugPrint('⚠️ Interstitial não carregado — carregando novamente.');
        _loadInterstitialAd();
      }

      if (context.mounted) Navigator.pop(context, true);
    } catch (e) {
      debugPrint("Erro ao registrar aposta: $e");
      if (context.mounted) Navigator.pop(context, currentSelections);
    }
  }


  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        // 🔁 Ao sair (botão back físico ou de AppBar), devolve sempre as seleções atualizadas
        Navigator.pop(context, currentSelections);
        return false; // impede o pop automático — já o fizemos acima
      },
      child: GradientBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            backgroundColor: _gradientStart,
            foregroundColor: Colors.white,
            title: const Text('Boletim de Apostas'),
          ),
          body: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Card de Resumo
                  Card(
                    elevation: 4,
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Número de Jogos: ${currentSelections.length}',
                            style: const TextStyle(
                                fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('Odd Total:',
                                  style: TextStyle(fontSize: 20)),
                              Text(
                                totalOdd.toStringAsFixed(2),
                                style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: _selectedOddColor,
                                ),
                              ),
                            ],
                          ),
                          const Divider(height: 20),
                          Text(
                            'Banca : ${saldoAtual.toStringAsFixed(2)}€',
                            style: const TextStyle(fontSize: 16),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),
                  const Text(
                    'Valor da Aposta:',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Campo de Input com Retorno Potencial no Suffix
                  TextField(
                    controller: valorController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      hintText: 'Valor da Aposta (€)', // 👈 muda labelText para hintText
                      filled: true,
                      fillColor: Colors.white,
                      border: const OutlineInputBorder(),
                      suffixIcon: potencialRetorno > 0.0
                          ? Padding(
                        padding: const EdgeInsets.only(right: 12.0, top: 15),
                        child: Text(
                          '€${potencialRetorno.toStringAsFixed(2)}',
                          style: const TextStyle(
                            color: _selectedOddColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      )
                          : null,
                    ),
                  ),

                  const SizedBox(height: 30),

                  // Botão de Confirmação
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _placeBet,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        backgroundColor: Colors.white,
                        foregroundColor: Colors.black,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text(
                        'Confirmar Aposta',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),
                  const Divider(color: Colors.white54),
                  const Text(
                    'Detalhes da Aposta:',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),

                  // Lista de Seleções Detalhada com botão de exclusão
                  ...currentSelections.map(
                        (s) => Card(
                      color: Colors.white.withOpacity(0.95),
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      child: ListTile(
                        title: Text(
                          s.equipaEscolhida == 'campeao'
                              ? '${s.equipaCasa} Campeão'
                              : '${s.equipaCasa} vs ${s.equipaFora}',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          _formatarTipoAposta(s),
                          style: const TextStyle(color: Colors.black87),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Odd: ${s.odd.toStringAsFixed(2)}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: _primaryTextColor,
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () => _removeSelection(s),
                              tooltip: 'Remover esta seleção',
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

}
