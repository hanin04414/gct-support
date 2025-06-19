import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:open_file/open_file.dart';
import 'package:intl/intl.dart';
import '../../models/pdf_document.dart';
import '../../utils/app_theme.dart';

class PdfViewerScreen extends StatefulWidget {
  final PdfDocument document;

  const PdfViewerScreen({super.key, required this.document});

  @override
  State<PdfViewerScreen> createState() => _PdfViewerScreenState();
}

class _PdfViewerScreenState extends State<PdfViewerScreen> {
  int _currentPage = 0;
  int _totalPages = 0;
  bool _isReady = false;
  String _errorMessage = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.document.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.open_in_new),
            onPressed: _openWithExternalApp,
            tooltip: 'Ouvrir avec une autre app',
          ),
          IconButton(
            icon: const Icon(Icons.info),
            onPressed: _showDocumentInfo,
            tooltip: 'Informations',
          ),
        ],
      ),
      body: Column(
        children: [
          // Barre de progression
          if (_isReady && _totalPages > 0)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              color: Colors.grey[100],
              child: Row(
                children: [
                  Text(
                    'Page ${_currentPage + 1} sur $_totalPages',
                    style: AppTheme.captionStyle,
                  ),
                  const Spacer(),
                  Text(
                    widget.document.fileSizeFormatted,
                    style: AppTheme.captionStyle,
                  ),
                ],
              ),
            ),

          // Visualiseur PDF
          Expanded(
            child: _buildPdfViewer(),
          ),
        ],
      ),
    );
  }

  Widget _buildPdfViewer() {
    final file = File(widget.document.filePath);
    
    if (!file.existsSync()) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.red,
            ),
            SizedBox(height: 16),
            Text(
              'Fichier non trouvé',
              style: AppTheme.subheadingStyle,
            ),
            SizedBox(height: 8),
            Text(
              'Le fichier PDF n\'existe plus sur l\'appareil',
              style: AppTheme.captionStyle,
            ),
          ],
        ),
      );
    }

    if (_errorMessage.isNotEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.red,
            ),
            const SizedBox(height: 16),
            const Text(
              'Erreur de chargement',
              style: AppTheme.subheadingStyle,
            ),
            const SizedBox(height: 8),
            Text(
              _errorMessage,
              style: AppTheme.captionStyle,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _openWithExternalApp,
              child: const Text('Ouvrir avec une autre app'),
            ),
          ],
        ),
      );
    }

    return PDFView(
      filePath: widget.document.filePath,
      enableSwipe: true,
      swipeHorizontal: false,
      autoSpacing: false,
      pageFling: true,
      pageSnap: true,
      defaultPage: _currentPage,
      fitPolicy: FitPolicy.BOTH,
      preventLinkNavigation: false,
      onRender: (pages) {
        setState(() {
          _totalPages = pages!;
          _isReady = true;
        });
      },
      onError: (error) {
        setState(() {
          _errorMessage = error.toString();
        });
      },
      onPageError: (page, error) {
        setState(() {
          _errorMessage = 'Erreur page $page: $error';
        });
      },
      onViewCreated: (PDFViewController controller) {
        // Contrôleur PDF créé
      },
      onLinkHandler: (String? uri) {
        // Gérer les liens dans le PDF
      },
      onPageChanged: (int? page, int? total) {
        setState(() {
          _currentPage = page ?? 0;
        });
      },
    );
  }

  Future<void> _openWithExternalApp() async {
    try {
      final result = await OpenFile.open(widget.document.filePath);
      if (result.type != ResultType.done) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Impossible d\'ouvrir le fichier: ${result.message}'),
              backgroundColor: AppTheme.errorColor,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur lors de l\'ouverture: $e'),
            backgroundColor: AppTheme.errorColor,
          ),
        );
      }
    }
  }

  void _showDocumentInfo() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Informations du document'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _InfoRow(
              label: 'Titre',
              value: widget.document.title,
            ),
            if (widget.document.description != null)
              _InfoRow(
                label: 'Description',
                value: widget.document.description!,
              ),
            _InfoRow(
              label: 'Nom du fichier',
              value: widget.document.fileName,
            ),
            _InfoRow(
              label: 'Taille',
              value: widget.document.fileSizeFormatted,
            ),
            _InfoRow(
              label: 'Date d\'ajout',
              value: DateFormat('dd/MM/yyyy à HH:mm').format(widget.document.createdAt),
            ),
            if (_totalPages > 0)
              _InfoRow(
                label: 'Nombre de pages',
                value: _totalPages.toString(),
              ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Fermer'),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppTheme.captionStyle.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: AppTheme.bodyStyle,
          ),
        ],
      ),
    );
  }
}
