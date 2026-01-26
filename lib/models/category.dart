import 'package:flutter/material.dart';

enum Category {
  vegetais,
  frutas,
  laticinios,
  congelados,
  doces,
  salgados,
  higiene,
  limpeza,
  condimentos,
  outros,
}

const categories = {
  Category.vegetais: {'title': 'Vegetais', 'icon': Icons.grass},
  Category.frutas: {'title': 'Frutas', 'icon': Icons.apple},
  Category.laticinios: {'title': 'Laticinios', 'icon': Icons.local_shipping},
  Category.congelados: {'title': 'Congelados', 'icon': Icons.ac_unit},
  Category.doces: {'title': 'Doces', 'icon': Icons.cake},
  Category.salgados: {'title': 'Salgados', 'icon': Icons.restaurant},
  Category.higiene: {'title': 'Higiene', 'icon': Icons.soap},
  Category.limpeza: {'title': 'Limpeza', 'icon': Icons.cleaning_services},
  Category.condimentos: {'title': 'Condimentos', 'icon': Icons.local_dining},
  Category.outros: {'title': 'Outros', 'icon': Icons.category},
};

