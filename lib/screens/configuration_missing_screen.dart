import 'package:flutter/material.dart';

class ConfigurationMissingScreen extends StatelessWidget {
  const ConfigurationMissingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('MyFinanceApp - Configuracao')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text(
              'Configure o Supabase para iniciar o app.',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            SizedBox(height: 14),
            Text('Execute o app com as variaveis:'),
            SizedBox(height: 8),
            SelectableText(
              'flutter run --dart-define=SUPABASE_URL=https://SEU-PROJETO.supabase.co --dart-define=SUPABASE_ANON_KEY=SUA_CHAVE_ANON',
            ),
          ],
        ),
      ),
    );
  }
}
