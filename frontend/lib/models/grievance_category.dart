import 'package:material_ui/material_ui.dart';

class GrievanceCategory {
  const GrievanceCategory({
    required this.name,
    required this.description,
    required this.icon,
  });

  final String name;
  final String description;
  final IconData icon;
}

const grievanceCategories = [
  GrievanceCategory(
    name: 'Education',
    description:
        'Raise concerns about schools, learning facilities, or education services.',
    icon: Icons.school_outlined,
  ),
  GrievanceCategory(
    name: 'Banking',
    description:
        'Find support for account access, charges, or banking services.',
    icon: Icons.account_balance_outlined,
  ),
  GrievanceCategory(
    name: 'Electricity',
    description:
        'Report sample concerns about power supply, billing, or connections.',
    icon: Icons.bolt,
  ),
  GrievanceCategory(
    name: 'Transport',
    description:
        'Explore concerns about public transport, routes, or road services.',
    icon: Icons.directions_bus_outlined,
  ),
  GrievanceCategory(
    name: 'Consumer grievance',
    description:
        'Browse sample concerns about products, billing, or consumer services.',
    icon: Icons.shopping_bag_outlined,
  ),
];
