import 'package:flutter/material.dart';
import 'package:job/questionsslide/skills_and_intrest.dart';
import 'base_step.dart';

class EducationDetail extends StatelessWidget {
  const EducationDetail({super.key});

  @override
  Widget build(BuildContext context) {
    return BaseStep(
      title: "Education Details",
      step: "2/4",
      percent: 0.50,
      child: Column(
        children: [
          const Input("Highest Qualification"),
          const Input("School / College"),
          const Input("Field of Study"),
          Row(
            children: const [
              Expanded(child: Input("Start Year")),
              SizedBox(width: 12),
              Expanded(child: Input("End Year")),
            ],
          ),
        ],
      ),
      onNext: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const SkillsAndInterest(),
          ),
        );
      },
    );
  }
}
