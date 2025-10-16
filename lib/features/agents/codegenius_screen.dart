// lib/features/agents/codegenius_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';

import '../../core/widgets/glass_card.dart';
import '../../core/widgets/gradient_button.dart';
import '../../theme/colors.dart';

class CodeGeniusScreen extends StatefulWidget {
  const CodeGeniusScreen({super.key});

  @override
  State<CodeGeniusScreen> createState() => _CodeGeniusScreenState();
}

class _CodeGeniusScreenState extends State<CodeGeniusScreen> {
  final TextEditingController _promptController = TextEditingController();
  String? _generatedCode;
  String _language = 'dart';
  bool _isGenerating = false;

  @override
  void dispose() {
    _promptController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: const BoxDecoration(
                gradient: Gradients.neonGradient,
                shape: BoxShape.circle,
              ),
              child: const Icon(Iconsax.code, color: Colors.white, size: 18),
            ),
            const SizedBox(width: 10),
            Text('CodeGenius', style: GoogleFonts.poppins()),
          ],
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            GlassCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Describe what you want to build',
                    style: GoogleFonts.poppins(
                      color: AppColors.textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _promptController,
                    maxLines: 4,
                    decoration: InputDecoration(
                      hintText: 'e.g. A Flutter login form with email and password validation',
                      hintStyle: GoogleFonts.inter(color: AppColors.textSecondary),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    style: GoogleFonts.inter(color: AppColors.textPrimary),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: _language,
                          decoration: InputDecoration(
                            labelText: 'Language',
                            labelStyle: GoogleFonts.inter(color: AppColors.textSecondary),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          items: const [
                            DropdownMenuItem(value: 'dart', child: Text('Dart')),
                            DropdownMenuItem(value: 'python', child: Text('Python')),
                            DropdownMenuItem(value: 'javascript', child: Text('JavaScript')),
                          ],
                          onChanged: (v) => setState(() => _language = v ?? 'dart'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      GradientButton(
                        text: _isGenerating ? 'Generating…' : 'Generate',
                        onPressed: _isGenerating ? null : _onGenerate,
                        width: 140,
                      ),
                    ],
                  )
                ],
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: GlassCard(
                padding: const EdgeInsets.all(16),
                child: _generatedCode == null
                    ? _buildEmptyState()
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Text(
                                'Result',
                                style: GoogleFonts.poppins(
                                  color: AppColors.textPrimary,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const Spacer(),
                              IconButton(
                                tooltip: 'Copy code',
                                onPressed: () async {
                                  await Clipboard.setData(ClipboardData(text: _generatedCode!));
                                  if (mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(content: Text('Copied to clipboard')),
                                    );
                                  }
                                },
                                icon: const Icon(Iconsax.copy),
                                color: AppColors.textSecondary,
                              )
                            ],
                          ),
                          const SizedBox(height: 8),
                          Expanded(
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.black.withOpacity(0.08),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: AppColors.textSecondary.withOpacity(0.2)),
                              ),
                              padding: const EdgeInsets.all(12),
                              child: SingleChildScrollView(
                                child: SelectableText(
                                  _generatedCode!,
                                  style: GoogleFonts.robotoMono(fontSize: 12, color: AppColors.textPrimary),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Iconsax.code, size: 48, color: AppColors.textSecondary),
          const SizedBox(height: 12),
          Text(
            'Describe your task and tap Generate',
            style: GoogleFonts.inter(color: AppColors.textSecondary),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Future<void> _onGenerate() async {
    final prompt = _promptController.text.trim();
    if (prompt.isEmpty) {
      final messenger = ScaffoldMessenger.maybeOf(context);
      messenger?.showSnackBar(
        const SnackBar(content: Text('Please enter a prompt')),
      );
      return;
    }
    if (!mounted) return;
    setState(() => _isGenerating = true);
    await Future<void>.delayed(const Duration(milliseconds: 400));
    final code = _generateStubCode(prompt, _language);
    if (!mounted) return;
    setState(() {
      _generatedCode = code;
      _isGenerating = false;
    });
  }

  String _generateStubCode(String prompt, String language) {
    final lc = prompt.toLowerCase();
    switch (language) {
      case 'python':
        if (lc.contains('http') || lc.contains('request')) {
          return """import requests\n\nresp = requests.get('https://api.example.com/items')\nprint(resp.status_code)\nprint(resp.json())\n""";
        }
        return """def main():\n    print('Hello from CodeGenius!')\n\nif __name__ == '__main__':\n    main()\n""";
      case 'javascript':
        if (lc.contains('fetch') || lc.contains('api')) {
          return """async function load() {\n  const res = await fetch('https://api.example.com/items');\n  const data = await res.json();\n  console.log(data);\n}\n\nload();\n""";
        }
        return """function main() {\n  console.log('Hello from CodeGenius!');\n}\n\nmain();\n""";
      default: // dart
        if (lc.contains('login') || lc.contains('sign in')) {
          return """import 'package:flutter/material.dart';\n\nclass LoginForm extends StatefulWidget {\n  const LoginForm({super.key});\n  @override\n  State<LoginForm> createState() => _LoginFormState();\n}\n\nclass _LoginFormState extends State<LoginForm> {\n  final _formKey = GlobalKey<FormState>();\n  final _email = TextEditingController();\n  final _password = TextEditingController();\n\n  @override\n  Widget build(BuildContext context) {\n    return Form(\n      key: _formKey,\n      child: Column(\n        children: [\n          TextFormField(\n            controller: _email,\n            decoration: const InputDecoration(labelText: 'Email'),\n            validator: (v) => v != null && v.contains('@') ? null : 'Enter a valid email',\n          ),\n          const SizedBox(height: 12),\n          TextFormField(\n            controller: _password,\n            decoration: const InputDecoration(labelText: 'Password'),\n            obscureText: true,\n            validator: (v) => v != null && v.length >= 6 ? null : 'Min 6 chars',\n          ),\n          const SizedBox(height: 16),\n          ElevatedButton(\n            onPressed: () {\n              if (_formKey.currentState!.validate()) {\n                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Signing in…')));\n              }\n            },\n            child: const Text('Sign In'),\n          ),\n        ],\n      ),\n    );\n  }\n}\n""";
        }
        if (lc.contains('listview') || lc.contains('list view')) {
          return """ListView.separated(\n  itemCount: 20,\n  separatorBuilder: (_, __) => const Divider(),\n  itemBuilder: (_, i) => ListTile(\n    leading: const Icon(Iconsax.document),\n    title: Text('Item #\$i'),\n  ),\n);\n""";
        }
        return """void main() {\n  print('Hello from CodeGenius!');\n}\n""";
    }
  }
}
