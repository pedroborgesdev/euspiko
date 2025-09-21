import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/theme/colors.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/minimal_text_field.dart';
import '../bloc/auth_flow_bloc.dart';

class CodeVerificationPage extends StatelessWidget {
  const CodeVerificationPage({super.key});

  @override
  Widget build(BuildContext context) {
    final codeController = TextEditingController();

    return Scaffold(
      backgroundColor: AppColors.white,
      body: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: () => FocusScope.of(context).unfocus(),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            children: [
              SizedBox(height: MediaQuery.of(context).size.height * 0.2),
              Center(
                child: Text(
                  "Verificação",
                  style: TextStyle(
                    color: AppColors.black900,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              MinimalTextField(
                label: 'Código de verificação',
                controller: codeController,
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: CustomButton(
                  text: "Confirmar",
                  icon: const Icon(Icons.check, size: 20),
                  onPressed: () {
                    FocusScope.of(context).unfocus();

                    // 🔹 Aqui você chamaria o AuthBloc para validar o código
                    // Sucesso → navegar para home
                    Navigator.pushReplacementNamed(context, '/home');
                  },
                ),
              ),
              const SizedBox(height: 12),
              Center(
                child: InkWell(
                  onTap: () {
                    context.read<AuthFlowBloc>().add(
                      const ChangeAuthPage(AuthFlowPage.login),
                    );
                  },
                  child: Text(
                    "Voltar para login.",
                    style: TextStyle(
                      color: AppColors.blue800,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
