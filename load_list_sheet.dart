import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../main.dart';
import '../services/storage_service.dart';

/// Devuelve el texto crudo de la lista cargada, o null si el usuario canceló.
Future<String?> showLoadListSheet(BuildContext context) {
  return showModalBottomSheet<String>(
    context: context,
    backgroundColor: AppColors.surface,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (_) => const _LoadListContent(),
  );
}

class _LoadListContent extends StatefulWidget {
  const _LoadListContent();
  @override
  State<_LoadListContent> createState() => _LoadListContentState();
}

class _LoadListContentState extends State<_LoadListContent> {
  int _tab = 0; // 0 url, 1 archivo, 2 pegar texto
  final _urlCtrl = TextEditingController();
  final _pasteCtrl = TextEditingController();
  String? _pickedFileText;
  String? _pickedFileName;
  bool _remember = true;
  bool _loading = false;
  String? _error;

  Future<void> _pickFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['m3u', 'm3u8', 'txt'],
    );
    if (result != null && result.files.single.bytes != null) {
      setState(() {
        _pickedFileText = String.fromCharCodes(result.files.single.bytes!);
        _pickedFileName = result.files.single.name;
      });
    } else if (result != null && result.files.single.path != null) {
      // En algunas plataformas bytes viene vacío pero sí hay path.
      final file = result.files.single;
      setState(() {
        _pickedFileName = file.name;
      });
    }
  }

  Future<void> _confirm() async {
    setState(() { _loading = true; _error = null; });
    try {
      String text;
      if (_tab == 0) {
        final url = _urlCtrl.text.trim();
        if (url.isEmpty) throw 'Escribe una URL.';
        final res = await http.get(Uri.parse(url));
        if (res.statusCode != 200) {
          throw 'El servidor respondió con error ${res.statusCode}.';
        }
        text = res.body;
      } else if (_tab == 1) {
        if (_pickedFileText == null) throw 'Elige un archivo.';
        text = _pickedFileText!;
      } else {
        text = _pasteCtrl.text;
        if (text.trim().isEmpty) throw 'Pega el contenido de tu lista.';
      }

      if (_remember) {
        await StorageService.saveList(text);
      } else {
        await StorageService.forgetList();
      }

      if (mounted) Navigator.of(context).pop(text);
    } catch (e) {
      setState(() => _error = e is String ? e : 'Error al cargar: $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 20, right: 20, top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Cargar lista M3U',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          Row(
            children: [
              _tabButton('Desde URL', 0),
              const SizedBox(width: 8),
              _tabButton('Desde archivo', 1),
              const SizedBox(width: 8),
              _tabButton('Pegar texto', 2),
            ],
          ),
          const SizedBox(height: 16),
          if (_tab == 0)
            TextField(
              controller: _urlCtrl,
              style: const TextStyle(color: AppColors.text),
              decoration: _fieldDecoration('https://proveedor.com/lista.m3u'),
            ),
          if (_tab == 1)
            Row(
              children: [
                OutlinedButton(
                  onPressed: _pickFile,
                  child: const Text('Elegir archivo'),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    _pickedFileName ?? 'Ningún archivo elegido',
                    style: const TextStyle(color: AppColors.textDim),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          if (_tab == 2)
            TextField(
              controller: _pasteCtrl,
              maxLines: 8,
              style: const TextStyle(
                  color: AppColors.text, fontFamily: 'monospace', fontSize: 12),
              decoration: _fieldDecoration('#EXTM3U\n#EXTINF:-1,Canal\nhttps://...'),
            ),
          const SizedBox(height: 12),
          Row(
            children: [
              Checkbox(
                value: _remember,
                activeColor: AppColors.accent,
                onChanged: (v) => setState(() => _remember = v ?? true),
              ),
              const Expanded(
                child: Text('Recordar esta lista en este dispositivo',
                    style: TextStyle(color: AppColors.textDim, fontSize: 13)),
              ),
            ],
          ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: 4, bottom: 8),
              child: Text(_error!,
                  style: const TextStyle(color: AppColors.accent, fontSize: 13)),
            ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Cancelar'),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: _loading ? null : _confirm,
                child: _loading
                    ? const SizedBox(
                        width: 18, height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2))
                    : const Text('Cargar'),
              ),
            ],
          ),
          TextButton(
            onPressed: () async {
              await StorageService.forgetList();
              setState(() => _error = 'Lista guardada eliminada de este dispositivo.');
            },
            child: const Text('Olvidar lista guardada'),
          ),
        ],
      ),
    );
  }

  Widget _tabButton(String label, int index) {
    final active = _tab == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _tab = index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: active ? AppColors.accent : AppColors.bg2,
            borderRadius: BorderRadius.circular(6),
          ),
          alignment: Alignment.center,
          child: Text(label,
              style: TextStyle(
                  fontSize: 12.5,
                  color: active ? Colors.white : AppColors.textDim)),
        ),
      ),
    );
  }

  InputDecoration _fieldDecoration(String hint) => InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: AppColors.textDim, fontSize: 12),
        filled: true,
        fillColor: AppColors.bg2,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: BorderSide.none,
        ),
      );
}
