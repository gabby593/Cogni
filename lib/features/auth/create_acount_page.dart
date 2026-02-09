import 'package:flutter/material.dart';
import 'package:login/viewModel/auth_view_model.dart';

class CreateAcountPage extends StatefulWidget {
  const CreateAcountPage({super.key});

  @override
  State<CreateAcountPage> createState() => _CreateAcountPageState();
}

class _CreateAcountPageState extends State<CreateAcountPage> {
  final formGlobalKey = GlobalKey<FormState>();

  TextEditingController nameTextEditingController = TextEditingController();
  TextEditingController emailTextEditingController = TextEditingController();
  TextEditingController passwordTextEditingController = TextEditingController();

  AuthViewModel authViewModel = AuthViewModel();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Registro Psicólogo")),
      body: SingleChildScrollView(
        child: Form(
          key: formGlobalKey,
          child: Column(
            children: [
              SizedBox(height: 40),
              Image.asset("images/image_signup.png"),
              // SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: const [
                    Text("Registro de Psicólogo",
                       style:TextStyle(fontSize:30,color: Color(0xFF003749), fontWeight: FontWeight.bold), 
                      
                    ),
                    SizedBox(height: 10),
                    Text(
                      "Crear una nueva cuenta",
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 16, color: Colors.grey),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 20),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: TextFormField(
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return "El nombre no puede estar vacío";
                    }
                    return null;
                  },
                  controller: nameTextEditingController,
                  decoration: InputDecoration(
                    labelText: 'Nombre',
                    labelStyle: TextStyle(color: Colors.grey),
                    hintText: 'Ingresa tu nombre',
                    prefixIcon: Icon(Icons.person, color: Colors.grey[350]),
                    border: OutlineInputBorder(
                       borderRadius: BorderRadius.circular(8)
                    ),
                    
                  ),
                ),
              ),
              SizedBox(height: 10),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: TextFormField(
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return "El correo no puede estar vacío";
                    }
                    if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(value)) {
                      return "Por favor, ingresa un correo con un formato válido.";
                    }
                    return null;
                  },
                  controller: emailTextEditingController,
                  decoration: InputDecoration(
                    labelText: 'Correo electrónico',
                    labelStyle: TextStyle(color: Colors.grey),
                    hintText: 'Ingresa tu correo electrónico',
                    prefixIcon: Icon(Icons.email, color: Colors.grey[350]),
                    border: OutlineInputBorder(
                       borderRadius: BorderRadius.circular(8)

                    ),
                    
                  ),
                ),
              ),
              SizedBox(height: 10),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: TextFormField(
                  controller: passwordTextEditingController,
                  obscureText: true,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return "La contraseña no puede estar vacía";
                    }
                    if (value.length < 8) {
                      return "La contraseña debe tener al menos 8 caracteres";
                    }
                    return null;
                  },
                  decoration: InputDecoration(
                    labelText: 'Contraseña',
                    labelStyle: TextStyle(color: Colors.grey),
                    hintText: 'Ingresa tu contraseña',
                    prefixIcon: Icon(Icons.lock, color: Colors.grey[350]), 
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    ),
                ),
              ),
              SizedBox(height: 60),
              
              Padding(
                padding: const EdgeInsets.only(right: 20, left: 20),
                child: SizedBox(
                   width: double.infinity,
                  height: 60,
                  child: ElevatedButton(
                    onPressed: () {
                      if (formGlobalKey.currentState!.validate()) {
                        authViewModel.createUserAccountWithEmailAndPassword(
                              // name, useremail, userpassword
                              nameTextEditingController.text.trim(),
                              emailTextEditingController.text.trim(),
                              passwordTextEditingController.text.trim(),
                            ).then((status) {
                              if (status == "Registro y guardado exitoso") {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text("Tu cuenta creada con éxito"),
                                  ),
                                );
                                Navigator.pushNamedAndRemoveUntil(
                                  context,
                                  "/homepaciente",
                                  (route) => false,);
                              }
                              else {
                                ScaffoldMessenger.of(context,).showSnackBar(
                                   SnackBar(content: Text(status))
                                );
                              }
                            });
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF306094),
                      foregroundColor: Colors.white,
                    ),
                    child: const Text(
                      "Registrarse",
                      style: TextStyle(fontSize: 16),
                    ),
                  ),
                ),
              ),
              
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text("Ya tengo una cuenta?"),
                  TextButton(
                    onPressed: () {
                      Navigator.pushReplacementNamed(context, "/login");
                    },
                    child: const Text("Iniciar Sesión"),
                  ),
                ],
              ),
              Column(
                children: [
                  Divider(
                    color: Colors.grey, // Color de la línea
                    thickness: 1,       // Grosor de la línea
                    indent: 20,         // Espacio desde la izquierda
                    endIndent: 20,      // Espacio desde la derecha
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
