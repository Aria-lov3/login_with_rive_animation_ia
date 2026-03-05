import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:rive/rive.dart';

class RiveBearLoginScreen extends StatefulWidget {
  const RiveBearLoginScreen({Key? key}) : super(key: key);

  @override
  State<RiveBearLoginScreen> createState() => _RiveBearLoginScreenState();
}

class _RiveBearLoginScreenState extends State<RiveBearLoginScreen> {
  // Focus nodes para detectar qué input está activo
  final FocusNode _emailFocusNode = FocusNode();
  final FocusNode _passwordFocusNode = FocusNode();

  // Controladores de texto para enviar info y leer sus cambios
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  // Variables de Rive
  Artboard? _bearArtboard;
  StateMachineController? _stateMachineController;

  // Inputs del State Machine
  SMIBool? _isChecking;
  SMIBool? _isHandsUp;
  SMINumber? _lookNum;
  SMITrigger? _success;
  SMITrigger? _fail;

  @override
  void initState() {
    super.initState();

    // 1. Cargar el archivo .riv de los assets
    rootBundle.load('assets/animated_login_character.riv').then((data) {
      final file = RiveFile.import(data);
      final artboard = file.mainArtboard;

      // 2. Controlar la State Machine. Reemplaza 'Login Machine' con el nombre de tu archivo.
      _stateMachineController = StateMachineController.fromArtboard(
        artboard,
        'Login Machine',
      );

      if (_stateMachineController != null) {
        artboard.addController(_stateMachineController!);

        // 3. Vincular las variables con los Inputs de Rive
        _isChecking = _stateMachineController!.findSMI('isChecking');
        _isHandsUp = _stateMachineController!.findSMI('hands_up');
        _lookNum = _stateMachineController!.findSMI('look');
        _success = _stateMachineController!.findSMI('success');
        _fail = _stateMachineController!.findSMI('fail');
      }

      setState(() {
        _bearArtboard = artboard;
      });
    });

    // 4. Listeners para los FocusNode
    _emailFocusNode.addListener(_onEmailFocusChange);
    _passwordFocusNode.addListener(_onPasswordFocusChange);

    // 5. Listener para actualizar hacia dónde mira el oso
    _emailController.addListener(_onEmailTextChanged);
  }

  void _onEmailFocusChange() {
    if (_emailFocusNode.hasFocus) {
      _isChecking?.value = true;
      _isHandsUp?.value = false;
    } else {
      _isChecking?.value = false;
    }
  }

  void _onPasswordFocusChange() {
    if (_passwordFocusNode.hasFocus) {
      _isChecking?.value = true; // Activar el modo "verificando/tapando ojos"
      _isHandsUp?.value =
          true; // Input extra de manos arriba si la animación lo requiere
    } else {
      _isChecking?.value = false;
      _isHandsUp?.value = false;
    }
  }

  void _onEmailTextChanged() {
    if (_emailFocusNode.hasFocus && _lookNum != null) {
      double lookValue = _emailController.text.length * 2.5;
      _lookNum!.value = lookValue.clamp(0, 100);
    }
  }

  void _login() async {
    _emailFocusNode.unfocus();
    _passwordFocusNode.unfocus();

    await Future.delayed(const Duration(milliseconds: 1500));

    if (_emailController.text == 'admin@test.com' &&
        _passwordController.text == '123456') {
      _success?.fire();

      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('¡Autenticación Exitosa!')),
          );
        }
      });
    } else {
      _fail?.fire();
    }
  }

  @override
  void dispose() {
    _emailFocusNode.removeListener(_onEmailFocusChange);
    _passwordFocusNode.removeListener(_onPasswordFocusChange);
    _emailController.removeListener(_onEmailTextChanged);

    _emailFocusNode.dispose();
    _passwordFocusNode.dispose();
    _emailController.dispose();
    _passwordController.dispose();

    _stateMachineController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFD6E2E8),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                height: 250,
                width: 250,
                child: _bearArtboard == null
                    ? const Center(child: CircularProgressIndicator())
                    : Rive(artboard: _bearArtboard!, fit: BoxFit.cover),
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(24.0),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 15,
                      offset: Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    TextField(
                      controller: _emailController,
                      focusNode: _emailFocusNode,
                      decoration: InputDecoration(
                        labelText: 'Email',
                        prefixIcon: const Icon(Icons.email_outlined),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      keyboardType: TextInputType.emailAddress,
                      onChanged: (value) => _onEmailTextChanged(),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _passwordController,
                      focusNode: _passwordFocusNode,
                      decoration: InputDecoration(
                        labelText: 'Contraseña',
                        prefixIcon: const Icon(Icons.lock_outline),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      obscureText: true,
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: _login,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blueAccent,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: const Text(
                          'Iniciar Sesión',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
