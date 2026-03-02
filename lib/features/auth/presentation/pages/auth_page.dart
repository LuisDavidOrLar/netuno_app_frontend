import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../shared/styles/app_colors.dart';
import '../../../../shared/styles/text_styles.dart';
import '../widgets/custom_text_field.dart';
import '../../domain/models/user.dart'; //*
import '../../../home/presentation/pages/home_page.dart';
import '../providers/auth_providers.dart';

class AuthPage extends ConsumerStatefulWidget {
  const AuthPage({super.key});

  @override
  ConsumerState<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends ConsumerState<AuthPage> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _handleLogin() {
    final username = _usernameController.text.trim();
    final password = _passwordController.text.trim();

    if (username.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Por favor complete todos los campos')),
      );
      return;
    }

    ref.read(authProvider.notifier).login(username, password);
  }

  void _handleSignUp() {
    final username = _usernameController.text.trim();
    final password = _passwordController.text.trim();

    if (username.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Por favor complete todos los campos')),
      );
      return;
    }

    //el usario es el mismo que el email para simplificar
    ref.read(authProvider.notifier).register(username, username, password);
  }

  @override
  Widget build(BuildContext context) {
    //escucha los cambios en el estado de auth
    ref.listen<AsyncValue<User?>>(authProvider, (previous, next) { //*
      if (next.hasError && !next.isLoading) { //*
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(next.error.toString()), backgroundColor: Colors.red), //*
        );
      }
      
      if (next.hasValue && next.value != null && !next.isLoading) { //*
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const HomePage()),
        );
      }
    });

    final authState = ref.watch(authProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Column(
            children: [
               const Spacer(flex: 1), 
               
               //logo
               Image.asset(
                 'assets/images/logo.png',
                 width: 350,
                 height: 88,
                 fit: BoxFit.contain,
               ),
               
               const SizedBox(height: 24),
               
               Text(
                 'Bienvenido a tú Cloud Storage',
                 style: TextStyles.title,
                 textAlign: TextAlign.center,
               ),
               
               const SizedBox(height: 32),
               
               //barra de inputs
               CustomTextField(
                 hintText: 'Username',
                 controller: _usernameController, //*
               ),
               const SizedBox(height: 16),
               CustomTextField(
                 hintText: 'Password',
                 isPassword: true,
                 controller: _passwordController, //*
               ),
               
               const SizedBox(height: 24),
               
               if (authState.isLoading) //*
                 const Center(child: CircularProgressIndicator())
               else ...[
                 //boton log in
                 SizedBox(
                   width: double.infinity,
                   height: 48,
                   child: ElevatedButton(
                     onPressed: _handleLogin, //*
                     style: ElevatedButton.styleFrom(
                       backgroundColor: AppColors.primary,
                       shape: RoundedRectangleBorder(
                         borderRadius: BorderRadius.circular(8),
                       ),
                       elevation: 0,
                     ),
                     child: Text(
                       'Log In',
                       style: TextStyles.buttonText,
                     ),
                   ),
                 ),
                 
                 const SizedBox(height: 16),
                 
                 //boton sign up 
                 SizedBox(
                   width: double.infinity,
                   height: 48,
                   child: ElevatedButton(
                     onPressed: _handleSignUp, //*
                     style: ElevatedButton.styleFrom(
                       backgroundColor: AppColors.inputBackground,
                       shape: RoundedRectangleBorder(
                         borderRadius: BorderRadius.circular(8),
                       ),
                       elevation: 0,
                     ),
                     child: Text(
                       'Sign Up',
                       style: TextStyles.buttonTextSecondary,
                     ),
                   ),
                 ),
               ],

               const Spacer(flex: 2),

               //footer 
               Padding(
                 padding: const EdgeInsets.only(bottom: 20),
                 child: Text(
                   'Al continuar, aceptas nuestros Términos de servicio y Política de privacidad.',
                   style: TextStyles.footerText,
                   textAlign: TextAlign.center,
                 ),
               ),
            ],
          ),
        ),
      ),
    );
  }
}
