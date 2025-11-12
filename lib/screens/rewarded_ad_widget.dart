import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:url_launcher/url_launcher.dart'; // 👈 para abrir link da loja

class RewardedAdWidget extends StatefulWidget {
  final String userId;
  final void Function(bool rewarded) onAdFinished;

  const RewardedAdWidget({
    super.key,
    required this.userId,
    required this.onAdFinished,
  });

  @override
  State<RewardedAdWidget> createState() => _RewardedAdWidgetState();
}

class _RewardedAdWidgetState extends State<RewardedAdWidget> {
  RewardedAd? _rewardedAd;
  bool _isAdLoaded = false;
  bool _rewardGiven = false;

  final String adUnitId = 'ca-app-pub-3940256099942544/5224354917'; // ID de teste

  @override
  void initState() {
    super.initState();
    if (!kIsWeb) {
      _loadRewardedAd();
    } else {
      debugPrint("🖥️ Flutter Web — anúncios desativados");
    }
  }

  void _loadRewardedAd() {
    RewardedAd.load(
      adUnitId: adUnitId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (RewardedAd ad) {
          debugPrint("✅ Anúncio carregado com sucesso");
          setState(() {
            _rewardedAd = ad;
            _isAdLoaded = true;
            _rewardGiven = false;
          });
        },
        onAdFailedToLoad: (LoadAdError error) {
          debugPrint("❌ Falha ao carregar anúncio: $error");
          setState(() {
            _isAdLoaded = false;
          });
        },
      ),
    );
  }

  Future<void> _openStoreLinks() async {
    const playStoreUrl =
        'https://play.google.com/store/apps/details?id=seu.pacote.aqui';
    const appStoreUrl = 'https://apps.apple.com/app/idxxxxxxxxx';

    final url = Theme.of(context).platform == TargetPlatform.iOS
        ? appStoreUrl
        : playStoreUrl;

    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    } else {
      debugPrint("❌ Não foi possível abrir o link da loja.");
    }
  }

  void _showAd() async {
    if (kIsWeb) {
      // 💻 Flutter Web — mostra aviso e não dá recompensa
      await showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text("⚠️ Função disponível apenas no app"),
          content: const Text(
            "Para assistir anúncios e ganhar tokens, instale a nossa app disponível na Play Store ou App Store.",
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Fechar"),
            ),
            ElevatedButton.icon(
              icon: const Icon(Icons.open_in_new),
              label: const Text("Abrir loja"),
              onPressed: () async {
                Navigator.pop(context);
                await _openStoreLinks();
              },
            ),
          ],
        ),
      );
      widget.onAdFinished(false);
      return;
    }

    if (_rewardedAd == null) return;

    _rewardedAd!.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        debugPrint("📴 Anúncio fechado");
        ad.dispose();

        // ✅ Só chama o callback se ainda não ganhou recompensa
        if (!_rewardGiven) {
          widget.onAdFinished(false);
        }

        setState(() {
          _rewardedAd = null;
          _isAdLoaded = false;
          _rewardGiven = false;
        });

        _loadRewardedAd(); // prepara o próximo
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        debugPrint("⚠️ Falha ao mostrar anúncio: $error");
        ad.dispose();
        setState(() {
          _rewardedAd = null;
          _isAdLoaded = false;
          _rewardGiven = false;
        });
        _loadRewardedAd();
        widget.onAdFinished(false);
      },
    );

    _rewardedAd!.show(
      onUserEarnedReward: (AdWithoutView ad, RewardItem reward) async {
        if (_rewardGiven) return;
        _rewardGiven = true;
        await _giveReward(); // 💰 recompensa apenas aqui
        widget.onAdFinished(true);
      },
    );

    _rewardedAd = null;
  }

  Future<void> _giveReward() async {
    final userRef =
    FirebaseFirestore.instance.collection('users').doc(widget.userId);

    try {
      final snap = await userRef.get();
      double saldoAtual = 0.0;

      if (snap.exists && snap.data()!.containsKey('saldo')) {
        final dynamic valor = snap['saldo'];
        if (valor is int) saldoAtual = valor.toDouble();
        else if (valor is double) saldoAtual = valor;
      }

      final novoSaldo = saldoAtual + 0.20;

      await userRef.update({'saldo': novoSaldo});

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              "🎉 Recebeste 0.20 tokens! (novo saldo: ${novoSaldo.toStringAsFixed(2)})",
            ),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      debugPrint("❌ Erro ao dar recompensa: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("⚠️ Erro ao atualizar saldo.")),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text("🎥 Ver anúncio e ganhar tokens"),
      content: kIsWeb
          ? const Text(
          "Esta função está disponível apenas no app. Instale para começar a ganhar tokens assistindo anúncios!")
          : _isAdLoaded
          ? const Text("Clique em 'Ver Anúncio' para receber 0.20 tokens.")
          : const Text("A carregar anúncio..."),
      actions: [
        TextButton(
          onPressed: () {
            _rewardedAd?.dispose();
            setState(() {
              _rewardedAd = null;
              _isAdLoaded = false;
              _rewardGiven = false;
            });
            widget.onAdFinished(false);
          },
          child: const Text("Cancelar"),
        ),
        ElevatedButton(
          onPressed: kIsWeb
              ? _showAd
              : (_isAdLoaded ? _showAd : null),
          child: Text(kIsWeb ? "Abrir Loja" : "Ver Anúncio"),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _rewardedAd?.dispose();
    super.dispose();
  }
}
