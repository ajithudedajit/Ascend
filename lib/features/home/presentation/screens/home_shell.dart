import 'package:flutter/material.dart';

import '../../../documents/domain/entities/study_document.dart';
import '../../../documents/presentation/screens/document_list_screen.dart';
import '../../../opportunities/presentation/screens/opportunities_screen.dart';
import '../../../profile/presentation/screens/profile_screen.dart';

/// Root shell hosting the bottom navigation: Opportunities, Notes, PYQs, Profile.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  static const _titles = ['Opportunities', 'Notes', 'PYQs', 'Profile'];
  static const _tabs = [
    OpportunitiesScreen(),
    DocumentListScreen(kind: DocumentKind.notes),
    DocumentListScreen(kind: DocumentKind.pyqs),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_titles[_index])),
      body: SafeArea(child: _tabs[_index]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.work_outline),
              selectedIcon: Icon(Icons.work),
              label: 'Opportunities'),
          NavigationDestination(
              icon: Icon(Icons.menu_book_outlined),
              selectedIcon: Icon(Icons.menu_book),
              label: 'Notes'),
          NavigationDestination(
              icon: Icon(Icons.description_outlined),
              selectedIcon: Icon(Icons.description),
              label: 'PYQs'),
          NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person),
              label: 'Profile'),
        ],
      ),
    );
  }
}
