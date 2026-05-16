import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:gallery_saver_plus/gallery_saver.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import '../services/image_processing_service.dart';

class ResultScreen extends StatefulWidget {
  final Uint8List originalBytes;
  final Uint8List grayBytes;
  final Uint8List edgeBytes;
  final String capturedAt;
  final String locationInfo;

  const ResultScreen({
    super.key,
    required this.originalBytes,
    required this.grayBytes,
    required this.edgeBytes,
    required this.capturedAt,
    required this.locationInfo,
  });

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  int _selectedTab = 0;
  double _threshold = 128;
  Uint8List? _thresholdBytes;
  bool _isApplyingThreshold = false;
  bool _isSaving = false;

  final List<String> _tabLabels = ['Original', 'Cinza', 'Bordas', 'Threshold'];
  final List<IconData> _tabIcons = [
    Icons.image,
    Icons.image_outlined,
    Icons.border_all,
    Icons.tune,
  ];

  final List<Map<String, String>> _filterInfo = [
    {
      'titulo': 'Imagem Original',
      'descricao': 'Imagem capturada pela câmera sem nenhum processamento.',
      'tecnica': 'Nenhum filtro aplicado',
    },
    {
      'titulo': 'Tons de Cinza',
      'descricao':
          'Conversão para escala de cinza usando a fórmula de luminância: Y = 0.299R + 0.587G + 0.114B.',
      'tecnica': 'Luminância ponderada (ITU-R BT.601)',
    },
    {
      'titulo': 'Bordas Detectadas',
      'descricao':
          'Detecção de bordas com o operador Sobel. Calcula gradientes horizontais (Gx) e verticais (Gy) para encontrar regiões de alta variação de intensidade.',
      'tecnica': 'Operador Sobel (magnitude do gradiente)',
    },
    {
      'titulo': 'Threshold (Binarização)',
      'descricao':
          'Binarização da imagem em tons de cinza com threshold ajustável. Pixels acima do threshold ficam brancos; abaixo, pretos.',
      'tecnica': 'Limiarização global (binarização)',
    },
  ];

  @override
  void initState() {
    super.initState();
    _applyThreshold(_threshold.toInt());
  }

  Future<void> _applyThreshold(int value) async {
    setState(() => _isApplyingThreshold = true);
    final result =
        await ImageProcessingService.applyThreshold(widget.grayBytes, value);
    if (mounted) {
      setState(() {
        _thresholdBytes = result;
        _isApplyingThreshold = false;
      });
    }
  }

  Uint8List get _currentImage {
    switch (_selectedTab) {
      case 0:
        return widget.originalBytes;
      case 1:
        return widget.grayBytes;
      case 2:
        return widget.edgeBytes;
      case 3:
        return _thresholdBytes ?? widget.grayBytes;
      default:
        return widget.originalBytes;
    }
  }

  Future<void> _saveImage() async {
    setState(() => _isSaving = true);
    try {
      final tempDir = await getTemporaryDirectory();
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final file = File('${tempDir.path}/detector_bordas_$timestamp.png');
      await file.writeAsBytes(_currentImage);

      final success = await GallerySaver.saveImage(file.path);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(success == true
                ? 'Imagem salva na galeria!'
                : 'Erro ao salvar imagem.'),
            backgroundColor:
                success == true ? Colors.green[700] : Colors.red[700],
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erro: $e'),
            backgroundColor: Colors.red[700],
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final info = _filterInfo[_selectedTab];

    return Scaffold(
      backgroundColor: const Color(0xFF1A1A2E),
      appBar: AppBar(
        backgroundColor: const Color(0xFF4B0082),
        foregroundColor: Colors.white,
        title: const Text(
          'Detector de Bordas',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: _isSaving
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: Colors.white),
                  )
                : const Icon(Icons.save_alt),
            tooltip: 'Salvar imagem',
            onPressed: _isSaving ? null : _saveImage,
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      '2. Resultado',
                      style: const TextStyle(
                        color: Color(0xFF9B59B6),
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Confira abaixo a imagem ${info['titulo']!.toLowerCase()}.',
                      style: const TextStyle(color: Colors.white70),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      info['titulo']!,
                      style: const TextStyle(
                        color: Color(0xFF9B59B6),
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: _isApplyingThreshold && _selectedTab == 3
                          ? Container(
                              height: 250,
                              color: const Color(0xFF16213E),
                              child: const Center(
                                child: CircularProgressIndicator(
                                    color: Color(0xFF9B59B6)),
                              ),
                            )
                          : Image.memory(
                              _currentImage,
                              fit: BoxFit.contain,
                            ),
                    ),
                    if (_selectedTab == 3) ...[
                      const SizedBox(height: 16),
                      Text(
                        'Valor do threshold: ${_threshold.toInt()}',
                        style: const TextStyle(
                          color: Color(0xFF9B59B6),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Slider(
                        value: _threshold,
                        min: 0,
                        max: 255,
                        divisions: 255,
                        activeColor: const Color(0xFF9B59B6),
                        inactiveColor: const Color(0xFF4B0082),
                        label: _threshold.toInt().toString(),
                        onChanged: (value) {
                          setState(() => _threshold = value);
                        },
                        onChangeEnd: (value) {
                          _applyThreshold(value.toInt());
                        },
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: const [
                          Text('0',
                              style: TextStyle(color: Colors.white54)),
                          Text('255',
                              style: TextStyle(color: Colors.white54)),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _threshold < 85
                            ? 'Valores baixos deixam mais áreas claras.'
                            : _threshold < 170
                                ? 'Valor médio gera mais contraste.'
                                : 'Valores altos deixam menos áreas claras.',
                        style: const TextStyle(
                            color: Colors.white54, fontSize: 12),
                        textAlign: TextAlign.center,
                      ),
                    ],
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFF16213E),
                        borderRadius: BorderRadius.circular(12),
                        border:
                            Border.all(color: const Color(0xFF4B0082)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Icon(Icons.info_outline,
                                  color: Color(0xFF9B59B6), size: 18),
                              SizedBox(width: 6),
                              Text(
                                'Informações do processamento',
                                style: TextStyle(
                                  color: Color(0xFF9B59B6),
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          _infoRow('Técnica', info['tecnica']!),
                          const SizedBox(height: 4),
                          _infoRow('Descrição', info['descricao']!),
                          const Divider(color: Color(0xFF4B0082), height: 20),
                          _infoRow('Capturado em', widget.capturedAt),
                          const SizedBox(height: 4),
                          _infoRow('Localização', widget.locationInfo),
                        ],
                      ),
                    ),
                    const SizedBox(height: 80),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Color(0xFF16213E),
          border: Border(top: BorderSide(color: Color(0xFF4B0082))),
        ),
        child: SafeArea(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(_tabLabels.length, (index) {
              final selected = _selectedTab == index;
              return GestureDetector(
                onTap: () => setState(() => _selectedTab = index),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      vertical: 10, horizontal: 12),
                  decoration: BoxDecoration(
                    color: selected
                        ? const Color(0xFF4B0082)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        _tabIcons[index],
                        color: selected
                            ? Colors.white
                            : Colors.white38,
                        size: 22,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _tabLabels[index],
                        style: TextStyle(
                          color: selected ? Colors.white : Colors.white38,
                          fontSize: 11,
                          fontWeight: selected
                              ? FontWeight.bold
                              : FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return RichText(
      text: TextSpan(
        children: [
          TextSpan(
            text: '$label: ',
            style: const TextStyle(
                color: Colors.white70,
                fontWeight: FontWeight.bold,
                fontSize: 12),
          ),
          TextSpan(
            text: value,
            style: const TextStyle(color: Colors.white54, fontSize: 12),
          ),
        ],
      ),
    );
  }
}
