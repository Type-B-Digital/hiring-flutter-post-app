import 'package:flutter/material.dart';
import 'package:news_bay/src/core/router/route.constants.dart';

class CustomSystemErrorScreen extends StatelessWidget {
  const CustomSystemErrorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Material(
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text("Something went wrong, please try again later!"),
            SizedBox(height: 50),
            Builder(
              builder: (context) {
                return TextButton(
                  onPressed: () {
                    Navigator.pushNamedAndRemoveUntil(
                      context,
                      RouteConstants.splashScreen,
                      (route) => false,
                    );
                  },
                  child: Text("Go Back"),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
