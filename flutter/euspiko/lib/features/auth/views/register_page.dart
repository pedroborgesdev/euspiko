import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/theme/colors.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/minimal_text_field.dart';
import '../../../core/widgets/custom_toast.dart';
import '../../../core/widgets/loading_overlay.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_flow_bloc.dart';
import 'widgets/login_images.dart'; // caso queira adicionar animações no futuro

class RegisterPage extends StatelessWidget {
  const RegisterPage({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final usernameController = TextEditingController();
    final emailController = TextEditingController();
    final passwordController = TextEditingController();
    final confirmPasswordController = TextEditingController();
    final ValueNotifier<bool> showAnimatedImages = ValueNotifier(true);

    return BlocConsumer<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthSuccess) {
          context.read<AuthFlowBloc>().add(
            const ChangeAuthPage(AuthFlowPage.codeVerification),
          );
        } else if (state is AuthFailure) {
          showAnimatedImages.value = false;
          CustomToast.show(
            context,
            message: state.message ?? "Erro ao criar conta",
            backgroundColor: AppColors.red800,
            onDismiss: () {
              showAnimatedImages.value = true;
            },
          );
        }
      },

      builder: (context, state) {
        final isLoading = state is AuthLoading;

        return LoadingOverlay(
          isLoading: isLoading,
          child: Scaffold(
            resizeToAvoidBottomInset: false,
            backgroundColor: AppColors.white,
            body: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onTap: () => FocusScope.of(context).unfocus(),
              child: Stack(
                children: [
                  // Conteúdo principal
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      children: [
                        SizedBox(height: MediaQuery.of(context).size.height * 0.175),
                        Center(
                          child: Text(
                            "Criar conta",
                            style: TextStyle(
                              color: AppColors.black900,
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                        MinimalTextField(
                          label: 'Usuário',
                          controller: usernameController,
                        ),
                        const SizedBox(height: 24),
                        MinimalTextField(
                          label: 'E-mail',
                          controller: emailController,
                        ),
                        const SizedBox(height: 24),
                        MinimalTextField(
                          label: 'Senha',
                          controller: passwordController,
                        ),
                        const SizedBox(height: 24),
                        SizedBox(
                          width: double.infinity,
                          child: CustomButton(
                            text: "Criar Conta",
                            icon: const Icon(Icons.person_add, size: 20),
                            onPressed: () {
                              FocusScope.of(context).unfocus();
                              context.read<AuthBloc>().add(
                                AuthRegisterRequested(
                                  usernameController.text,
                                  emailController.text,
                                  passwordController.text,
                                ),
                              );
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
                              "Já tenho uma conta.",
                              style: TextStyle(
                                color: AppColors.blue800,
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 40),
                        Center(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 30),
                            child: Text(
                              "Fique tranquilo, suas informações estão 100% seguras em nossos sistemas!",
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: AppColors.black400,
                                fontSize: 16,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // AnimatedImages fixo no topo, independente do teclado
                  ValueListenableBuilder<bool>(
                    valueListenable: showAnimatedImages,
                    builder: (context, value, child) {
                      return value ? const AnimatedImages() : const SizedBox.shrink();
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}