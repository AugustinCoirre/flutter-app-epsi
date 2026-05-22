import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:app_budget/services/app_state.dart';

class SettingsPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final state = Provider.of<AppState>(context);

    return Scaffold(
      backgroundColor: state.isDarkMode ? Colors.black : Colors.grey[50],
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: state.isDarkMode ? Colors.white : Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "Paramètres",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: state.isDarkMode ? Colors.white : Colors.black87,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionTitle("Apparence"),
            _buildSettingsCard(
              child: SwitchListTile(
                secondary: Icon(Icons.dark_mode_outlined, color: Colors.purple[600]),
                title: Text("Mode Sombre", style: TextStyle(fontWeight: FontWeight.w500)),
                activeColor: Colors.purple[600],
                value: state.isDarkMode,
                onChanged: (v) => state.toggleTheme(),
              ),
            ),

            SizedBox(height: 24),

            _buildSectionTitle("Préférences"),
            _buildSettingsCard(
              child: ListTile(
                leading: Icon(Icons.monetization_on_outlined, color: Colors.purple[600]),
                title: Text("Devise", style: TextStyle(fontWeight: FontWeight.w500)),
                trailing: Container(
                  padding: EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: Colors.purple.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: state.currency,
                      icon: Icon(Icons.keyboard_arrow_down, color: Colors.purple[600]),
                      items: ["€", "\$"].map((s) => DropdownMenuItem(
                          value: s,
                          child: Text(s, style: TextStyle(fontWeight: FontWeight.bold, color: Colors.purple[700]))
                      )).toList(),
                      onChanged: (v) => state.setCurrency(v!),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Petit widget d'aide pour les titres de section
  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 8.0, bottom: 8.0),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.bold,
          color: Colors.purple[300],
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  // Petit widget d'aide pour les cartes de paramètres
  Widget _buildSettingsCard({required Widget child}) {
    return Container(
      decoration: BoxDecoration(
        color: child is SwitchListTile && (child as SwitchListTile).value == true
            ? null // On pourrait colorer différemment si actif
            : null,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: Offset(0, 4),
          )
        ],
      ),
      child: Card(
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: EdgeInsets.all(8.0), // <--- C'est ICI que tu gères le padding global de la carte
          child: child,
        ),
      ),
    );
  }
}