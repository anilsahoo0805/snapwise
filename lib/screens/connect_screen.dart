import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../core/immich_client.dart';
import '../core/secure_storage.dart';
import '../providers/app_provider.dart';

class ConnectScreen extends ConsumerStatefulWidget {
  const ConnectScreen({super.key});

  @override
  ConsumerState<ConnectScreen> createState() => _ConnectScreenState();
}

class _ConnectScreenState extends ConsumerState<ConnectScreen> {
  final _urlController = TextEditingController(text: 'http://');
  final _keyController = TextEditingController();
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _tryAutoConnect();
  }

  Future<void> _tryAutoConnect() async {
    final creds = await SecureStorage.loadCredentials();
    if (creds == null) return;
    _urlController.text = creds.url;
    _keyController.text = creds.apiKey;
    await _connect(creds.url, creds.apiKey);
  }

  Future<void> _connect(String url, String apiKey) async {
    setState(() { _loading = true; _error = null; });
    try {
      final client = ImmichClient(baseUrl: url, apiKey: apiKey);
      await client.ping();
      await SecureStorage.saveCredentials(url, apiKey);
      ref.read(immichClientProvider.notifier).state = client;
      if (mounted) context.go('/dashboard');
    } catch (e) {
      setState(() { _error = 'Could not connect. Check your URL and API key.'; });
    } finally {
      setState(() { _loading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F0F),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 48),
              const Text('Snapwise',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 32,
                      fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text('Connect to your Immich server',
                  style: TextStyle(color: Colors.grey[400], fontSize: 16)),
              const SizedBox(height: 48),
              _label('Server URL'),
              const SizedBox(height: 8),
              _field(_urlController, 'http://192.168.1.x:2283',
                  keyboardType: TextInputType.url),
              const SizedBox(height: 24),
              _label('API Key'),
              const SizedBox(height: 8),
              _field(_keyController, 'Your Immich API key',
                  obscure: true),
              const SizedBox(height: 8),
              GestureDetector(
                onTap: () => _showApiKeyHelp(),
                child: Text('How to get your API key →',
                    style: TextStyle(
                        color: Colors.blue[300], fontSize: 13)),
              ),
              const SizedBox(height: 32),
              if (_error != null) ...[
                Text(_error!,
                    style: const TextStyle(color: Colors.redAccent)),
                const SizedBox(height: 16),
              ],
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: _loading
                      ? null
                      : () => _connect(
                          _urlController.text.trim(),
                          _keyController.text.trim()),
                  child: _loading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2))
                      : const Text('Connect',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _label(String text) => Text(text,
      style: TextStyle(color: Colors.grey[400], fontSize: 13));

  Widget _field(TextEditingController c, String hint,
      {bool obscure = false, TextInputType? keyboardType}) =>
      TextField(
        controller: c,
        obscureText: obscure,
        keyboardType: keyboardType,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(color: Colors.grey[600]),
          filled: true,
          fillColor: const Color(0xFF1C1C1C),
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide.none),
        ),
      );

  void _showApiKeyHelp() {
    showModalBottomSheet(
        context: context,
        backgroundColor: const Color(0xFF1C1C1C),
        shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
        builder: (_) => Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Getting your API key',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              ...[
                '1. Open Immich in your browser',
                '2. Click your profile photo → Account Settings',
                '3. Scroll to "API Keys"',
                '4. Click "New API Key" → give it a name',
                '5. Copy the key and paste it here',
              ].map((s) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Text(s,
                    style: TextStyle(color: Colors.grey[300], fontSize: 14)),
              )),
              const SizedBox(height: 16),
            ],
          ),
        ));
  }
}
