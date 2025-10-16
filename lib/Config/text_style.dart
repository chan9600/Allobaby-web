


import 'package:flutter/material.dart';


TextStyle headingStyle (BuildContext context) {

  return TextStyle(
      color: Theme.of(context).primaryColor,
      fontSize: 24,
      fontWeight: FontWeight.bold,
      letterSpacing: 0.5,
    );
}

TextStyle subHeadingStyle (BuildContext context, {Color? color, FontWeight? fontWeight}) {

  return TextStyle(
      color: color ?? Colors.grey[700],
      fontSize: 16,
      fontWeight: fontWeight ?? FontWeight.w400,
    );
}