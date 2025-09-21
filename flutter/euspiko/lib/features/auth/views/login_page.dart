import 'package:euspiko/core/theme/colors.dart';
import 'package:euspiko/core/widgets/custom_button.dart';
import 'package:euspiko/core/widgets/switcher_overlay.dart';
import 'package:euspiko/features/auth/views/widgets/login_images.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/widgets/loading_overlay.dart';
import '../../../core/widgets/custom_toast.dart';
import '../../../core/widgets/minimal_text_field.dart';

import '../bloc/auth_bloc.dart';
import '../bloc/auth_flow_bloc.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final usernameController = TextEditingController();
    final passwordController = TextEditingController();
    final ValueNotifier<bool> showAnimatedImages = ValueNotifier(true);

    return BlocConsumer<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthSuccess) {
          SwitcherOverlay.fadeTo(context, '/home');
        } else if (state is AuthFailure) {
          showAnimatedImages.value = false; 
          CustomToast.show(
            context,
            message: "Credenciais inválidas",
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
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      children: [
                        SizedBox(height: MediaQuery.of(context).size.height * 0.175),
                        Center(
                          child: Text(
                            "Entrar",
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
                          label: 'Senha',
                          controller: passwordController,
                        ),
                        const SizedBox(height: 24),
                        SizedBox(
                          width: double.infinity, 
                          child: CustomButton(
                            text: "Entrar",
                            icon: Icon(Icons.login, size: 20),
                            onPressed: () {
                              FocusScope.of(context).unfocus();
                              context.read<AuthBloc>().add(
                                AuthLoginRequested(
                                  usernameController.text,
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
                                const ChangeAuthPage(AuthFlowPage.register),
                              );
                            },
                            child: Text(
                              "Não tenho uma conta.",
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
