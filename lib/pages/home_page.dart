import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final supabase = Supabase.instance.client;

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  String? _publicImageUrl;
  bool _isUploading = false;

  Future<void> _pickAndUploadToPublicBucket() async {
    final picker = ImagePicker();

    // buka gallery
    final picked = await picker.pickImage(source: ImageSource.gallery);

    // jika user batal pilih gambar
    if (picked == null) return;

    setState(() => _isUploading = true);

    try {
      final fileName =
          '${DateTime.now().millisecondsSinceEpoch}_${picked.name}';
      final filePath = 'uploads/$fileName';

      // ===== KHUSUS WEB =====
      if (kIsWeb) {
        final bytes = await picked.readAsBytes();

        await supabase.storage
            .from('kampushub-images')
            .uploadBinary(
              filePath,
              bytes,
              fileOptions: const FileOptions(
                contentType: 'image/png',
              ),
            );
      } else {
        // ===== MOBILE =====
        final file = File(picked.path);

        await supabase.storage
            .from('kampushub-images')
            .upload(filePath, file);
      }

      // ambil public URL
      final publicUrl = supabase.storage
          .from('kampushub-images')
          .getPublicUrl(filePath);

      if (mounted) {
        setState(() {
          _publicImageUrl = publicUrl;
        });
      }
    } catch (e) {
      debugPrint('Error upload: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal upload: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isUploading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Supabase Image Upload'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // loading saat upload
            if (_isUploading) const LinearProgressIndicator(),

            const SizedBox(height: 16),

            // tombol pilih & upload gambar
            ElevatedButton(
              onPressed:
                  _isUploading ? null : _pickAndUploadToPublicBucket,
              child: const Text('Pilih & Upload Gambar'),
            ),

            const SizedBox(height: 24),

            // tampilkan gambar
            if (_publicImageUrl != null) ...[
              const Text('Gambar dari Public URL:'),
              const SizedBox(height: 8),
              Expanded(
                child: Image.network(_publicImageUrl!),
              ),
              const SizedBox(height: 8),
              SelectableText(
                _publicImageUrl!,
                style: const TextStyle(fontSize: 12),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
