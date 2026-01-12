import 'package:flutter/material.dart';
import '../../../../shared/styles/app_colors.dart';
import '../../../../shared/styles/text_styles.dart';
import '../widgets/custom_text_field.dart';
import '../../../home/presentation/pages/home_page.dart';

class AuthPage extends StatelessWidget {
  const AuthPage({super.key});

  @override
  Widget build(BuildContext context) {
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
               const CustomTextField(hintText: 'Email'),
               const SizedBox(height: 16),
               const CustomTextField(hintText: 'Password', isPassword: true),
               
               const SizedBox(height: 24),
               
               //boton log in
               SizedBox(
                 width: double.infinity,
                 height: 48,
                 child: ElevatedButton(
                   onPressed: () {
                     Navigator.pushReplacement(
                       context,
                       MaterialPageRoute(builder: (context) => const HomePage()),
                     );
                   },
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
                   onPressed: () {},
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
