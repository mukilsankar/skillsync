import 'package:flutter/material.dart';
import 'base_step.dart';

class ResumeAndJob extends StatelessWidget {
  const ResumeAndJob({super.key});

  @override
  Widget build(BuildContext context) {
    return BaseStep(
      title: "Resume & Jobs",
      step: "4/4",
      percent: 1.0,
      buttonText: "Finish",
      child: Column(
        children: const [
          Input("Upload Resume"),
          Input("Preferred Role"),
          Input("Preferred Location"),
          Input("Salary Expectation"),
        ],
      ),
      onNext: () {
        Navigator.popUntil(context, (route) => route.isFirst);
      },
    );
  }
}
