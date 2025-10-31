import 'package:flutter/gestures.dart' show TapGestureRecognizer;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:together_chat_aap/core/common/custom_botton.dart';
import 'package:together_chat_aap/core/common/custom_text_field.dart';
import 'package:together_chat_aap/core/utils/ui_utils.dart';
import 'package:together_chat_aap/data/repositories/auth_repository.dart';
import 'package:together_chat_aap/data/services/service_locator.dart';
import 'package:together_chat_aap/logic/cubits/auth_cubit.dart';
import 'package:together_chat_aap/logic/cubits/auth_state.dart';
import 'package:together_chat_aap/presentation/home/home_screen.dart';
import 'package:together_chat_aap/presentation/screens/auth/login_screen.dart';
import 'package:together_chat_aap/router/app_router.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController emailController = TextEditingController();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController usernameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  bool _isPasswordVisible = false;

  final _nameFocus = FocusNode();
  final _usernameFocus = FocusNode();
  final _emailFocus = FocusNode();
  final _passwordFocus = FocusNode();
  final _phoneFocus = FocusNode();

  @override
  void dispose() {
    emailController.dispose();
    nameController.dispose();
    usernameController.dispose();
    phoneController.dispose();
    emailController.dispose();
    passwordController.dispose();
    _nameFocus.dispose();
    _usernameFocus.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    _phoneFocus.dispose();
    super.dispose();
  }

  String? _validateName(String? value) {
    if (value == null || value.isEmpty) {
      return "Please enter your full name";
    }
    return null;
  }

  String? _validateUsername(String? value) {
    if (value == null || value.isEmpty) {
      return "Please enter your Username";
    }
    return null;
  }

  // Email validation
  String? _validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter your email address';
    }
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(value)) {
      return 'Please enter a valid email address (e.g., example@email.com)';
    }
    return null;
  }

  // Password validation
  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter a password';
    }
    if (value.length < 6) {
      return 'Password must be at least 6 characters long';
    }
    return null;
  }

  // Phone validation
  String? _validatePhone(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter your phone number';
    }

    final phoneRegex = RegExp(r'^\+?[\d\s-]{10,}$');
    if (!phoneRegex.hasMatch(value)) {
      return 'Please enter a valid phone number (e.g., +1234567890)';
    }
    return null;
  }

  Future<void> handledSignUp() async {
    FocusScope.of(context).unfocus();
    if (_formKey.currentState?.validate() ?? false) {
      try {
         await getIt<AuthCubit>().signUp(
          fullName: nameController.text,
          username: usernameController.text,
          email: emailController.text,
          phoneNumber: phoneController.text,
          password: passwordController.text,
        );
      } catch (e) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(e.toString())));

      }
    } else{
       print("form validation field");
    }
  }


  Widget build(BuildContext context) {
    return BlocConsumer<AuthCubit, AuthState>(
      bloc: getIt<AuthCubit>(),
      listener: (context, state) {
        if (state.status == AuthStatus.authenticated) {
          getIt<AppRouter>().pushAndRemoveUntil(
              const HomeScreen()
          );
        } else if (state.status == AuthStatus.error &&  state.error != null){
          UiUtils.showSnackBar(context, message: state.error!);
        }
      },
      builder: (context, state) {
        return Scaffold(
          appBar: AppBar(),
          body: SafeArea(
            child: Form(
              key: _formKey,
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Create Account",
                      style: Theme
                          .of(context)
                          .textTheme
                          .headlineMedium
                          ?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 10),
                    Text(
                      "Please fill the details to continue",
                      style: Theme
                          .of(
                        context,
                      )
                          .textTheme
                          .bodyLarge
                          ?.copyWith(color: Colors.grey),
                    ),
                    SizedBox(height: 10),
                    CustomTextField(
                      controller: nameController,
                      focusNode: _nameFocus,
                      hintText: "Full Name",
                      validator: _validateName,
                      prefixIcon: Icon(Icons.person_2_outlined),
                    ),
                    SizedBox(height: 16),
                    CustomTextField(
                      controller: usernameController,
                      focusNode: _usernameFocus,
                      hintText: "User Name",
                      prefixIcon: Icon(Icons.person_2_outlined),
                      validator: _validateUsername,
                    ),
                    SizedBox(height: 16.0),
                    CustomTextField(
                      controller: emailController,
                      focusNode: _emailFocus,
                      hintText: "Email",
                      prefixIcon: Icon(Icons.email_outlined),
                      validator: _validateEmail,
                    ),
                    SizedBox(height: 16.0),
                    CustomTextField(
                      controller: passwordController,
                      focusNode: _passwordFocus,
                      hintText: "Password",
                      obscureText: !_isPasswordVisible,
                      prefixIcon: Icon(Icons.lock_outline),
                      suffixIcon: IconButton(
                        onPressed: () {
                          setState(() {
                            _isPasswordVisible = !_isPasswordVisible;
                          });
                        },
                        icon: Icon(
                          _isPasswordVisible
                              ? Icons.visibility_off
                              : Icons.visibility,
                        ),
                      ),
                      validator: _validatePassword,
                    ),
                    SizedBox(height: 16.0),
                    CustomTextField(
                      controller: phoneController,
                      focusNode: _phoneFocus,
                      hintText: "Phone Number ",
                      prefixIcon: Icon(Icons.phone),
                      validator: _validatePhone,
                    ),
                    SizedBox(height: 20.0),

                    CustomBotton(onPressed: handledSignUp,
                        text: "Crate Account"),
                    SizedBox(height: 15.0),
                    Center(
                      child: RichText(
                        text: TextSpan(
                          text: "Already  have an account?",
                          style: TextStyle(color: Colors.grey),
                          children: [
                            TextSpan(
                              text: "Login",
                              style: Theme
                                  .of(context)
                                  .textTheme
                                  .bodyLarge
                                  ?.copyWith(
                                color: Theme
                                    .of(context)
                                    .primaryColor,
                                fontWeight: FontWeight.bold,
                              ),
                              recognizer: TapGestureRecognizer()
                                ..onTap = () {
                                  Navigator.pop(context);
                                },
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
