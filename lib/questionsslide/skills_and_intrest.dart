import 'package:flutter/material.dart';
import 'resume_and_job.dart';
import 'base_step.dart';

class SkillsAndInterest extends StatelessWidget {
  const SkillsAndInterest({super.key});

  @override
  Widget build(BuildContext context) {
    return BaseStep(
      title: "Skills & Interests",
      step: "3/4",
      percent: 0.75,
      child: Column(
        children: const [
          Input("Technical Skills"),
          Input("Soft Skills"),
          Input("Career Interests"),
        ],
      ),
      onNext: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const ResumeAndJob(),
          ),
        );
      },
    );
  }
}
