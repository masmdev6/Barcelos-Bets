import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_html/flutter_html.dart';

class HtmlPage extends StatefulWidget {
  final String assetPath;
  final String title;

  const HtmlPage({
    super.key,
    required this.assetPath,
    required this.title,
  });

  @override
  State<HtmlPage> createState() => _HtmlPageState();
}

class _HtmlPageState extends State<HtmlPage> {
  String _htmlContent = '';
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadHtml();
  }

  Future<void> _loadHtml() async {
    try {
      final htmlString = await rootBundle.loadString(widget.assetPath);
      setState(() {
        _htmlContent = htmlString;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _htmlContent = "<h3>Erro ao carregar o conteúdo.</h3>";
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        backgroundColor: const Color(0xFFE53935),
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Html(data: _htmlContent),
      ),
    );
  }
}
