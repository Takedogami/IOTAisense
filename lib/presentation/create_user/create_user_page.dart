import 'package:flutter/material.dart';
import 'package:aisense_iot/services/user_service.dart';

class CreateUserPage extends StatefulWidget {
  const CreateUserPage({super.key});

  @override
  State<CreateUserPage> createState() => _CreateUserPageState();
}

class _CreateUserPageState extends State<CreateUserPage> {
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  String selectedLevel = 'tecnico'; // nível padrão
  final availablePermissions = [
    'criar_area',
    'visualizar_equipamentos',
    'ver_historico',
    'remover_usuarios'
  ];

  final selectedPermissions = <String>{};
  bool isLoading = false;

  Future<void> submit() async {
    setState(() => isLoading = true);

    final user = {
      'nome': nameController.text,
      'email': emailController.text,
      'senha': passwordController.text,
      'nivel': selectedLevel,
      'permissoes': selectedPermissions.toList(),
    };

    final success = await UserService(baseUrl: 'http://localhost:8080')
        .createUsuario(user: user);

    setState(() => isLoading = false);

    final message = success
        ? 'Usuário criado com sucesso!'
        : 'Erro ao criar usuário. Verifique os dados ou a conexão.';

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(success ? 'Sucesso' : 'Erro'),
        content: Text(message),
        actions: [
          TextButton(
            child: const Text('OK'),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Criar Novo Usuário')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: 'Nome'),
            ),
            TextField(
              controller: emailController,
              decoration: const InputDecoration(labelText: 'Email'),
            ),
            TextField(
              controller: passwordController,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Senha'),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: selectedLevel,
              decoration: const InputDecoration(labelText: 'Nível'),
              items: ['admin', 'tecnico', 'visitante']
                  .map((nivel) => DropdownMenuItem(
                        value: nivel,
                        child: Text(nivel.toUpperCase()),
                      ))
                  .toList(),
              onChanged: (value) {
                if (value != null) setState(() => selectedLevel = value);
              },
            ),
            const SizedBox(height: 16),
            Text('Permissões', style: theme.textTheme.titleMedium),
            ...availablePermissions.map((permission) => CheckboxListTile(
                  title: Text(permission.replaceAll('_', ' ')),
                  value: selectedPermissions.contains(permission),
                  onChanged: (isChecked) {
                    setState(() {
                      if (isChecked == true) {
                        selectedPermissions.add(permission);
                      } else {
                        selectedPermissions.remove(permission);
                      }
                    });
                  },
                )),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              icon: isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.person_add),
              label: const Text('Criar Usuário'),
              onPressed: isLoading ? null : submit,
            ),
          ],
        ),
      ),
    );
  }
}
