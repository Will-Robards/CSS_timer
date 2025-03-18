import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../widgets/reusable_text_box_text.dart'; // Add this import
import '../models/user_data.dart'; // Add this import

class UserDetails extends StatefulWidget {
  const UserDetails({super.key});

  @override
  UserDetailsState createState() => UserDetailsState(); // Make class public
}

class UserDetailsState extends State<UserDetails> { // Make class public
  List<TextEditingController> controllers = []; // Add controllers list

  @override
  void initState() {
    super.initState();
    controllers = List.generate(10, (index) => TextEditingController());
    loadUserData();
  }

  @override
  void dispose() {
    for (var controller in controllers) {
      controller.dispose(); // Clean up the controllers
    }
    super.dispose();
  }

  void saveUserData() {
    final userData = Provider.of<UserData>(context, listen: false);
    userData.saveData(controllers.map((controller) => controller.text).toList(), controllers.length);
  }

  void loadUserData() {
    final userData = Provider.of<UserData>(context, listen: false);
    var data = userData.loadData();
    List<String> names = data['swimmerNames'];
    if (names.isNotEmpty) {
      setState(() {
        controllers = List.generate(names.length, (index) => TextEditingController(text: names[index]));
      });
    }
  }

  void addTextBox() {
    setState(() {
      controllers.add(TextEditingController());
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('User Details'),
      ),
      body: SingleChildScrollView( // Add SingleChildScrollView
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start, // Change alignment to start
            children: <Widget>[
              const SizedBox(height: 20), // Add spacing at the top
              // Add text boxes for swimmer names with gaps
              for (int i = 0; i < controllers.length; i++) ...[
                ReusableTextBoxText(
                  labelText: 'Swimmer ${i + 1} Name',
                  keyboardType: TextInputType.text,
                  controller: controllers[i], // Use controller
                  onChanged: (value) {
                    final userData = Provider.of<UserData>(context, listen: false);
                    userData.updateSwimmerName(i, value); // Update swimmer name
                  },
                ),
                const SizedBox(height: 10), // Add gap between text boxes
              ],
              ElevatedButton(
                onPressed: () {
                  if (controllers.every((controller) => controller.text.isNotEmpty)) {
                    addTextBox();
                  }
                },
                child: const Text('Add Swimmer'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
