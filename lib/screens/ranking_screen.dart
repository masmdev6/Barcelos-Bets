import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:visibility_detector/visibility_detector.dart';
import 'home_screen.dart';

const Color _gradientStart = Color(0xFFE53935);
const Color _primaryTextColor = Color(0xFF333333);
const Color _rankGold = Color(0xFFFFD700);
const Color _rankSilver = Color(0xFFC0C0C0);
const Color _rankBronze = Color(0xFFCD7F32);

class RankingScreen extends StatefulWidget {
  final String currentUserName;
  const RankingScreen({super.key, required this.currentUserName});

  @override
  State<RankingScreen> createState() => _RankingScreenState();
}

class _RankingScreenState extends State<RankingScreen> {
  OverlayEntry? _overlayEntry;
  bool _userVisible = false;
  Map<String, dynamic>? _currentUserData;
  int? _userRank;

  @override
  void dispose() {
    _removeOverlay();
    super.dispose();
  }

  void _showOverlay(BuildContext context) {
    if (_overlayEntry != null) return;

    final overlay = Overlay.of(context);
    _overlayEntry = OverlayEntry(
      builder: (_) => Positioned(
        bottom: 10,
        left: 8,
        right: 8,
        child: Material(
          color: Colors.transparent,
          child: AnimatedOpacity(
            opacity: 1.0,
            duration: const Duration(milliseconds: 300),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.95),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: _gradientStart, width: 3.5),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 6,
                    offset: Offset(0, -2),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: _gradientStart,
                        child: Text(
                          '$_userRank',
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, color: Colors.white),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        _currentUserData?['nome'] ?? 'Você',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: _primaryTextColor,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    '€${(_currentUserData?['saldo'] as num?)?.toStringAsFixed(2) ?? '0.00'}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 16,
                      color: _gradientStart,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    overlay.insert(_overlayEntry!);
  }

  void _removeOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  void _updateOverlayVisibility(BuildContext context, bool visible) {
    if (visible == _userVisible) return;
    _userVisible = visible;
    if (_userVisible) {
      _removeOverlay();
    } else {
      if (_currentUserData != null && _userRank != null) {
        _showOverlay(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return GradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: _gradientStart,
          foregroundColor: Colors.white,
          title: const Text(
            'Ranking de Apostadores',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
        body: StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('users')
              .where('role', isEqualTo: 'user')
              .orderBy('saldo', descending: true)
              .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return Center(
                child: Text(
                  'Erro ao carregar o ranking: ${snapshot.error}',
                  style: const TextStyle(color: Colors.white),
                ),
              );
            }
            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
              return const Center(
                child: Text(
                  'Nenhum utilizador encontrado.',
                  style: TextStyle(color: Colors.white),
                ),
              );
            }

            final users = snapshot.data!.docs;
            for (int i = 0; i < users.length; i++) {
              final data = users[i].data() as Map<String, dynamic>;
              if ((data['nome'] ?? '').toString().trim().toLowerCase() ==
                  widget.currentUserName.trim().toLowerCase()) {
                _userRank = i + 1;
                _currentUserData = data;
                break;
              }
            }

            // 👇 Se ao entrar o nome não estiver visível, mostra o overlay logo
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (!_userVisible &&
                  _currentUserData != null &&
                  _overlayEntry == null) {
                _showOverlay(context);
              }
            });

            return ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 10),
              itemCount: users.length,
              itemBuilder: (context, index) {
                final userDoc = users[index];
                final user = userDoc.data() as Map<String, dynamic>;
                final rank = index + 1;
                final saldo = (user['saldo'] as num?)?.toDouble() ?? 0;
                final nome = user['nome'] ?? 'Anónimo';
                final isCurrentUser = nome.toString().trim().toLowerCase() ==
                    widget.currentUserName.trim().toLowerCase();

                Color rankColor = Colors.white;
                IconData rankIcon = Icons.star;

                if (rank == 1) {
                  rankColor = _rankGold;
                  rankIcon = Icons.emoji_events;
                } else if (rank == 2) {
                  rankColor = _rankSilver;
                  rankIcon = Icons.emoji_events;
                } else if (rank == 3) {
                  rankColor = _rankBronze;
                  rankIcon = Icons.emoji_events;
                } else {
                  rankIcon = Icons.circle;
                  rankColor = Colors.white70;
                }

                final card = Card(
                  margin:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  elevation: isCurrentUser ? 8 : 3,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                    side: isCurrentUser
                        ? const BorderSide(
                        color: Colors.amberAccent, width: 4.5)
                        : BorderSide.none,
                  ),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: rankColor,
                      child: rank <= 3
                          ? Icon(rankIcon, color: _primaryTextColor)
                          : Text(
                        '$rank',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: _primaryTextColor,
                        ),
                      ),
                    ),
                    title: Text(
                      nome,
                      style: const TextStyle(
                          fontWeight: FontWeight.w600, fontSize: 16),
                    ),
                    trailing: Text(
                      '€${saldo.toStringAsFixed(2)}',
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 16,
                        color:
                        rank <= 3 ? _gradientStart : _primaryTextColor,
                      ),
                    ),
                  ),
                );

                if (isCurrentUser) {
                  return VisibilityDetector(
                    key: const Key('current_user_card'),
                    onVisibilityChanged: (info) {
                      final visible = info.visibleFraction > 0;
                      _updateOverlayVisibility(context, visible);
                    },
                    child: card,
                  );
                }
                return card;
              },
            );
          },
        ),
      ),
    );
  }
}
