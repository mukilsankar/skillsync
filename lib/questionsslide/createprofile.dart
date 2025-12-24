import 'package:flutter/material.dart';
import 'education_detail.dart';
import 'base_step.dart';

class CreateProfile extends StatelessWidget {
  const CreateProfile({super.key});

  @override
  Widget build(BuildContext context) {
    return BaseStep(
      title: "Create Profile",
      step: "1/4",
      percent: 0.25,
      child: Column(
        children: const [
          Input("Full Name"),
          Input("Email Address"),
          Input("Mobile Number"),
          Input("Create Password", isPassword: true),
        ],
      ),
      onNext: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const EducationDetail()),
        );
      },
    );
  }
}
