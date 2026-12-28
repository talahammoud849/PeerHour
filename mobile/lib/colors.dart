import 'package:flutter/material.dart';

// each panel has its own color
const Color studentColor = Color(0xFF2B4ACB);
const Color tutorColor = Color(0xFF0B6E5A);
const Color adminColor = Color(0xFF7A2E5D);

// color of the panel that is open now. It changes in the openPanel function
Color panelColor = studentColor;

const Color paper = Color(0xFFF1F4F7); // page background
const Color ink = Color(0xFF1D2433); // main text
const Color quiet = Color(0xFF566175); // less important text
const Color line = Color(0xFFD5DBE4); // borders
const Color amber = Color(0xFFF2B01E); // taken seats
const Color danger = Color(0xFFB3261E); // errors and cancel buttons

// text styles used in all pages
const TextStyle titleStyle = TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: ink);
const TextStyle headingStyle = TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: ink);
const TextStyle bodyStyle = TextStyle(fontSize: 15, color: ink);
const TextStyle quietStyle = TextStyle(fontSize: 14, color: quiet);
